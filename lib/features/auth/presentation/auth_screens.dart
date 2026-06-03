import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/providers/repository_providers.dart';
import '../../../shared/domain/profile_type.dart';
import '../../../shared/presentation/app_widgets.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final email = TextEditingController();
  final password = TextEditingController();
  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      title: 'Entrar',
      subtitle: 'Acesse sua conta com e-mail e senha.',
      children: [
        AppTextField(
          label: 'E-mail',
          icon: Icons.email,
          controller: email,
          keyboardType: TextInputType.emailAddress,
        ),
        AppTextField(
          label: 'Senha',
          icon: Icons.lock,
          controller: password,
          obscureText: true,
        ),
        FilledButton.icon(
          onPressed: isLoading ? null : _submit,
          icon: isLoading
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.login),
          label: const Text('Entrar'),
        ),
        TextButton(
          onPressed: () => context.go('/register'),
          child: const Text('Criar conta'),
        ),
      ],
    );
  }

  Future<void> _submit() async {
    setState(() => isLoading = true);
    try {
      await ref.read(authRepositoryProvider).signIn(email.text, password.text);
    } on AppException catch (error) {
      if (mounted) showAppSnack(context, error.message);
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }
}

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final name = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  ProfileType profileType = ProfileType.jovem;
  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      title: 'Cadastro',
      subtitle: 'Crie sua conta para salvar seus dados no Firebase.',
      children: [
        AppTextField(label: 'Nome', icon: Icons.person, controller: name),
        AppTextField(
          label: 'E-mail',
          icon: Icons.email,
          controller: email,
          keyboardType: TextInputType.emailAddress,
        ),
        AppTextField(
          label: 'Senha',
          icon: Icons.lock,
          controller: password,
          obscureText: true,
        ),
        SegmentedButton<ProfileType>(
          segments: const [
            ButtonSegment(
              value: ProfileType.jovem,
              label: Text('Jovem'),
              icon: Icon(Icons.face),
            ),
            ButtonSegment(
              value: ProfileType.responsavel,
              label: Text('Responsável'),
              icon: Icon(Icons.family_restroom),
            ),
          ],
          selected: {profileType},
          onSelectionChanged: (value) =>
              setState(() => profileType = value.first),
        ),
        FilledButton.icon(
          onPressed: isLoading ? null : _submit,
          icon: const Icon(Icons.person_add),
          label: const Text('Cadastrar'),
        ),
        TextButton(
          onPressed: () => context.go('/login'),
          child: const Text('Já tenho conta'),
        ),
      ],
    );
  }

  Future<void> _submit() async {
    if (name.text.trim().isEmpty ||
        email.text.trim().isEmpty ||
        password.text.length < 6) {
      showAppSnack(
        context,
        'Preencha nome, e-mail e senha com pelo menos 6 caracteres.',
      );
      return;
    }
    setState(() => isLoading = true);
    try {
      await ref
          .read(authRepositoryProvider)
          .register(
            name: name.text,
            email: email.text,
            password: password.text,
            profileType: profileType,
          );
    } on AppException catch (error) {
      if (mounted) showAppSnack(context, error.message);
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }
}

class AuthLayout extends StatelessWidget {
  const AuthLayout({
    required this.title,
    required this.subtitle,
    required this.children,
    super.key,
  });

  final String title;
  final String subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Center(child: AppLogo(size: 68)),
                    const SizedBox(height: 18),
                    const Text(
                      appName,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: darkBlue,
                        fontSize: 30,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      subtitle,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Color(0xFF64748B)),
                    ),
                    const SizedBox(height: 20),
                    for (final child in children)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: child,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
