import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/providers/repository_providers.dart';
import '../../../shared/presentation/app_widgets.dart';

class InitialProfileSetupScreen extends ConsumerStatefulWidget {
  const InitialProfileSetupScreen({super.key});

  @override
  ConsumerState<InitialProfileSetupScreen> createState() =>
      _InitialProfileSetupScreenState();
}

class _InitialProfileSetupScreenState
    extends ConsumerState<InitialProfileSetupScreen> {
  String goal = 'Guardar dinheiro';
  bool hasAllowance = true;
  final monthlyTarget = TextEditingController();
  bool isSaving = false;

  @override
  void dispose() {
    monthlyTarget.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: const Text('Seu objetivo'),
      ),
      body: AppScroll(
        children: [
          const Text(
            'Qual é seu foco agora?',
            style: TextStyle(
              color: darkBlue,
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children:
                [
                      'Guardar dinheiro',
                      'Controlar gastos',
                      'Aprender finanças',
                      'Organizar mesada',
                    ]
                    .map(
                      (item) => ChoiceChip(
                        label: Text(item),
                        selected: goal == item,
                        onSelected: (_) => setState(() => goal = item),
                      ),
                    )
                    .toList(),
          ),
          AppTextField(
            label: 'Quanto quer economizar por mês?',
            icon: Icons.savings,
            controller: monthlyTarget,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: moneyInputFormatters,
            textInputAction: TextInputAction.done,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: hasAllowance,
            onChanged: (value) => setState(() => hasAllowance = value),
            title: const Text('Recebo mesada'),
          ),
          FilledButton.icon(
            onPressed: isSaving ? null : _save,
            icon: isSaving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.check),
            label: const Text('Salvar perfil'),
          ),
        ],
      ),
    );
  }

  Future<void> _save() async {
    final uid = ref.read(currentUidProvider);
    if (uid == null) {
      showAppSnack(context, 'Faça login novamente para salvar o perfil.');
      return;
    }
    setState(() => isSaving = true);
    try {
      await ref
          .read(userRepositoryProvider)
          .updateInitialProfile(
            userId: uid,
            goal: goal,
            monthlySavingTarget: parseMoney(monthlyTarget.text),
            hasAllowance: hasAllowance,
          );
      if (mounted) context.go('/');
    } on Object catch (error) {
      if (mounted) showAppSnack(context, 'Erro ao salvar perfil: ${appErrorMessage(error)}');
    } finally {
      if (mounted) setState(() => isSaving = false);
    }
  }
}
