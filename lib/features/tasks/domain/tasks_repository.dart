import '../../../shared/domain/money_task.dart';

abstract class TasksRepository {
  Stream<List<MoneyTask>> watchTasks(String userId);
  Future<void> createTask({
    required String userId,
    required String title,
    required String description,
    required double rewardAmount,
  });
  Future<void> completeTask(String taskId);
  Future<void> approveTask(String userId, String taskId);
}
