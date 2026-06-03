enum TaskStatus {
  pendente,
  concluida,
  aprovada;

  static TaskStatus fromName(String value) {
    return TaskStatus.values.firstWhere(
      (item) => item.name == value,
      orElse: () => TaskStatus.pendente,
    );
  }
}
