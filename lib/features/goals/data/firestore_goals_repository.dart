import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/errors/app_exception.dart';
import '../../../shared/domain/app_user.dart';
import '../../../shared/domain/saving_goal.dart';
import '../domain/goals_repository.dart';

class FirestoreGoalsRepository implements GoalsRepository {
  const FirestoreGoalsRepository(this._firestore);

  final FirebaseFirestore _firestore;

  @override
  Stream<List<SavingGoal>> watchGoals(String userId) {
    return _firestore
        .collection('goals')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
          final items = snapshot.docs.map(SavingGoal.fromFirestore).toList();
          items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return items;
        });
  }

  @override
  Future<void> createGoal({
    required String userId,
    required String title,
    required double targetAmount,
    required DateTime deadline,
    required String category,
  }) async {
    final now = DateTime.now();
    final ref = _firestore.collection('goals').doc();
    final userRef = _firestore.collection('users').doc(userId);
    final goal = SavingGoal(
      id: ref.id,
      userId: userId,
      title: title,
      targetAmount: targetAmount,
      currentAmount: 0,
      deadline: deadline,
      category: category,
      createdAt: now,
      updatedAt: now,
    );
    await _firestore.runTransaction((transaction) async {
      final userDoc = await transaction.get(userRef);
      final user = AppUser.fromFirestore(userDoc);
      final nextXp = user.xp + 20;
      transaction.set(ref, goal.toFirestore());
      transaction.update(userRef, {
        'xp': nextXp,
        'level': (nextXp ~/ 100) + 1,
        'updatedAt': Timestamp.now(),
      });
      transaction.set(
        _firestore.collection('badges').doc('${userId}_first_goal'),
        {
          'userId': userId,
          'badgeType': 'first_goal',
          'title': 'Primeira meta criada',
          'unlockedAt': Timestamp.now(),
        },
        SetOptions(merge: true),
      );
    });
  }

  @override
  Future<void> addMoneyToGoal({
    required String userId,
    required String goalId,
    required double amount,
  }) async {
    if (amount <= 0) {
      throw const AppException('Informe um valor maior que zero.');
    }

    final goalRef = _firestore.collection('goals').doc(goalId);
    final userRef = _firestore.collection('users').doc(userId);

    await _firestore.runTransaction((transaction) async {
      final goalDoc = await transaction.get(goalRef);
      final userDoc = await transaction.get(userRef);
      final goal = SavingGoal.fromFirestore(goalDoc);
      final user = AppUser.fromFirestore(userDoc);
      final remaining = goal.targetAmount - goal.currentAmount;
      final available = user.balance < 0 ? 0.0 : user.balance;

      if (remaining <= 0) {
        throw const AppException('Essa meta já foi alcançada.');
      }
      if (available <= 0) {
        throw const AppException(
          'Você precisa ter saldo na carteira antes de guardar dinheiro na meta.',
        );
      }
      if (amount > available) {
        throw AppException(
          'Saldo insuficiente. Seu saldo atual é ${moneyFormat.format(available)}.',
        );
      }

      final amountToAdd = amount > remaining ? remaining : amount;
      final nextXp = user.xp + 5;
      transaction.update(goalRef, {
        'currentAmount': goal.currentAmount + amountToAdd,
        'updatedAt': Timestamp.now(),
      });
      transaction.update(userRef, {
        'balance': user.balance - amountToAdd,
        'xp': nextXp,
        'level': (nextXp ~/ 100) + 1,
        'updatedAt': Timestamp.now(),
      });
    });
  }
}
