// Configuration Firebase du projet `aria-time`.
//
// Générée à partir de android/app/google-services.json, comme le ferait
// `flutterfire configure`. Ces valeurs ne sont pas secrètes : l'accès aux données
// est protégé par l'authentification et par les règles de firestore.rules.

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform => switch (defaultTargetPlatform) {
        TargetPlatform.android => android,
        _ => throw UnsupportedError(
            'Aria Time n\'est configuré que pour Android pour l\'instant.',
          ),
      };

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCEvF9q1ddYBNWncfX97DjL4XH_GsYa_vc',
    appId: '1:436056969645:android:6ba8e200776ab0aea6d124',
    messagingSenderId: '436056969645',
    projectId: 'aria-time',
    storageBucket: 'aria-time.firebasestorage.app',
  );
}
