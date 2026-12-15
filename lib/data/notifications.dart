/// Abonnement aux notifications push (Firebase Cloud Messaging).
///
/// L'envoi se fait côté serveur, dans les Cloud Functions (dossier functions/).
/// Ici, le téléphone demande l'autorisation, s'enregistre auprès de FCM et range son
/// identifiant d'installation (FID) dans `users/{uid}.fids`.
///
/// L'enregistrement par FID est activé dans android/app/src/main/AndroidManifest.xml
/// (`firebase_messaging_installation_id_enabled`).
library;

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:material_ui/material_ui.dart';

import 'repository.dart';

/// Clé du ScaffoldMessenger de l'application, pour afficher les notifications reçues
/// pendant que l'application est ouverte (Android ne les affiche pas d'elle-même dans ce cas).
final messengerKey = GlobalKey<ScaffoldMessengerState>();

bool _listening = false;

Future<void> registerForNotifications(Repository repo, String uid) async {
  final messaging = FirebaseMessaging.instance;
  await messaging.requestPermission();

  if (!_listening) {
    _listening = true;
    // À écouter avant d'appeler register() pour ne pas manquer le premier événement.
    messaging.onRegistered.listen((fid) => repo.saveFid(uid, fid));
    messaging.onUnregistered.listen((fid) => repo.removeFid(uid, fid));
    FirebaseMessaging.onMessage.listen(_showInApp);
  }
  await messaging.register();
}

void _showInApp(RemoteMessage message) {
  final n = message.notification;
  if (n == null) return;
  messengerKey.currentState?.showSnackBar(
    SnackBar(
      content: Text([n.title, n.body].whereType<String>().join('\n')),
      duration: const Duration(seconds: 6),
    ),
  );
}
