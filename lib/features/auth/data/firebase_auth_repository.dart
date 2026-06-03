import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/revenuecat/revenuecat_service.dart';
import '../../../shared/domain/app_user.dart';
import '../../../shared/domain/profile_type.dart';
import '../domain/auth_repository.dart';

class FirebaseAuthRepository implements AuthRepository {
  const FirebaseAuthRepository(this._auth, this._firestore);

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  @override
  Stream<User?> authStateChanges() => _auth.authStateChanges();

  @override
  User? get currentFirebaseUser => _auth.currentUser;

  @override
  Future<AppUser> signIn(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final uid = credential.user?.uid;
      if (uid == null) {
        throw const AppException('Não foi possível identificar o usuário.');
      }
      await _syncRevenueCatUser(uid);
      return _loadUser(uid);
    } on FirebaseAuthException catch (error) {
      throw AppException(_authMessage(error));
    }
  }

  @override
  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
    required ProfileType profileType,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final firebaseUser = credential.user;
      if (firebaseUser == null) {
        throw const AppException('Cadastro não concluído.');
      }

      await firebaseUser.updateDisplayName(name.trim());
      final now = DateTime.now();
      final appUser = AppUser(
        id: firebaseUser.uid,
        name: name.trim(),
        email: email.trim(),
        profileType: profileType,
        goal: '',
        monthlySavingTarget: 0,
        hasAllowance: false,
        balance: 0,
        xp: 0,
        level: 1,
        streakDays: 0,
        isPro: false,
        createdAt: now,
        updatedAt: now,
      );

      await _firestore
          .collection('users')
          .doc(appUser.id)
          .set(appUser.toFirestore());
      await _syncRevenueCatUser(appUser.id);
      return appUser;
    } on FirebaseAuthException catch (error) {
      throw AppException(_authMessage(error));
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await RevenueCatService.logoutUser();
    } on Object {
      // Mesmo se o RevenueCat falhar, o logout do Firebase deve continuar.
    }
    await _auth.signOut();
  }

  @override
  Future<void> deleteCurrentAccount(String password) async {
    final user = _auth.currentUser;
    final email = user?.email;
    if (user == null || email == null) {
      throw const AppException('Nenhum usuário autenticado.');
    }
    if (password.trim().isEmpty) {
      throw const AppException('Informe sua senha para excluir a conta.');
    }

    try {
      final credential = EmailAuthProvider.credential(
        email: email,
        password: password,
      );
      await user.reauthenticateWithCredential(credential);
      await _deleteUserData(user.uid);
      await user.delete();
    } on FirebaseAuthException catch (error) {
      throw AppException(_authMessage(error));
    }
  }


  Future<void> _syncRevenueCatUser(String uid) async {
    try {
      await RevenueCatService.loginUser(uid);
      final customerInfo = await RevenueCatService.getCustomerInfo();
      if (RevenueCatService.isPro(customerInfo)) {
        await _firestore.collection('users').doc(uid).update({
          'isPro': true,
          'updatedAt': Timestamp.now(),
        });
      }
    } on Object {
      // Não bloqueia login/cadastro caso o RevenueCat ainda não esteja com Offering configurada.
    }
  }

  Future<AppUser> _loadUser(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (!doc.exists) {
      throw const AppException('Perfil não encontrado no Firestore.');
    }
    return AppUser.fromFirestore(doc);
  }

  String _authMessage(FirebaseAuthException error) {
    return switch (error.code) {
      'invalid-email' => 'E-mail inválido.',
      'user-not-found' => 'Usuário não encontrado.',
      'wrong-password' => 'Senha incorreta.',
      'email-already-in-use' => 'Este e-mail já está cadastrado.',
      'weak-password' => 'Use uma senha mais forte.',
      'requires-recent-login' =>
        'Por segurança, saia e entre novamente antes de excluir a conta.',
      _ => error.message ?? 'Falha de autenticação.',
    };
  }

  Future<void> _deleteUserData(String userId) async {
    final collections = [
      'transactions',
      'goals',
      'tasks',
      'userLessons',
      'badges',
    ];

    for (final collection in collections) {
      final snapshot = await _firestore
          .collection(collection)
          .where('userId', isEqualTo: userId)
          .get();
      final batch = _firestore.batch();
      for (final doc in snapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    }

    await _firestore.collection('users').doc(userId).delete();
  }
}
