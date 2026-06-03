import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/providers/repository_providers.dart';
import '../../../shared/domain/saving_goal.dart';
import '../../../shared/domain/transaction_type.dart';
import '../../../shared/domain/wallet_transaction.dart';
import '../../../shared/presentation/app_widgets.dart';
import '../../../shared/presentation/async_value_view.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);
    final transactionsAsync = ref.watch(transactionsProvider);
    final goalsAsync = ref.watch(goalsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Início'),
        actions: [
          IconButton(
            tooltip: 'Plano Pro',
            onPressed: () => context.go('/pro'),
            icon: const Icon(Icons.workspace_premium),
          ),
          IconButton(
            tooltip: 'Perfil',
            onPressed: () => context.go('/profile'),
            icon: const Icon(Icons.person),
          ),
        ],
      ),
      body: AsyncValueView(
        value: userAsync,
        data: (user) {
          if (user == null) {
            return const Center(child: Text('Perfil não encontrado.'));
          }
          final transactions =
              transactionsAsync.whenOrNull(data: (items) => items) ?? const [];
          final goals =
              goalsAsync.whenOrNull(data: (items) => items) ?? const [];
          final saved = goals.fold<double>(
            0,
            (sum, goal) => sum + goal.currentAmount,
          );
          final now = DateTime.now();
          final income = transactions
              .where(
                (item) =>
                    item.type == TransactionType.income &&
                    item.date.month == now.month &&
                    item.date.year == now.year,
              )
              .fold<double>(0, (sum, item) => sum + item.amount);
          final expenses = transactions
              .where(
                (item) =>
                    item.type == TransactionType.expense &&
                    item.date.month == now.month &&
                    item.date.year == now.year,
              )
              .fold<double>(0, (sum, item) => sum + item.amount);
          final monthlyBalance = income - expenses;

          return AppScroll(
            children: [
              const Text(
                'Dashboard financeiro',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
              ),
              if (user.goal.trim().isEmpty)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.tune, color: primaryGreen),
                    title: const Text('Complete seu perfil'),
                    subtitle: const Text(
                      'Configure seu objetivo financeiro para personalizar o app.',
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () => context.push('/setup'),
                  ),
                ),
              Card(
                color: darkBlue,
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Olá, ${user.name.trim().isEmpty ? 'jovem' : user.name.split(' ').first}',
                        style: const TextStyle(color: Colors.white70),
                      ),
                      Text(
                        moneyFormat.format(user.balance),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 34,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const Text(
                        'Saldo simulado',
                        style: TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: MetricCard(
                      label: 'Entradas do mês',
                      value: moneyFormat.format(income),
                      icon: Icons.arrow_downward,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: MetricCard(
                      label: 'Gastos do mês',
                      value: moneyFormat.format(expenses),
                      icon: Icons.trending_down,
                    ),
                  ),
                ],
              ),
              MetricCard(
                label: 'Resultado do mês',
                value: moneyFormat.format(monthlyBalance),
                icon: monthlyBalance >= 0
                    ? Icons.sentiment_satisfied
                    : Icons.warning_amber,
              ),
              Row(
                children: [
                  Expanded(
                    child: MetricCard(
                      label: 'XP',
                      value: '${user.xp}',
                      icon: Icons.bolt,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: MetricCard(
                      label: 'Nível',
                      value: '${user.level}',
                      icon: Icons.trending_up,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: MetricCard(
                      label: 'Sequência',
                      value: '${user.streakDays}d',
                      icon: Icons.local_fire_department,
                    ),
                  ),
                ],
              ),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.lightbulb, color: yellowAccent),
                  title: const Text('Desafio do dia'),
                  subtitle: const Text(
                    'Registre um gasto e avalie se ele era uma necessidade.',
                  ),
                  trailing: TextButton(
                    onPressed: () => context.push('/wallet/new?type=expense'),
                    child: const Text('Registrar'),
                  ),
                ),
              ),
              ExpenseChart(transactions: transactions),
              GoalsOverview(goals: goals, totalSaved: saved),
              LatestTransactions(transactions: transactions),
              const Text(
                'Ações rápidas',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
              ),
              GridView.count(
                crossAxisCount: MediaQuery.of(context).size.width > 720 ? 6 : 3,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                children: [
                  _Shortcut(
                    label: 'Entrada',
                    icon: Icons.add_circle,
                    onTap: () => context.push('/wallet/new?type=income'),
                  ),
                  _Shortcut(
                    label: 'Gasto',
                    icon: Icons.remove_circle,
                    onTap: () => context.push('/wallet/new?type=expense'),
                  ),
                  _Shortcut(
                    label: 'Metas',
                    icon: Icons.flag,
                    onTap: () => context.go('/goals'),
                  ),
                  _Shortcut(
                    label: 'Quiz',
                    icon: Icons.quiz,
                    onTap: () => context.push('/quiz'),
                  ),
                  _Shortcut(
                    label: 'Tarefas',
                    icon: Icons.task_alt,
                    onTap: () => context.go('/tasks'),
                  ),
                  _Shortcut(
                    label: 'Perfil',
                    icon: Icons.person,
                    onTap: () => context.go('/profile'),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class ExpenseChart extends StatelessWidget {
  const ExpenseChart({required this.transactions, super.key});

  final List<WalletTransaction> transactions;

  @override
  Widget build(BuildContext context) {
    final expenses = <String, double>{};
    for (final transaction in transactions) {
      if (transaction.type != TransactionType.expense) continue;
      expenses.update(
        transaction.category,
        (value) => value + transaction.amount,
        ifAbsent: () => transaction.amount,
      );
    }
    final total = expenses.values.fold<double>(0, (sum, value) => sum + value);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Gastos por categoria',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 12),
            if (expenses.isEmpty)
              const Text('Registre uma saída para visualizar o gráfico.')
            else
              for (final entry
                  in expenses.entries.toList()
                    ..sort((a, b) => b.value.compareTo(a.value)))
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(child: Text(entry.key)),
                          Text(moneyFormat.format(entry.value)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      LinearProgressIndicator(
                        value: total == 0 ? 0 : entry.value / total,
                        color: Colors.red,
                        backgroundColor: lightGray,
                      ),
                    ],
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

class GoalsOverview extends StatelessWidget {
  const GoalsOverview({
    required this.goals,
    required this.totalSaved,
    super.key,
  });

  final List<SavingGoal> goals;
  final double totalSaved;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Metas',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                  ),
                ),
                Text('Total: ${moneyFormat.format(totalSaved)}'),
              ],
            ),
            const SizedBox(height: 12),
            if (goals.isEmpty)
              TextButton.icon(
                onPressed: () => context.push('/goals/new'),
                icon: const Icon(Icons.add),
                label: const Text('Criar primeira meta'),
              )
            else
              for (final goal in goals.take(3))
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              goal.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          Text(
                            goal.currentAmount >= goal.targetAmount
                                ? 'Alcançada'
                                : 'Faltam ${moneyFormat.format(goal.targetAmount - goal.currentAmount)}',
                            style: TextStyle(
                              color: goal.currentAmount >= goal.targetAmount
                                  ? primaryGreen
                                  : const Color(0xFF64748B),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      LinearProgressIndicator(
                        value: goal.targetAmount == 0
                            ? 0
                            : (goal.currentAmount / goal.targetAmount).clamp(
                                0.0,
                                1.0,
                              ),
                        color: primaryGreen,
                        backgroundColor: lightGray,
                      ),
                    ],
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

class LatestTransactions extends StatelessWidget {
  const LatestTransactions({required this.transactions, super.key});

  final List<WalletTransaction> transactions;

  @override
  Widget build(BuildContext context) {
    final latest = transactions.take(3).toList();

    return Card(
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.receipt_long, color: primaryGreen),
            title: const Text(
              'Últimas movimentações',
              style: TextStyle(fontWeight: FontWeight.w900),
            ),
            trailing: TextButton(
              onPressed: () => context.go('/wallet'),
              child: const Text('Ver tudo'),
            ),
          ),
          if (latest.isEmpty)
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Text('Nenhuma entrada ou saída cadastrada ainda.'),
            )
          else
            for (final item in latest)
              ListTile(
                leading: Icon(
                  item.type == TransactionType.income
                      ? Icons.arrow_downward
                      : Icons.arrow_upward,
                  color: item.type == TransactionType.income
                      ? primaryGreen
                      : Colors.red,
                ),
                title: Text(item.description),
                subtitle: Text(item.category),
                trailing: Text(
                  '${item.type == TransactionType.income ? '+' : '-'} ${moneyFormat.format(item.amount)}',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: item.type == TransactionType.income
                        ? primaryGreen
                        : Colors.red,
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

class _Shortcut extends StatelessWidget {
  const _Shortcut({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: primaryGreen, size: 30),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}
