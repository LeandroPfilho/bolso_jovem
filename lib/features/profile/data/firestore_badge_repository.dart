import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../shared/domain/badge_model.dart';
import '../domain/badge_repository.dart';

class FirestoreBadgeRepository implements BadgeRepository {
  const FirestoreBadgeRepository(this._firestore);

  final FirebaseFirestore _firestore;

  @override
  Stream<List<BadgeModel>> watchBadges(String userId) {
    return _firestore
        .collection('badges')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
          final items = snapshot.docs.map(BadgeModel.fromFirestore).toList();
          items.sort((a, b) => b.unlockedAt.compareTo(a.unlockedAt));
          return items;
        });
  }
}
