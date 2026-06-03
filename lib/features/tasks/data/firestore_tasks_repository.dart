import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../shared/domain/money_task.dart';
import '../../../shared/domain/task_status.dart';
import '../../../shared/domain/transaction_type.dart';
import '../../../shared/domain/wallet_transaction.dart';
import '../domain/tasks_repository.dart';

class FirestoreTasksRepository implements TasksRepository {
  const FirestoreTasksRepository(this._firestore);

  final FirebaseFirestore _firestore;

  @override
  Stream<List<MoneyTask>> watchTasks(String userId) {
    return _firestore
        .collection('tasks')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
          final items = snapshot.docs.map(MoneyTask.fromFirestore).toList();
          items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return items;
        });
  }

  @override
  Future<void> createTask({
    required String userId,
    required String title,
    required String description,
    required double rewardAmount,
  }) {
    final now = DateTime.now();
    final ref = _firestore.collection('tasks').doc();
    final task = MoneyTask(
      id: ref.id,
      userId: userId,
      title: title,
      description: description,
      rewardAmount: rewardAmount,
      status: TaskStatus.pendente,
      createdAt: now,
      updatedAt: now,
    );
    return ref.set(task.toFirestore());
  }

  @override
  Future<void> completeTask(String taskId) {
    return _firestore.collection('tasks').doc(taskId).update({
      'status': TaskStatus.concluida.name,
      'updatedAt': Timestamp.now(),
    });
  }

  @override
  Future<void> approveTask(String userId, String taskId) async {
    final taskRef = _firestore.collection('tasks').doc(taskId);
    final userRef = _firestore.collection('users').doc(userId);
    final transactionRef = _firestore.collection('transactions').doc();

    await _firestore.runTransaction((transaction) async {
      final taskDoc = await transaction.get(taskRef);
      final task = MoneyTask.fromFirestore(taskDoc);
      if (task.status == TaskStatus.aprovada) return;

      final now = DateTime.now();
      transaction.update(taskRef, {
        'status': TaskStatus.aprovada.name,
        'updatedAt': Timestamp.now(),
      });
      transaction.update(userRef, {
        'balance': FieldValue.increment(task.rewardAmount),
        'updatedAt': Timestamp.now(),
      });
      transaction.set(
        transactionRef,
        WalletTransaction(
          id: transactionRef.id,
          userId: userId,
          type: TransactionType.income,
          category: 'Tarefa',
          description: 'Recompensa: ${task.title}',
          amount: task.rewardAmount,
          date: now,
          createdAt: now,
        ).toFirestore(),
      );
    });
  }
}
