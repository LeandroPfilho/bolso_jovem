import 'package:flutter/material.dart';

import '../constants/app_constants.dart';
import '../theme/app_theme.dart';

class FirebaseSetupApp extends StatelessWidget {
  const FirebaseSetupApp({required this.error, super.key});

  final String? error;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: appName,
      theme: AppTheme.light,
      home: Scaffold(
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.cloud_off, color: primaryGreen, size: 48),
                    const SizedBox(height: 16),
                    const Text(
                      'Firebase ainda não configurado',
                      style: TextStyle(
                        color: darkBlue,
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Este é o aplicativo final, sem modo demo. Configure Firebase Auth e Firestore para liberar login, cadastro e dados reais.',
                    ),
                    const SizedBox(height: 16),
                    SelectableText(
                      error ?? 'Nenhum detalhe de erro disponível.',
                      style: const TextStyle(color: Color(0xFF64748B)),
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
