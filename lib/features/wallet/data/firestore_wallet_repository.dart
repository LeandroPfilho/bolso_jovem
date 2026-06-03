import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../shared/domain/app_user.dart';
import '../../../shared/domain/transaction_type.dart';
import '../../../shared/domain/wallet_transaction.dart';
import '../domain/wallet_repository.dart';

class FirestoreWalletRepository implements WalletRepository {
  const FirestoreWalletRepository(this._firestore);

  final FirebaseFirestore _firestore;

  @override
  Stream<List<WalletTransaction>> watchTransactions(String userId) {
    return _firestore
        .collection('transactions')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
          final items = snapshot.docs.map(WalletTransaction.fromFirestore).toList();
          items.sort((a, b) => b.date.compareTo(a.date));
          return items;
        });
  }

  @override
  Future<void> addTransaction({
    required String userId,
    required TransactionType type,
    required String category,
    required String description,
    required double amount,
    DateTime? date,
  }) async {
    final now = DateTime.now();
    final transactionRef = _firestore.collection('transactions').doc();
    final userRef = _firestore.collection('users').doc(userId);
    final transaction = WalletTransaction(
      id: transactionRef.id,
      userId: userId,
      type: type,
      category: category,
      description: description,
      amount: amount,
      date: date ?? now,
      createdAt: now,
    );
    final balanceDelta = type == TransactionType.income ? amount : -amount;

    await _firestore.runTransaction((firestoreTransaction) async {
      final userDoc = await firestoreTransaction.get(userRef);
      final user = AppUser.fromFirestore(userDoc);
      final nextXp = user.xp + 10;

      firestoreTransaction.set(transactionRef, transaction.toFirestore());
      firestoreTransaction.update(userRef, {
        'balance': FieldValue.increment(balanceDelta),
        'xp': nextXp,
        'level': (nextXp ~/ 100) + 1,
        'updatedAt': Timestamp.now(),
      });
      firestoreTransaction.set(
        _firestore.collection('badges').doc('${userId}_first_transaction'),
        {
          'userId': userId,
          'badgeType': 'first_transaction',
          'title': 'Primeira movimentação registrada',
          'unlockedAt': Timestamp.now(),
        },
        SetOptions(merge: true),
      );
    });
  }
}
