# Installation pas à pas

Compte une petite heure la première fois. Tout se fait depuis ton ordinateur (macOS, Windows ou Linux).

## 1. Outils à installer

1. **Flutter** : suis le guide officiel pour Android sur https://docs.flutter.dev/get-started/install.
   Il installe aussi Android Studio et le SDK Android.
2. Vérifie l'installation :
   ```bash
   flutter doctor
   ```
   Les lignes *Flutter* et *Android toolchain* doivent être vertes. Le reste ne nous sert pas.
3. **Node.js 22**, pour les Cloud Functions : https://nodejs.org.
4. **CLI Firebase** et **CLI FlutterFire** :
   ```bash
   npm install -g firebase-tools
   dart pub global activate flutterfire_cli
   ```
   Si `flutterfire` n'est pas trouvé ensuite, ajoute `~/.pub-cache/bin` à ton `PATH`.

## 2. Récupérer les dépendances

Depuis la racine du dépôt :

```bash
flutter pub get
flutter test        # les tests des règles métier doivent tous passer
```

## 3. Créer le projet Firebase

> La console Firebase a changé de menus fin 2026 (il n'y a plus de menu « Créer » / *Build*).
> Les noms ci-dessous correspondent à la nouvelle navigation ; ils peuvent encore bouger.

1. Va sur https://console.firebase.google.com et crée un projet, par exemple `aria-time`.
   Google Analytics ne sert à rien ici : tu peux le désactiver.
2. **Forfait Blaze** : *Paramètres* > *Utilisation et facturation* > *Détails et paramètres*,
   puis change de forfait pour **Blaze** et lie une carte bancaire.
   La console propose ensuite de créer une **alerte de budget** : mets 1 €.
   Sur la même page, la carte *Plafonds de dépenses par service* permet aussi de plafonner
   **Cloud Functions** (par exemple à 1 €/mois) : au-delà, le service s'arrête jusqu'au mois suivant.
3. **Authentification** : menu *Sécurité* > *Authentication*.
   - Onglet *Mode de connexion* (*Sign-in method*) : active **Adresse e-mail/Mot de passe**.
   - Onglet *Utilisateurs* : ajoute deux comptes, le tien et celui d'Aria.
     Note les deux **UID** affichés dans la liste.
4. **Base de données** : menu *Bases de données* (*Bases de données et stockage*) > *Firestore* > *Créer une base de données*.
   - Édition : *Standard*.
   - Emplacement : **europe-west1 (Belgique)**. Il doit être identique à celui des Cloud Functions.
   - Mode : *production*. Les vraies règles seront déployées à l'étape 5.

## 4. Relier l'application au projet

Depuis la racine du dépôt :

```bash
firebase login
firebase use --add            # choisis ton projet, alias "default"
flutterfire configure --platforms=android
```

`flutterfire configure` remplace `lib/firebase_options.dart` et ajoute `android/app/google-services.json`.
Ces fichiers peuvent être commités : ils ne contiennent pas de secret.

## 5. Déployer les règles et les notifications

```bash
cd functions && npm install && cd ..
firebase deploy --only firestore,functions
```

Le premier déploiement peut prendre quelques minutes et demander d'activer certaines API Google Cloud :
réponds oui.

## 6. Déclarer les deux comptes

Dans **Firestore Database** > *Démarrer une collection* :

- ID de la collection : `users`
- Premier document : l'**ID du document** est ton UID, avec ces champs :

| Champ | Type | Valeur |
|---|---|---|
| `role` | string | `giver` |
| `name` | string | ton prénom |
| `fids` | array | (vide) |

Ajoute ensuite un second document dans `users`, avec l'UID d'Aria, `role` = `aria` et son prénom.

> Si tu oublies cette étape, l'application affiche « Ce compte n'est pas encore configuré » avec l'UID à copier.

## 7. Installer sur les téléphones

**Option A : par câble USB.** Active le *mode développeur* et le *débogage USB* sur le téléphone, branche-le, puis :
```bash
flutter run --release
```

**Option B : par fichier APK.**
```bash
flutter build apk --release
```
Le fichier se trouve dans `build/app/outputs/flutter-apk/app-release.apk`.
Envoie-le sur le téléphone, ouvre-le et autorise l'installation depuis cette source.

Au premier lancement, connecte-toi avec le bon compte et **accepte les notifications**.

## En cas de problème

- **« permission-denied » à l'écran** : les règles ne sont pas déployées (étape 5), ou le document
  `users/<uid>` manque ou est mal rempli (étape 6).
- **Pas de notification** : vérifie que le téléphone a autorisé les notifications pour Aria Time, que le champ
  `fids` du compte contient un identifiant, et regarde les journaux dans
  la console Firebase > *Functions* > *Journaux*.
