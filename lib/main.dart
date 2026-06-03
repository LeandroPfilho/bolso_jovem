import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'core/firebase/firebase_bootstrap.dart';
import 'core/firebase/firebase_setup_app.dart';
import 'core/revenuecat/revenuecat_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final bootstrapResult = await FirebaseBootstrap.initialize();

  if (bootstrapResult.isReady) {
    try {
      await RevenueCatService.initialize();
    } on Object {
      // O app continua abrindo mesmo se o RevenueCat ainda não estiver configurado.
      // A tela Pro mostra a mensagem detalhada quando o usuário tentar comprar.
    }
  }

  runApp(
    ProviderScope(
      child: bootstrapResult.isReady
          ? const BolsoJovemApp()
          : FirebaseSetupApp(error: bootstrapResult.errorMessage),
    ),
  );
}
