import 'package:cloud_firestore/cloud_firestore.dart';

import 'task_status.dart';

class MoneyTask {
  const MoneyTask({
    required this.id,
    required this.userId,
    required this.title,
    required this.description,
    required this.rewardAmount,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String userId;
  final String title;
  final String description;
  final double rewardAmount;
  final TaskStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory MoneyTask.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return MoneyTask(
      id: doc.id,
      userId: data['userId'] as String? ?? '',
      title: data['title'] as String? ?? '',
      description: data['description'] as String? ?? '',
      rewardAmount: (data['rewardAmount'] as num?)?.toDouble() ?? 0,
      status: TaskStatus.fromName(data['status'] as String? ?? ''),
      createdAt: _date(data['createdAt']),
      updatedAt: _date(data['updatedAt']),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'title': title,
      'description': description,
      'rewardAmount': rewardAmount,
      'status': status.name,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }
}

DateTime _date(Object? value) {
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  return DateTime.now();
}
