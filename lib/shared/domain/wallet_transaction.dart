import 'package:cloud_firestore/cloud_firestore.dart';

import 'transaction_type.dart';

class WalletTransaction {
  const WalletTransaction({
    required this.id,
    required this.userId,
    required this.type,
    required this.category,
    required this.description,
    required this.amount,
    required this.date,
    required this.createdAt,
  });

  final String id;
  final String userId;
  final TransactionType type;
  final String category;
  final String description;
  final double amount;
  final DateTime date;
  final DateTime createdAt;

  factory WalletTransaction.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};
    return WalletTransaction(
      id: doc.id,
      userId: data['userId'] as String? ?? '',
      type: TransactionType.fromName(data['type'] as String? ?? ''),
      category: data['category'] as String? ?? '',
      description: data['description'] as String? ?? '',
      amount: (data['amount'] as num?)?.toDouble() ?? 0,
      date: _date(data['date']),
      createdAt: _date(data['createdAt']),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'type': type.name,
      'category': category,
      'description': description,
      'amount': amount,
      'date': Timestamp.fromDate(date),
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}

DateTime _date(Object? value) {
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  return DateTime.now();
}
