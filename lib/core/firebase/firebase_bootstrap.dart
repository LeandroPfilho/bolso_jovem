import 'package:firebase_core/firebase_core.dart';

import '../../firebase_options.dart';

class FirebaseBootstrap {
  const FirebaseBootstrap._();

  static Future<FirebaseBootstrapResult> initialize() async {
    try {
      if (Firebase.apps.isNotEmpty) {
        return const FirebaseBootstrapResult.ready();
      }

      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      return const FirebaseBootstrapResult.ready();
    } on Object catch (error) {
      return FirebaseBootstrapResult.notReady(error.toString());
    }
  }
}

class FirebaseBootstrapResult {
  const FirebaseBootstrapResult._({required this.isReady, this.errorMessage});

  const FirebaseBootstrapResult.ready() : this._(isReady: true);

  const FirebaseBootstrapResult.notReady(String error)
    : this._(isReady: false, errorMessage: error);

  final bool isReady;
  final String? errorMessage;
}
