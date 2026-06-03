import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../shared/domain/app_user.dart';
import '../domain/user_repository.dart';

class FirestoreUserRepository implements UserRepository {
  const FirestoreUserRepository(this._firestore);

  final FirebaseFirestore _firestore;

  @override
  Stream<AppUser?> watchCurrentUser(String userId) {
    return _firestore.collection('users').doc(userId).snapshots().map((doc) {
      if (!doc.exists) return null;
      return AppUser.fromFirestore(doc);
    });
  }

  @override
  Future<void> updateInitialProfile({
    required String userId,
    required String goal,
    required double monthlySavingTarget,
    required bool hasAllowance,
  }) {
    return _firestore.collection('users').doc(userId).update({
      'goal': goal,
      'monthlySavingTarget': monthlySavingTarget,
      'hasAllowance': hasAllowance,
      'updatedAt': Timestamp.now(),
    });
  }

  @override
  Future<void> activateProDemo(String userId) {
    return _firestore.collection('users').doc(userId).update({
      'isPro': true,
      'updatedAt': Timestamp.now(),
    });
  }
}
