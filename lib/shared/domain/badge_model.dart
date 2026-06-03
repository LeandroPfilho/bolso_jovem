import 'package:cloud_firestore/cloud_firestore.dart';

class BadgeModel {
  const BadgeModel({
    required this.id,
    required this.userId,
    required this.badgeType,
    required this.title,
    required this.unlockedAt,
  });

  final String id;
  final String userId;
  final String badgeType;
  final String title;
  final DateTime unlockedAt;

  factory BadgeModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final unlockedAt = data['unlockedAt'];
    return BadgeModel(
      id: doc.id,
      userId: data['userId'] as String? ?? '',
      badgeType: data['badgeType'] as String? ?? '',
      title: data['title'] as String? ?? '',
      unlockedAt: unlockedAt is Timestamp
          ? unlockedAt.toDate()
          : DateTime.now(),
    );
  }
}
