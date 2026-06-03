import '../../../shared/domain/transaction_type.dart';
import '../../../shared/domain/wallet_transaction.dart';

abstract class WalletRepository {
  Stream<List<WalletTransaction>> watchTransactions(String userId);
  Future<void> addTransaction({
    required String userId,
    required TransactionType type,
    required String category,
    required String description,
    required double amount,
    DateTime? date,
  });
}
