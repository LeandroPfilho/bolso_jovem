import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/navigation/app_navigation.dart';
import '../../../core/providers/repository_providers.dart';
import '../../../shared/domain/saving_goal.dart';
import '../../../shared/presentation/app_widgets.dart';
import '../../../shared/presentation/async_value_view.dart';

class GoalsScreen extends ConsumerStatefulWidget {
  const GoalsScreen({super.key});

  @override
  ConsumerState<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends ConsumerState<GoalsScreen> {
  String? addingGoalId;

  @override
  Widget build(BuildContext context) {
    final goalsAsync = ref.watch(goalsProvider);
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: const Text('Metas'),
        actions: [
          IconButton(
            onPressed: () => context.push('/goals/new'),
            icon: const Icon(Icons.add),
            tooltip: 'Nova meta',
          ),
        ],
      ),
      body: AsyncValueView(
        value: goalsAsync,
        data: (goals) {
          if (goals.isEmpty) {
            return const AppScroll(
              children: [
                EmptyState(
                  icon: Icons.flag,
                  title: 'Nenhuma meta criada',
                  message:
                      'Crie uma meta com valor e prazo para acompanhar seu progresso.',
                ),
              ],
            );
          }
          return AppScroll(
            children: [
              for (final goal in goals)
                GoalCard(
                  key: ValueKey(goal.id),
                  goal: goal,
                  isAddingAmount: addingGoalId == goal.id,
                  onAddAmount: () => _addCustomAmount(goal),
                ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _addCustomAmount(SavingGoal goal) async {
    final repository = ref.read(goalsRepositoryProvider);
    final amount = await _showAmountDialog();
    if (amount == null || amount <= 0) return;

    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;

    setState(() => addingGoalId = goal.id);
    try {
      await repository.addMoneyToGoal(
        userId: goal.userId,
        goalId: goal.id,
        amount: amount,
      );
      showGlobalAppSnack('Valor adicionado a meta.');
    } on Object catch (error) {
      showGlobalAppSnack(
        'Erro ao adicionar dinheiro: ${appErrorMessage(error)}',
      );
    } finally {
      if (mounted) {
        setState(() => addingGoalId = null);
      }
    }
  }

  Future<double?> _showAmountDialog() {
    return showDialog<double>(
      context: context,
      builder: (_) => const AddGoalAmountDialog(),
    );
  }
}

class AddGoalScreen extends ConsumerStatefulWidget {
  const AddGoalScreen({super.key});

  @override
  ConsumerState<AddGoalScreen> createState() => _AddGoalScreenState();
}

class _AddGoalScreenState extends ConsumerState<AddGoalScreen> {
  final title = TextEditingController();
  final target = TextEditingController();
  String category = 'Tecnologia';
  bool isSaving = false;

  @override
  void dispose() {
    title.dispose();
    target.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(fallbackLocation: '/goals'),
        title: const Text('Nova meta'),
      ),
      body: AppScroll(
        children: [
          AppTextField(
            label: 'Nome da meta',
            icon: Icons.flag,
            controller: title,
            textInputAction: TextInputAction.next,
          ),
          AppTextField(
            label: 'Valor objetivo',
            icon: Icons.savings,
            controller: target,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: moneyInputFormatters,
            textInputAction: TextInputAction.done,
          ),
          DropdownButtonFormField<String>(
            initialValue: category,
            items: ['Tecnologia', 'Viagem', 'Emergencia', 'Curso', 'Outros']
                .map((item) => DropdownMenuItem(value: item, child: Text(item)))
                .toList(),
            onChanged: (value) => setState(() => category = value ?? category),
            decoration: InputDecoration(
              labelText: 'Categoria',
              filled: true,
              fillColor: colorScheme.surface,
            ),
          ),
          FilledButton.icon(
            onPressed: isSaving ? null : _save,
            icon: isSaving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.add),
            label: const Text('Criar meta'),
          ),
        ],
      ),
    );
  }

  Future<void> _save() async {
    final uid = ref.read(currentUidProvider);
    final value = parseMoney(target.text);
    if (uid == null) {
      showAppSnack(context, 'Faca login novamente para criar a meta.');
      return;
    }
    if (title.text.trim().isEmpty || value <= 0) {
      showAppSnack(context, 'Preencha nome e valor da meta.');
      return;
    }
    setState(() => isSaving = true);
    try {
      await ref
          .read(goalsRepositoryProvider)
          .createGoal(
            userId: uid,
            title: title.text.trim(),
            targetAmount: value,
            deadline: DateTime.now().add(const Duration(days: 120)),
            category: category,
          );
      if (mounted) context.go('/goals');
    } on Object catch (error) {
      if (mounted) {
        showAppSnack(context, 'Erro ao criar meta: ${appErrorMessage(error)}');
      }
    } finally {
      if (mounted) setState(() => isSaving = false);
    }
  }
}

class GoalCard extends StatelessWidget {
  const GoalCard({
    required this.goal,
    required this.onAddAmount,
    this.isAddingAmount = false,
    super.key,
  });

  final SavingGoal goal;
  final VoidCallback onAddAmount;
  final bool isAddingAmount;

  @override
  Widget build(BuildContext context) {
    final progress = goal.targetAmount == 0
        ? 0.0
        : (goal.currentAmount / goal.targetAmount).clamp(0.0, 1.0);
    final missingAmount = (goal.targetAmount - goal.currentAmount).clamp(
      0,
      double.infinity,
    );
    final mutedColor = Theme.of(context).textTheme.bodySmall?.color;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              goal.title,
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
            ),
            Text(goal.category, style: TextStyle(color: mutedColor)),
            const SizedBox(height: 10),
            LinearProgressIndicator(
              value: progress,
              color: primaryGreen,
              backgroundColor: Theme.of(
                context,
              ).colorScheme.surfaceContainerHighest,
            ),
            const SizedBox(height: 8),
            Text(
              '${moneyFormat.format(goal.currentAmount)} de ${moneyFormat.format(goal.targetAmount)}',
            ),
            Text(
              goal.currentAmount >= goal.targetAmount
                  ? 'Meta alcancada'
                  : 'Faltam ${moneyFormat.format(missingAmount)}',
              style: TextStyle(
                color: goal.currentAmount >= goal.targetAmount
                    ? primaryGreen
                    : mutedColor,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text('Prazo: ${dateFormat.format(goal.deadline)}'),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed:
                    goal.currentAmount >= goal.targetAmount || isAddingAmount
                    ? null
                    : onAddAmount,
                icon: isAddingAmount
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.add),
                label: Text(
                  isAddingAmount ? 'Adicionando...' : 'Adicionar valor',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AddGoalAmountDialog extends StatefulWidget {
  const AddGoalAmountDialog({super.key});

  @override
  State<AddGoalAmountDialog> createState() => _AddGoalAmountDialogState();
}

class _AddGoalAmountDialogState extends State<AddGoalAmountDialog> {
  final controller = TextEditingController();
  String? errorText;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Adicionar dinheiro'),
      content: TextField(
        controller: controller,
        autofocus: true,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: moneyInputFormatters,
        decoration: InputDecoration(
          labelText: 'Valor que deseja adicionar',
          prefixIcon: const Icon(Icons.savings),
          border: const OutlineInputBorder(),
          errorText: errorText,
        ),
        onSubmitted: (_) => _confirm(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context, rootNavigator: true).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(onPressed: _confirm, child: const Text('Adicionar')),
      ],
    );
  }

  void _confirm() {
    FocusManager.instance.primaryFocus?.unfocus();
    final value = parseMoney(controller.text);
    if (value <= 0) {
      setState(() {
        errorText = 'Informe um valor maior que zero.';
      });
      return;
    }
    Navigator.of(context, rootNavigator: true).pop(value);
  }
}
