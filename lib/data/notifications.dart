/// Abonnement aux notifications push (Firebase Cloud Messaging).
///
/// L'envoi se fait côté serveur, dans les Cloud Functions (dossier functions/).
/// Ici, le téléphone demande l'autorisation et enregistre son jeton FCM dans `users/{uid}`.
library;

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

import 'repository.dart';

/// Clé du ScaffoldMessenger de l'application, pour afficher les notifications reçues
/// pendant que l'application est ouverte (Android ne les affiche pas d'elle-même dans ce cas).
final messengerKey = GlobalKey<ScaffoldMessengerState>();

bool _listening = false;

Future<void> registerForNotifications(Repository repo, String uid) async {
  final messaging = FirebaseMessaging.instance;
  await messaging.requestPermission();

  final token = await messaging.getToken();
  if (token != null) await repo.saveFcmToken(uid, token);
  messaging.onTokenRefresh.listen((t) => repo.saveFcmToken(uid, t));

  if (_listening) return;
  _listening = true;
  FirebaseMessaging.onMessage.listen((message) {
    final n = message.notification;
    if (n == null) return;
    messengerKey.currentState?.showSnackBar(
      SnackBar(
        content: Text([n.title, n.body].whereType<String>().join('\n')),
        duration: const Duration(seconds: 6),
      ),
    );
  });
}
