import '../../../shared/domain/saving_goal.dart';

abstract class GoalsRepository {
  Stream<List<SavingGoal>> watchGoals(String userId);
  Future<void> createGoal({
    required String userId,
    required String title,
    required double targetAmount,
    required DateTime deadline,
    required String category,
  });
  Future<void> addMoneyToGoal({
    required String userId,
    required String goalId,
    required double amount,
  });
}
