import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/app_shell/presentation/app_shell.dart';
import '../../features/auth/presentation/auth_screens.dart';
import '../../features/dashboard/presentation/dashboard_screen.dart';
import '../../features/goals/presentation/goals_screens.dart';
import '../../features/learning/presentation/learning_screens.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/pro/presentation/pro_screen.dart';
import '../../features/quiz/presentation/quiz_screen.dart';
import '../../features/tasks/presentation/tasks_screen.dart';
import '../../features/users/presentation/initial_profile_setup_screen.dart';
import '../../features/wallet/presentation/wallet_screens.dart';
import '../../shared/domain/transaction_type.dart';
import '../navigation/app_navigation.dart';
import '../providers/firebase_providers.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final firebaseAuth = ref.watch(firebaseAuthProvider);
  final authRefreshListenable = AuthRefreshListenable(firebaseAuth);
  ref.onDispose(authRefreshListenable.dispose);

  // Keep the router stable while normal app data changes. It only refreshes
  // from FirebaseAuth login/logout, not from user, balance, XP, goals, theme,
  // or Firestore snapshot changes.
  return GoRouter(
    initialLocation: '/login',
    navigatorKey: appNavigatorKey,
    refreshListenable: authRefreshListenable,
    redirect: (context, state) {
      final isAuthenticated = firebaseAuth.currentUser != null;
      final path = state.uri.path;
      final isAuthRoute = path == '/login' || path == '/register';
      if (!isAuthenticated && !isAuthRoute) return '/login';
      if (isAuthenticated && isAuthRoute) return '/';
      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, _) => const RegisterScreen()),
      ShellRoute(
        builder: (_, _, child) => AppShell(child: child),
        routes: [
          GoRoute(path: '/', builder: (_, _) => const DashboardScreen()),
          GoRoute(
            path: '/setup',
            builder: (_, _) => const InitialProfileSetupScreen(),
          ),
          GoRoute(path: '/wallet', builder: (_, _) => const WalletScreen()),
          GoRoute(
            path: '/wallet/new',
            builder: (_, state) => AddTransactionScreen(
              initialType: state.uri.queryParameters['type'] == 'income'
                  ? TransactionType.income
                  : TransactionType.expense,
            ),
          ),
          GoRoute(path: '/goals', builder: (_, _) => const GoalsScreen()),
          GoRoute(path: '/goals/new', builder: (_, _) => const AddGoalScreen()),
          GoRoute(path: '/tasks', builder: (_, _) => const TasksScreen()),
          GoRoute(path: '/learning', builder: (_, _) => const LearningScreen()),
          GoRoute(
            path: '/learning/:id',
            builder: (_, state) =>
                LessonDetailScreen(id: state.pathParameters['id']!),
          ),
          GoRoute(path: '/quiz', builder: (_, _) => const QuizScreen()),
          GoRoute(path: '/profile', builder: (_, _) => const ProfileScreen()),
          GoRoute(path: '/pro', builder: (_, _) => const ProScreen()),
        ],
      ),
    ],
  );
});

class AuthRefreshListenable extends ChangeNotifier {
  AuthRefreshListenable(FirebaseAuth firebaseAuth) {
    _subscription = firebaseAuth.authStateChanges().listen((_) {
      notifyListeners();
    });
  }

  late final StreamSubscription<User?> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
