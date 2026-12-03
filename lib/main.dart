import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/config.dart';
import 'data/demo_repository.dart';
import 'data/firebase_repository.dart';
import 'data/repository.dart';
import 'state/providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final settings = await SettingsNotifier.load(
    deviceLocale: WidgetsBinding.instance.platformDispatcher.locale,
  );

  OstaRepository repository;
  if (AppConfig.useFirebase) {
    try {
      await Firebase.initializeApp(
        options: FirebaseOptions(
          apiKey: AppConfig.firebaseApiKey,
          appId: AppConfig.firebaseAppId,
          messagingSenderId: AppConfig.firebaseSenderId,
          projectId: AppConfig.firebaseProjectId,
          authDomain: AppConfig.firebaseAuthDomain.isEmpty
              ? null
              : AppConfig.firebaseAuthDomain,
          storageBucket: AppConfig.firebaseStorageBucket.isEmpty
              ? null
              : AppConfig.firebaseStorageBucket,
          iosBundleId: AppConfig.firebaseIosBundleId.isEmpty
              ? null
              : AppConfig.firebaseIosBundleId,
        ),
      );
      final fbRepo = FirebaseRepository();
      await fbRepo.seedIfEmpty();
      repository = fbRepo;
    } catch (e) {
      // Misconfigured Firebase should never brick the app: fall back to demo.
      debugPrint('Firebase init failed, using demo mode: $e');
      repository = DemoRepository();
    }
  } else {
    repository = DemoRepository();
  }

  runApp(
    ProviderScope(
      overrides: [
        repositoryProvider.overrideWithValue(repository),
        initialSettingsProvider.overrideWithValue(settings),
      ],
      child: const OstaApp(),
    ),
  );
}
