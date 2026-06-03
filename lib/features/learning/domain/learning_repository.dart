import '../../../shared/domain/lesson.dart';

abstract class LearningRepository {
  Stream<List<Lesson>> watchLessons();
  Future<void> completeLesson({required String userId, required Lesson lesson});
}
