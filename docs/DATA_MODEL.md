# Modèle de données (Firestore)

Une **demi-journée** se note sous forme de clé texte : `AAAA-MM-JJ-am` ou `AAAA-MM-JJ-pm`.
L'ordre alphabétique de ces clés est aussi l'ordre chronologique.

## `users/{uid}`
Créé à la main dans la console Firebase (voir SETUP.md).

| Champ | Type | |
|---|---|---|
| `role` | `"giver"` \| `"aria"` | Détermine l'écran d'accueil |
| `name` | string | Prénom affiché |
| `fids` | string[] | Identifiants d'installation FCM des téléphones, pour les notifications |

## `grants/{id}`
Crédits ajoutés par le donneur.

| Champ | Type | |
|---|---|---|
| `halfDays` | int > 0 | Nombre de demi-journées ajoutées |
| `note` | string? | Ex. « congés de Noël » |
| `revoked` | bool | `true` si l'ajout a été retiré |
| `createdAt` | timestamp | |

## `bookings/{id}`
Réservations d'Aria.

| Champ | Type | |
|---|---|---|
| `start` | clé de demi-journée | Début (inclus) |
| `end` | clé de demi-journée | Fin (incluse), avancée si la réservation est annulée en cours de période |
| `originalEnd` | clé de demi-journée | Fin choisie à la réservation |
| `cost` | int | Demi-journées ouvrées réellement consommées (0 si annulée avant le début) |
| `status` | `"active"` \| `"cancelled"` | |
| `refund` | int? | Crédits rendus lors de l'annulation |
| `tasks` | `{id, label}[]` | Copie des tâches au moment de la réservation |
| `doneTaskIds` | string[] | Tâches cochées comme faites |
| `note` | string? | |
| `createdAt`, `cancelledAt` | timestamp | |

## `taskRequests/{id}`
Demandes de tâches un jour non réservé (sans crédit).

| Champ | Type | |
|---|---|---|
| `day` | `AAAA-MM-JJ` | |
| `status` | `"active"` \| `"cancelled"` | |
| `tasks` | `{id, label}[]` | |
| `doneTaskIds` | string[] | |
| `note` | string? | |
| `createdAt`, `cancelledAt` | timestamp | |

## `tasks/{id}`
Catalogue de tâches. Il est rempli automatiquement au premier lancement, puis enrichi par Aria.

| Champ | Type | |
|---|---|---|
| `label` | string | |
| `emoji` | string? | |
| `usageCount` | int | Les tâches les plus utilisées s'affichent en premier |
| `createdAt` | timestamp | |

## Solde
Le solde n'est pas stocké : chaque téléphone le calcule.

```
solde = Σ grants.halfDays (non retirés) − Σ bookings.cost
```
