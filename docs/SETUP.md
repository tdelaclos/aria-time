# Installation pas à pas

Compte une petite heure la première fois. Le guide est écrit pour **Windows**.

Tu n'as **pas besoin d'installer Flutter** : l'application est compilée à partir du dépôt, et tu reçois l'APK
directement. Sur ton ordinateur, il faut seulement **Git** et **Node.js**, pour déployer la partie serveur (étape 4).

> La console Firebase a changé de menus fin 2026 : il n'y a plus de menu *Build* / « Créer ».
> Les noms ci-dessous correspondent à la nouvelle navigation, et ils peuvent encore bouger.

## 1. Créer le projet Firebase

1. Va sur https://console.firebase.google.com et crée un projet, par exemple `aria-time`.
   Google Analytics ne sert à rien ici : tu peux le désactiver.
2. **Forfait Blaze** : *Paramètres* > *Utilisation et facturation* > *Détails et paramètres*,
   puis passe au forfait **Blaze** et lie une carte bancaire.
   La console propose ensuite de créer une **alerte de budget** : mets 1 €.
   Sur la même page, la carte *Plafonds de dépenses par service* permet aussi de plafonner
   **Cloud Functions**, par exemple à 1 €/mois. Au-delà, le service s'arrête jusqu'au mois suivant.
3. **Authentification** : menu *Sécurité* > *Authentication*.
   - Onglet *Mode de connexion* (*Sign-in method*) : active **Adresse e-mail/Mot de passe**.
   - Onglet *Utilisateurs* : ajoute deux comptes, le tien et celui d'Aria.
     Note les deux **UID** affichés dans la liste.
4. **Base de données** : menu *Bases de données* (*Bases de données et stockage*) > *Firestore* > *Créer une base de données*.
   - Édition : *Standard*.
   - Emplacement : **europe-west1 (Belgique)**. Il doit être identique à celui des Cloud Functions.
   - Mode : *production*. Les vraies règles seront déployées à l'étape 4.

## 2. Déclarer l'application Android dans Firebase

1. Menu *Paramètres* > *Général* (paramètres du projet), section *Vos applications* :
   clique sur **Ajouter une application**, puis sur l'icône **Android**.
2. Remplis :
   - Nom du package Android : `fr.tdelaclos.aria_time` (exactement celui-ci) ;
   - Pseudo de l'application : `Aria Time` ;
   - Certificat SHA-1 : laisse vide.
3. Clique sur *Enregistrer l'application*, puis **télécharge `google-services.json`**.
4. Les étapes suivantes de l'assistant (ajouter le SDK, Gradle…) sont déjà faites dans le dépôt :
   clique sur *Suivant* jusqu'au bout.
5. **Envoie le fichier `google-services.json` à Claude** dans la conversation. Il l'ajoute au dépôt
   et génère la configuration de l'application. Ce fichier ne contient pas de secret.

## 3. Outils à installer sur Windows

1. **Git for Windows** : https://git-scm.com/download/win. Garde les options par défaut.
2. **Node.js**, version **LTS** : https://nodejs.org. Garde les options par défaut.
3. Ouvre **PowerShell** : touche Windows, tape « PowerShell », puis Entrée.
   Installe la CLI Firebase :
   ```powershell
   npm install -g firebase-tools
   ```
   Si PowerShell répond que « l'exécution de scripts est désactivée sur ce système », lance une fois
   la commande suivante, puis réessaie :
   ```powershell
   Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
   ```

## 4. Déployer les règles et les notifications

Toujours dans PowerShell :

```powershell
cd $HOME\Documents
git clone https://github.com/tdelaclos/aria-time.git
cd aria-time
```

Tu es maintenant **à la racine du dépôt** : c'est là que se tapent les commandes suivantes.
Si GitHub demande de te connecter (le dépôt est privé), une fenêtre de connexion s'ouvre : accepte.

```powershell
firebase login
firebase use --add
```
- `firebase login` ouvre le navigateur pour te connecter avec ton compte Google.
- `firebase use --add` te demande de choisir ton projet, puis un alias : tape `default`.

Puis :

```powershell
cd functions
npm install
cd ..
firebase deploy --only firestore,functions
```

Le premier déploiement peut prendre quelques minutes et demander d'activer certaines API Google Cloud :
réponds oui.

### Mettre à jour le serveur

Quand une nouvelle version modifie les règles ou les notifications (c'est le cas de la 0.3.0),
redéploie depuis la racine du dépôt :
```powershell
cd $HOME\Documents\aria-time
git pull
cd functions
npm install
cd ..
firebase deploy --only firestore,functions
```

## 5. Déclarer les deux comptes

Menu *Bases de données* > *Firestore* > *Démarrer une collection* :

- ID de la collection : `users`
- Premier document : l'**ID du document** est ton UID, avec ces champs :

| Champ | Type | Valeur |
|---|---|---|
| `role` | string | `giver` |
| `name` | string | ton prénom |
| `fids` | array | (vide) |

Ajoute ensuite un second document dans `users`, avec l'UID d'Aria, `role` = `aria` et son prénom.

> Si tu oublies cette étape, l'application affiche « Ce compte n'est pas encore configuré », avec l'UID à copier.

## 6. Installer sur les téléphones

Claude t'envoie le fichier **`app-release.apk`**.
Copie-le sur chaque téléphone, par exemple par e-mail, Google Drive ou câble USB, puis ouvre-le.
Android demande d'autoriser l'installation depuis cette source : accepte.

Au premier lancement, connecte-toi avec le bon compte et **accepte les notifications**.

## En cas de problème

- **« permission-denied » à l'écran** : les règles ne sont pas déployées (étape 4), ou le document
  `users/<uid>` manque ou est mal rempli (étape 5).
- **Pas de notification** : vérifie que le téléphone a autorisé les notifications pour Aria Time, que le champ
  `fids` du compte contient un identifiant, et regarde les journaux dans
  la console Firebase, rubrique *Functions*.

## Pour aller plus loin (facultatif)

Pour compiler l'application toi-même, installe Flutter (https://docs.flutter.dev/get-started/install),
puis, à la racine du dépôt : `flutter test` et `flutter build apk --release`.
