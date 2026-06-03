import '../../../shared/domain/app_user.dart';

abstract class UserRepository {
  Stream<AppUser?> watchCurrentUser(String userId);
  Future<void> updateInitialProfile({
    required String userId,
    required String goal,
    required double monthlySavingTarget,
    required bool hasAllowance,
  });
  Future<void> activateProDemo(String userId);
}
