import 'package:firebase_auth/firebase_auth.dart';

import '../../../shared/domain/app_user.dart';
import '../../../shared/domain/profile_type.dart';

abstract class AuthRepository {
  Stream<User?> authStateChanges();
  User? get currentFirebaseUser;
  Future<AppUser> signIn(String email, String password);
  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
    required ProfileType profileType,
  });
  Future<void> signOut();
  Future<void> deleteCurrentAccount(String password);
}
