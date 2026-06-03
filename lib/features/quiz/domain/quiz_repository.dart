import '../../../shared/domain/quiz_question.dart';

abstract class QuizRepository {
  Stream<List<QuizQuestion>> watchQuestions();
  Future<QuizResult> submitQuiz({
    required String userId,
    required List<QuizQuestion> questions,
    required List<int?> answers,
  });
}

class QuizResult {
  const QuizResult({required this.score, required this.xp});

  final int score;
  final int xp;
}
