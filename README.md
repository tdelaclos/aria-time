# Aria Time

Application privée pour offrir du temps : des crédits de demi-journées qu'Aria réserve sur un calendrier,
avec des tâches à déléguer. Le donneur est notifié à chaque réservation et au démarrage de chaque période.

- Cahier des charges : [docs/SPEC.md](docs/SPEC.md)

## Architecture envisagée (à valider)

- **Application mobile** : une seule base de code, avec deux rôles (donneur / bénéficiaire) déterminés par le compte connecté.
  Framework pressenti : **Flutter**, qui garde ouverte une version iOS par la suite.
- **Backend** : **Firebase**
  - Authentification : deux comptes seulement.
  - Firestore : crédits, réservations, catalogue de tâches, avec synchronisation temps réel.
  - Cloud Messaging (FCM) : notifications push.
  - Cloud Functions : envoi de la notification à la création d'une réservation, plus une fonction planifiée
    pour le rappel au démarrage de la période.
- **Distribution** : APK installé directement sur les deux téléphones, sans passer par le Play Store.
