import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/providers/repository_providers.dart';
import '../../../shared/domain/money_task.dart';
import '../../../shared/domain/task_status.dart';
import '../../../shared/presentation/app_widgets.dart';
import '../../../shared/presentation/async_value_view.dart';

class TasksScreen extends ConsumerStatefulWidget {
  const TasksScreen({super.key});

  @override
  ConsumerState<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends ConsumerState<TasksScreen> {
  final title = TextEditingController();
  final description = TextEditingController();
  final reward = TextEditingController();
  bool isSaving = false;

  @override
  void dispose() {
    title.dispose();
    description.dispose();
    reward.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tasksAsync = ref.watch(tasksProvider);
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: const Text('Tarefas'),
      ),
      body: AsyncValueView(
        value: tasksAsync,
        data: (tasks) => AppScroll(
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    AppTextField(
                      label: 'Nome da tarefa',
                      icon: Icons.task_alt,
                      controller: title,
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 10),
                    AppTextField(
                      label: 'Descrição',
                      icon: Icons.notes,
                      controller: description,
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 10),
                    AppTextField(
                      label: 'Recompensa',
                      icon: Icons.attach_money,
                      controller: reward,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: moneyInputFormatters,
                      textInputAction: TextInputAction.done,
                    ),
                    const SizedBox(height: 10),
                    FilledButton.icon(
                      onPressed: isSaving ? null : _createTask,
                      icon: isSaving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.add),
                      label: const Text('Criar tarefa'),
                    ),
                  ],
                ),
              ),
            ),
            if (tasks.isEmpty)
              const EmptyState(
                icon: Icons.task_alt,
                title: 'Sem tarefas',
                message: 'Crie tarefas com recompensa simulada.',
              )
            else
              for (final task in tasks) TaskCard(task: task),
          ],
        ),
      ),
    );
  }

  Future<void> _createTask() async {
    final uid = ref.read(currentUidProvider);
    final value = parseMoney(reward.text);
    if (uid == null) {
      showAppSnack(context, 'Faça login novamente para criar a tarefa.');
      return;
    }
    if (title.text.trim().isEmpty || value <= 0) {
      showAppSnack(context, 'Preencha tarefa e recompensa.');
      return;
    }
    setState(() => isSaving = true);
    try {
      await ref
          .read(tasksRepositoryProvider)
          .createTask(
            userId: uid,
            title: title.text.trim(),
            description: description.text.trim(),
            rewardAmount: value,
          );
      title.clear();
      description.clear();
      reward.clear();
      if (mounted) showAppSnack(context, 'Tarefa criada com sucesso.');
    } on Object catch (error) {
      if (mounted) showAppSnack(context, 'Erro ao criar tarefa: ${appErrorMessage(error)}');
    } finally {
      if (mounted) setState(() => isSaving = false);
    }
  }
}

class TaskCard extends ConsumerWidget {
  const TaskCard({required this.task, super.key});

  final MoneyTask task;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.task_alt, color: primaryGreen),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    task.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 18,
                    ),
                  ),
                ),
                Chip(label: Text(_statusName(task.status))),
              ],
            ),
            Text(task.description),
            const SizedBox(height: 8),
            Text(
              'Recompensa: ${moneyFormat.format(task.rewardAmount)}',
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: task.status == TaskStatus.pendente
                      ? () async {
                          try {
                            await ref
                                .read(tasksRepositoryProvider)
                                .completeTask(task.id);
                          } on Object catch (error) {
                            if (context.mounted) {
                              showAppSnack(context, 'Erro ao concluir tarefa: ${appErrorMessage(error)}');
                            }
                          }
                        }
                      : null,
                  child: const Text('Concluir'),
                ),
                TextButton(
                  onPressed: task.status == TaskStatus.concluida
                      ? () async {
                          try {
                            await ref
                                .read(tasksRepositoryProvider)
                                .approveTask(task.userId, task.id);
                          } on Object catch (error) {
                            if (context.mounted) {
                              showAppSnack(context, 'Erro ao aprovar tarefa: ${appErrorMessage(error)}');
                            }
                          }
                        }
                      : null,
                  child: const Text('Aprovar'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _statusName(TaskStatus status) {
    return switch (status) {
      TaskStatus.pendente => 'Pendente',
      TaskStatus.concluida => 'Concluída',
      TaskStatus.aprovada => 'Aprovada',
    };
  }
}
