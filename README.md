# Aria Time

Application privée pour offrir du temps : des crédits de demi-journées qu'Aria réserve sur un calendrier,
avec des tâches à déléguer. Le donneur est notifié de chaque réservation, annulation et demande de tâches.

- Cahier des charges : [docs/SPEC.md](docs/SPEC.md)
- Installation pas à pas : [docs/SETUP.md](docs/SETUP.md)
- Modèle de données : [docs/DATA_MODEL.md](docs/DATA_MODEL.md)

## Architecture

- **Application Flutter** (Android pour la v1). Une seule application, avec deux rôles déterminés par le compte connecté :
  - **Aria** : solde, réservation d'une période, demande de tâches hors réservation, annulation ;
  - **donneur** : tableau de bord, ajout de crédits.
- **Firebase** (forfait Blaze, avec une alerte de budget) :
  - Authentication : deux comptes e-mail/mot de passe ;
  - Firestore : données synchronisées en temps réel ([règles de sécurité](firestore.rules)) ;
  - Cloud Functions ([functions/](functions/src/index.ts)) : notifications push via Cloud Messaging.

## Organisation du code

```
lib/
  domain/      règles métier pures, sans Firebase : demi-journées, jours fériés, coût, annulation
  data/        modèles Firestore, lecture/écriture, abonnement aux notifications
  ui/          écrans : connexion, accueil d'Aria, tableau de bord du donneur
test/          tests unitaires des règles métier
functions/     Cloud Functions (TypeScript) qui envoient les notifications
```

## Commandes utiles

```bash
flutter test                         # tests des règles métier
flutter run                          # lancer sur un téléphone branché
flutter build apk --release          # produire l'APK à installer
cd functions && npm test             # tests des textes de notification
firebase deploy --only firestore,functions
```
