/// Build-time configuration.
///
/// The app runs in **demo mode** by default: everything works offline with
/// seeded data and the demo account `demo@demo.com / demo1234`.
///
/// To use Firebase, build with:
/// ```
/// flutter run --dart-define=OSTA_BACKEND=firebase \
///   --dart-define=FIREBASE_API_KEY=... \
///   --dart-define=FIREBASE_APP_ID=... \
///   --dart-define=FIREBASE_MESSAGING_SENDER_ID=... \
///   --dart-define=FIREBASE_PROJECT_ID=...
/// ```
/// or pass `--dart-define-from-file=config/firebase.json`
/// (copy `config/firebase.example.json`).
class AppConfig {
  const AppConfig._();

  static const String backend =
      String.fromEnvironment('OSTA_BACKEND', defaultValue: 'demo');

  static bool get useFirebase => backend == 'firebase';

  static const String firebaseApiKey =
      String.fromEnvironment('FIREBASE_API_KEY');
  static const String firebaseAppId = String.fromEnvironment('FIREBASE_APP_ID');
  static const String firebaseSenderId =
      String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID');
  static const String firebaseProjectId =
      String.fromEnvironment('FIREBASE_PROJECT_ID');
  static const String firebaseAuthDomain =
      String.fromEnvironment('FIREBASE_AUTH_DOMAIN');
  static const String firebaseStorageBucket =
      String.fromEnvironment('FIREBASE_STORAGE_BUCKET');
  static const String firebaseIosBundleId =
      String.fromEnvironment('FIREBASE_IOS_BUNDLE_ID');

  static const String demoEmail = 'demo@demo.com';
  static const String demoPassword = 'demo1234';

  /// Fixed fees used for the upfront estimate (EGP).
  static const int visitFee = 50;
  static const int serviceFee = 15;
}
