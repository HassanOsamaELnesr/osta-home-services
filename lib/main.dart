import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/config.dart';
import 'data/demo_repository.dart';
import 'data/firebase_repository.dart';
import 'data/repository.dart';
import 'dev/shot.dart';
import 'state/providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  var settings = await SettingsNotifier.load(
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

  // Screenshot mode (demo web builds only): ?shot=home&lang=ar&theme=dark
  final shot = readShotConfig();
  if (shot != null && repository is DemoRepository) {
    settings = settings.copyWith(
      locale: Locale(shot.lang),
      themeMode: shot.theme,
      onboarded: true,
    );
    repository.signInDemoNow();
  }

  runApp(
    ProviderScope(
      overrides: [
        repositoryProvider.overrideWithValue(repository),
        initialSettingsProvider.overrideWithValue(settings),
      ],
      child: OstaApp(
        home: shot != null && repository is DemoRepository
            ? shotScreen(shot.screen)
            : null,
      ),
    ),
  );
}
