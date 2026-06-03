import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../shared/domain/app_user.dart';
import '../../../shared/domain/lesson.dart';
import '../domain/learning_repository.dart';

class FirestoreLearningRepository implements LearningRepository {
  const FirestoreLearningRepository(this._firestore);

  final FirebaseFirestore _firestore;

  @override
  Stream<List<Lesson>> watchLessons() {
    return _firestore
        .collection('lessons')
        .orderBy('order')
        .snapshots()
        .map((snapshot) => snapshot.docs.map(Lesson.fromFirestore).toList());
  }

  @override
  Future<void> completeLesson({
    required String userId,
    required Lesson lesson,
  }) async {
    final userLessonRef = _firestore
        .collection('userLessons')
        .doc('${userId}_${lesson.id}');
    final userRef = _firestore.collection('users').doc(userId);
    final badgeRef = _firestore
        .collection('badges')
        .doc('${userId}_first_lesson');

    await _firestore.runTransaction((transaction) async {
      final existing = await transaction.get(userLessonRef);
      if (existing.exists) return;
      final userDoc = await transaction.get(userRef);
      final user = AppUser.fromFirestore(userDoc);
      final nextXp = user.xp + lesson.xpReward;

      transaction.set(userLessonRef, {
        'userId': userId,
        'lessonId': lesson.id,
        'completed': true,
        'completedAt': Timestamp.now(),
      });
      transaction.update(userRef, {
        'xp': nextXp,
        'level': (nextXp ~/ 100) + 1,
        'updatedAt': Timestamp.now(),
      });
      transaction.set(badgeRef, {
        'userId': userId,
        'badgeType': 'first_lesson',
        'title': 'Primeira lição concluída',
        'unlockedAt': Timestamp.now(),
      }, SetOptions(merge: true));
    });
  }
}
