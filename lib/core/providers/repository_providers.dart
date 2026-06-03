import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/data/firebase_auth_repository.dart';
import '../../features/auth/domain/auth_repository.dart';
import '../../features/goals/data/firestore_goals_repository.dart';
import '../../features/goals/domain/goals_repository.dart';
import '../../features/learning/data/firestore_learning_repository.dart';
import '../../features/learning/domain/learning_repository.dart';
import '../../features/profile/data/firestore_badge_repository.dart';
import '../../features/profile/domain/badge_repository.dart';
import '../../features/quiz/data/firestore_quiz_repository.dart';
import '../../features/quiz/domain/quiz_repository.dart';
import '../../features/tasks/data/firestore_tasks_repository.dart';
import '../../features/tasks/domain/tasks_repository.dart';
import '../../features/users/data/firestore_user_repository.dart';
import '../../features/users/domain/user_repository.dart';
import '../../features/wallet/data/firestore_wallet_repository.dart';
import '../../features/wallet/domain/wallet_repository.dart';
import '../../shared/domain/app_user.dart';
import '../../shared/domain/badge_model.dart';
import '../../shared/domain/lesson.dart';
import '../../shared/domain/money_task.dart';
import '../../shared/domain/quiz_question.dart';
import '../../shared/domain/saving_goal.dart';
import '../../shared/domain/wallet_transaction.dart';
import 'firebase_providers.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return FirebaseAuthRepository(
    ref.watch(firebaseAuthProvider),
    ref.watch(firestoreProvider),
  );
});

final userRepositoryProvider = Provider<UserRepository>((ref) {
  return FirestoreUserRepository(ref.watch(firestoreProvider));
});

final walletRepositoryProvider = Provider<WalletRepository>((ref) {
  return FirestoreWalletRepository(ref.watch(firestoreProvider));
});

final goalsRepositoryProvider = Provider<GoalsRepository>((ref) {
  return FirestoreGoalsRepository(ref.watch(firestoreProvider));
});

final tasksRepositoryProvider = Provider<TasksRepository>((ref) {
  return FirestoreTasksRepository(ref.watch(firestoreProvider));
});

final learningRepositoryProvider = Provider<LearningRepository>((ref) {
  return FirestoreLearningRepository(ref.watch(firestoreProvider));
});

final quizRepositoryProvider = Provider<QuizRepository>((ref) {
  return FirestoreQuizRepository(ref.watch(firestoreProvider));
});

final badgeRepositoryProvider = Provider<BadgeRepository>((ref) {
  return FirestoreBadgeRepository(ref.watch(firestoreProvider));
});

final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges();
});

final currentUidProvider = Provider<String?>((ref) {
  final authUser = ref.watch(authStateProvider).whenOrNull(
        data: (user) => user,
      );
  return authUser?.uid ?? ref.watch(firebaseAuthProvider).currentUser?.uid;
});

final currentUserProvider = StreamProvider<AppUser?>((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return Stream.value(null);
  return ref.watch(userRepositoryProvider).watchCurrentUser(uid);
});

final transactionsProvider = StreamProvider<List<WalletTransaction>>((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return Stream.value(const []);
  return ref.watch(walletRepositoryProvider).watchTransactions(uid);
});

final goalsProvider = StreamProvider<List<SavingGoal>>((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return Stream.value(const []);
  return ref.watch(goalsRepositoryProvider).watchGoals(uid);
});

final tasksProvider = StreamProvider<List<MoneyTask>>((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return Stream.value(const []);
  return ref.watch(tasksRepositoryProvider).watchTasks(uid);
});

final lessonsProvider = StreamProvider<List<Lesson>>((ref) {
  return ref.watch(learningRepositoryProvider).watchLessons();
});

final quizQuestionsProvider = StreamProvider<List<QuizQuestion>>((ref) {
  return ref.watch(quizRepositoryProvider).watchQuestions();
});

final badgesProvider = StreamProvider<List<BadgeModel>>((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return Stream.value(const []);
  return ref.watch(badgeRepositoryProvider).watchBadges(uid);
});
