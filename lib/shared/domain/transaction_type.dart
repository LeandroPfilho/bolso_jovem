enum TransactionType {
  income,
  expense;

  static TransactionType fromName(String value) {
    return TransactionType.values.firstWhere(
      (item) => item.name == value,
      orElse: () => TransactionType.expense,
    );
  }
}
