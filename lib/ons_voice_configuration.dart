import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import 'ons_voice_gateway.dart';

class OnsVoiceConfiguration {
  const OnsVoiceConfiguration({required this.endpoint, required this.firebase});

  final Uri endpoint;
  final FirebaseOptions firebase;

  static OnsVoiceConfiguration? fromDefines() {
    const url = String.fromEnvironment('ONS_VOICE_ENDPOINT');
    const apiKey = String.fromEnvironment('ONS_FIREBASE_API_KEY');
    const appId = String.fromEnvironment('ONS_FIREBASE_APP_ID');
    const sender = String.fromEnvironment('ONS_FIREBASE_SENDER_ID');
    const project = String.fromEnvironment('ONS_FIREBASE_PROJECT_ID');
    const values = [url, apiKey, appId, sender, project];
    if (values.every((value) => value.isEmpty)) return null;
    if (values.any((value) => value.isEmpty)) {
      throw const OnsVoiceError('bad_configuration');
    }
    final uri = Uri.tryParse(url);
    if (uri == null) throw const OnsVoiceError('bad_configuration');
    return OnsVoiceConfiguration(
      endpoint: uri,
      firebase: const FirebaseOptions(
        apiKey: apiKey,
        appId: appId,
        messagingSenderId: sender,
        projectId: project,
      ),
    );
  }

  OnsVoiceGateway gateway() {
    Future<FirebaseAuth>? instance;
    Future<User?>? signIn;
    Future<FirebaseAuth> auth() async {
      const name = 'onsVoice';
      final app = Firebase.apps.any((app) => app.name == name)
          ? Firebase.app(name)
          : await Firebase.initializeApp(name: name, options: firebase);
      return FirebaseAuth.instanceFor(app: app);
    }

    Future<String> token(bool forceRefresh) async {
      final pending = instance ??= auth();
      late final FirebaseAuth firebaseAuth;
      try {
        firebaseAuth = await pending;
      } catch (error) {
        if (identical(instance, pending)) instance = null;
        rethrow;
      }
      var user = firebaseAuth.currentUser;
      if (user == null) {
        final pendingSignIn = signIn ??= firebaseAuth.signInAnonymously().then(
          (result) => result.user,
        );
        try {
          user = await pendingSignIn;
        } finally {
          if (identical(signIn, pendingSignIn)) signIn = null;
        }
      }
      final value = await user?.getIdToken(forceRefresh);
      if (value == null || value.isEmpty) {
        throw const OnsVoiceError('authentication_required');
      }
      return value;
    }

    return OnsHttpVoiceGateway(endpoint: endpoint, idToken: token);
  }
}
