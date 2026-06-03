import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../shared/domain/app_user.dart';
import '../../../shared/domain/quiz_question.dart';
import '../domain/quiz_repository.dart';

class FirestoreQuizRepository implements QuizRepository {
  const FirestoreQuizRepository(this._firestore);

  final FirebaseFirestore _firestore;

  @override
  Stream<List<QuizQuestion>> watchQuestions() {
    return _firestore
        .collection('quizzes')
        .doc('financial-basics')
        .snapshots()
        .map((doc) {
          final questions = doc.data()?['questions'] as List? ?? const [];
          return questions
              .whereType<Map>()
              .map(
                (item) => QuizQuestion.fromMap(Map<String, dynamic>.from(item)),
              )
              .toList();
        });
  }

  @override
  Future<QuizResult> submitQuiz({
    required String userId,
    required List<QuizQuestion> questions,
    required List<int?> answers,
  }) async {
    var score = 0;
    for (var index = 0; index < questions.length; index++) {
      if (answers[index] == questions[index].correctIndex) score++;
    }
    final xp = score * 15;
    final userRef = _firestore.collection('users').doc(userId);
    final badgeRef = _firestore.collection('badges').doc('${userId}_quiz_done');

    await _firestore.runTransaction((transaction) async {
      final userDoc = await transaction.get(userRef);
      final user = AppUser.fromFirestore(userDoc);
      final nextXp = user.xp + xp;
      transaction.update(userRef, {
        'xp': nextXp,
        'level': (nextXp ~/ 100) + 1,
        'updatedAt': Timestamp.now(),
      });
      transaction.set(badgeRef, {
        'userId': userId,
        'badgeType': 'quiz_done',
        'title': 'Quiz concluído',
        'unlockedAt': Timestamp.now(),
      }, SetOptions(merge: true));
    });

    return QuizResult(score: score, xp: xp);
  }
}
