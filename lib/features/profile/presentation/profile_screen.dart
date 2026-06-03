import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/providers/repository_providers.dart';
import '../../../core/theme/theme_mode_provider.dart';
import '../../../shared/domain/profile_type.dart';
import '../../../shared/presentation/app_widgets.dart';
import '../../../shared/presentation/async_value_view.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);
    final badgesAsync = ref.watch(badgesProvider);
    final themeMode = ref.watch(themeModeProvider);
    final isDarkMode = themeMode == ThemeMode.dark;

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: const Text('Perfil'),
        actions: [
          IconButton(
            tooltip: 'Sair',
            onPressed: () => _signOut(context, ref),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: AsyncValueView(
        value: userAsync,
        data: (user) {
          if (user == null) {
            return const Center(child: Text('Perfil não encontrado.'));
          }
          final badges =
              badgesAsync.whenOrNull(data: (items) => items) ?? const [];
          final xpInLevel = user.xp % 100;
          return AppScroll(
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const AppLogo(size: 58),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  user.name.isEmpty ? 'Usuário' : user.name,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                Text(user.email),
                                Text(
                                  user.profileType == ProfileType.jovem
                                      ? 'Jovem'
                                      : 'Responsável',
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 28),
                      const Text(educationalDisclaimer),
                    ],
                  ),
                ),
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
                ],
              ),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Progresso para o nível ${user.level + 1}',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                          Text('$xpInLevel/100 XP'),
                        ],
                      ),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: xpInLevel / 100,
                        color: primaryGreen,
                        backgroundColor: Theme.of(
                          context,
                        ).colorScheme.surfaceContainerHighest,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Objetivo: ${user.goal.isEmpty ? 'Não definido' : user.goal}',
                      ),
                      Text(
                        'Economia mensal desejada: ${moneyFormat.format(user.monthlySavingTarget)}',
                      ),
                      Text(
                        user.hasAllowance
                            ? 'Recebe mesada'
                            : 'Não recebe mesada',
                      ),
                    ],
                  ),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: MetricCard(
                      label: 'Saldo',
                      value: moneyFormat.format(user.balance),
                      icon: Icons.account_balance_wallet,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: MetricCard(
                      label: 'Pro',
                      value: user.isPro ? 'Ativo' : 'Inativo',
                      icon: Icons.workspace_premium,
                    ),
                  ),
                ],
              ),
              Card(
                child: Column(
                  children: [
                    const ListTile(
                      leading: Icon(Icons.settings, color: primaryGreen),
                      title: Text(
                        'Opções da conta',
                        style: TextStyle(fontWeight: FontWeight.w900),
                      ),
                      subtitle: Text('Gerencie seu acesso e seus dados.'),
                    ),
                    const Divider(height: 0),
                    ListTile(
                      leading: const Icon(Icons.workspace_premium),
                      title: const Text('Ver plano Pro'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.go('/pro'),
                    ),
                    SwitchListTile(
                      secondary: const Icon(Icons.dark_mode),
                      title: const Text('Modo escuro'),
                      subtitle: Text(
                        isDarkMode
                            ? 'Tema escuro ativado'
                            : 'Tema claro ativado',
                      ),
                      value: isDarkMode,
                      onChanged: (value) {
                        ref.read(themeModeProvider.notifier).setDarkMode(value);
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.logout),
                      title: const Text('Sair da conta'),
                      onTap: () => _signOut(context, ref),
                    ),
                    ListTile(
                      leading: const Icon(
                        Icons.delete_forever,
                        color: Colors.red,
                      ),
                      title: const Text(
                        'Excluir conta',
                        style: TextStyle(color: Colors.red),
                      ),
                      subtitle: const Text(
                        'Remove perfil, carteira, metas, tarefas e medalhas.',
                      ),
                      onTap: () => _confirmDeleteAccount(context, ref),
                    ),
                  ],
                ),
              ),
              const Text(
                'Medalhas',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
              ),
              if (badges.isEmpty)
                const EmptyState(
                  icon: Icons.military_tech,
                  title: 'Sem medalhas ainda',
                  message:
                      'Conclua lições e quizzes para desbloquear conquistas.',
                )
              else
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final badge in badges)
                      Container(
                        width: 150,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.military_tech,
                              color: yellowAccent,
                              size: 32,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              badge.title,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(authRepositoryProvider).signOut();
    } on Object catch (error) {
      if (context.mounted) {
        showAppSnack(context, 'Erro ao sair: ${appErrorMessage(error)}');
      }
    }
  }

  Future<void> _confirmDeleteAccount(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final password = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir conta?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Essa ação remove seu perfil, movimentações, metas, tarefas, progresso e medalhas. Não será possível desfazer.',
            ),
            const SizedBox(height: 14),
            TextField(
              controller: password,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Confirme sua senha',
                prefixIcon: Icon(Icons.lock),
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    final typedPassword = password.text;
    password.dispose();

    if (confirmed != true || !context.mounted) return;
    if (typedPassword.trim().isEmpty) {
      showAppSnack(context, 'Informe sua senha para excluir a conta.');
      return;
    }

    try {
      await ref
          .read(authRepositoryProvider)
          .deleteCurrentAccount(typedPassword);
      if (context.mounted) {
        showAppSnack(context, 'Conta excluída com sucesso.');
      }
    } on Object catch (error) {
      if (context.mounted) {
        showAppSnack(context, appErrorMessage(error));
      }
    }
  }
}
