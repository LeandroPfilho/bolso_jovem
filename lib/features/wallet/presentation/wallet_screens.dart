import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/providers/repository_providers.dart';
import '../../../shared/domain/transaction_type.dart';
import '../../../shared/domain/wallet_transaction.dart';
import '../../../shared/presentation/app_widgets.dart';
import '../../../shared/presentation/async_value_view.dart';

class WalletScreen extends ConsumerWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactionsAsync = ref.watch(transactionsProvider);
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: const Text('Carteira'),
      ),
      body: AsyncValueView(
        value: transactionsAsync,
        data: (transactions) {
          final incomeTotal = transactions
              .where((item) => item.type == TransactionType.income)
              .fold<double>(0, (sum, item) => sum + item.amount);
          final expenseTotal = transactions
              .where((item) => item.type == TransactionType.expense)
              .fold<double>(0, (sum, item) => sum + item.amount);
          final balance = incomeTotal - expenseTotal;

          return AppScroll(
            children: [
              const Text(
                'Resumo da carteira',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
              ),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => context.push('/wallet/new?type=income'),
                      icon: const Icon(Icons.add_circle),
                      label: const Text('Entrada'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => context.push('/wallet/new?type=expense'),
                      icon: const Icon(Icons.remove_circle),
                      label: const Text('Saída'),
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Expanded(
                    child: MetricCard(
                      label: 'Entradas',
                      value: moneyFormat.format(incomeTotal),
                      icon: Icons.arrow_downward,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: MetricCard(
                      label: 'Saídas',
                      value: moneyFormat.format(expenseTotal),
                      icon: Icons.arrow_upward,
                    ),
                  ),
                ],
              ),
              MetricCard(
                label: 'Saldo da carteira',
                value: moneyFormat.format(balance),
                icon: Icons.account_balance_wallet,
              ),
              if (transactions.isEmpty)
                const EmptyState(
                  icon: Icons.account_balance_wallet,
                  title: 'Carteira vazia',
                  message:
                      'Registre sua primeira entrada ou saída simulada pelos botões acima.',
                )
              else
                for (final item in transactions)
                  TransactionTile(transaction: item),
            ],
          );
        },
      ),
    );
  }
}

class AddTransactionScreen extends ConsumerStatefulWidget {
  const AddTransactionScreen({required this.initialType, super.key});

  final TransactionType initialType;

  @override
  ConsumerState<AddTransactionScreen> createState() =>
      _AddTransactionScreenState();
}

class _AddTransactionScreenState extends ConsumerState<AddTransactionScreen> {
  late TransactionType type;
  final amount = TextEditingController();
  final description = TextEditingController();
  final customCategory = TextEditingController();
  String category = 'Lanche';
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    type = widget.initialType;
    category = type == TransactionType.income ? 'Mesada' : 'Lanche';
  }

  @override
  void dispose() {
    amount.dispose();
    description.dispose();
    customCategory.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categories = type == TransactionType.income
        ? ['Mesada', 'Presente', 'Trabalho', 'Bolsa', 'Venda', 'Outros']
        : [
            'Lanche',
            'Transporte',
            'Compras',
            'Jogos',
            'Estudos',
            'Assinaturas',
            'Lazer',
            'Outros',
          ];
    if (!categories.contains(category)) category = categories.first;

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(fallbackLocation: '/wallet'),
        title: Text(
          type == TransactionType.income ? 'Nova entrada' : 'Nova saída',
        ),
      ),
      body: AppScroll(
        children: [
          SegmentedButton<TransactionType>(
            segments: const [
              ButtonSegment(
                value: TransactionType.expense,
                label: Text('Saída'),
                icon: Icon(Icons.arrow_upward),
              ),
              ButtonSegment(
                value: TransactionType.income,
                label: Text('Entrada'),
                icon: Icon(Icons.arrow_downward),
              ),
            ],
            selected: {type},
            onSelectionChanged: (value) => setState(() {
              type = value.first;
              category = type == TransactionType.income ? 'Mesada' : 'Lanche';
              customCategory.clear();
            }),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final value in [10, 25, 50, 100, 200])
                ActionChip(
                  label: Text(moneyFormat.format(value)),
                  onPressed: () => amount.text = value.toStringAsFixed(2),
                ),
            ],
          ),
          AppTextField(
            label: 'Valor em reais',
            icon: Icons.attach_money,
            controller: amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: moneyInputFormatters,
            textInputAction: TextInputAction.next,
          ),
          AppTextField(
            label: 'Descrição',
            icon: Icons.notes,
            controller: description,
            textInputAction: TextInputAction.next,
          ),
          const Text(
            'Categoria',
            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final item in categories)
                ChoiceChip(
                  label: Text(item),
                  selected: category == item,
                  onSelected: (_) => setState(() => category = item),
                ),
            ],
          ),
          if (category == 'Outros')
            AppTextField(
              label: 'Categoria personalizada',
              icon: Icons.edit,
              controller: customCategory,
              textInputAction: TextInputAction.done,
            ),
          FilledButton.icon(
            onPressed: isSaving ? null : _save,
            icon: isSaving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.save),
            label: const Text('Salvar'),
          ),
        ],
      ),
    );
  }

  Future<void> _save() async {
    final uid = ref.read(currentUidProvider);
    final value = parseMoney(amount.text);
    final cleanDescription = description.text.trim();
    final cleanCategory = category == 'Outros' && customCategory.text.trim().isNotEmpty
        ? customCategory.text.trim()
        : category;

    if (uid == null) {
      showAppSnack(context, 'Faça login novamente para registrar a movimentação.');
      return;
    }
    if (value <= 0) {
      showAppSnack(context, 'Informe um valor maior que zero. Exemplo: 12,50.');
      return;
    }
    if (cleanDescription.isEmpty) {
      showAppSnack(context, 'Informe uma descrição para a movimentação.');
      return;
    }

    setState(() => isSaving = true);
    try {
      await ref
          .read(walletRepositoryProvider)
          .addTransaction(
            userId: uid,
            type: type,
            category: cleanCategory,
            description: cleanDescription,
            amount: value,
          );
      if (mounted) {
        showAppSnack(context, 'Movimentação salva com sucesso.');
        context.go('/wallet');
      }
    } on Object catch (error) {
      if (mounted) {
        showAppSnack(context, 'Erro ao salvar: ${appErrorMessage(error)}');
      }
    } finally {
      if (mounted) setState(() => isSaving = false);
    }
  }
}

class TransactionTile extends StatelessWidget {
  const TransactionTile({required this.transaction, super.key});

  final WalletTransaction transaction;

  @override
  Widget build(BuildContext context) {
    final income = transaction.type == TransactionType.income;
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: income
              ? primaryGreen.withValues(alpha: 0.14)
              : Colors.red.withValues(alpha: 0.12),
          child: Icon(
            income ? Icons.arrow_downward : Icons.arrow_upward,
            color: income ? primaryGreen : Colors.red,
          ),
        ),
        title: Text(transaction.description),
        subtitle: Text(
          '${transaction.category} • ${dateFormat.format(transaction.date)}',
        ),
        trailing: Text(
          '${income ? '+' : '-'} ${moneyFormat.format(transaction.amount)}',
          style: TextStyle(
            color: income ? primaryGreen : Colors.red,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}
