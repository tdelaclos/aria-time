# Aria Time — Cahier des charges

> Document vivant : il évolue au fil de nos échanges. Les points encore ouverts sont listés à la fin.

## 1. Contexte

L'application s'appelle **« Pour toi »**, avec un sablier pour icône.


L'idée est d'offrir « du temps » à Aria. Je pose des jours de congé pour la décharger de certaines tâches.
Ces jours deviennent des **crédits** qu'elle dépense librement : elle réserve des créneaux sur un calendrier
et peut y associer des tâches à me déléguer.

Le cadre est **informel** : l'application est à usage privé, sur deux téléphones, et n'est pas destinée à être distribuée.

## 2. Utilisateurs et terminaux

| Rôle | Qui | Terminal (v1) | Ce qu'il fait |
|---|---|---|---|
| **Donneur** | moi | Android | Ajoute des crédits, reçoit les notifications, consulte le tableau de bord |
| **Bénéficiaire** | Aria | Android | Consulte son solde, réserve des créneaux, associe des tâches |

Pour l'instant, la v1 tourne sur deux Android. Une version iOS pour le donneur pourra venir plus tard : la stack retenue doit le permettre.

## 3. Règles fonctionnelles

### 3.1 Crédits
- L'unité de base est la **demi-journée** (matin ou après-midi). Une journée vaut 2 crédits.
- **Seul le donneur alimente le solde** : il « pousse » des crédits depuis son application, au fil de l'eau,
  avec une note facultative (ex. « congés de Noël »). Aria reçoit une notification à chaque ajout.
- Le donneur peut corriger une erreur de saisie en retirant un ajout.
- Le solde se calcule ainsi : crédits accordés − crédits consommés par les réservations actives.
- Les crédits **n'expirent pas**.

### 3.2 Réservations
- Aria choisit une **période** : un début (date + matin/après-midi) et une fin (date + matin/après-midi).
- Une période peut couvrir **plusieurs jours consécutifs**.
- Seuls les **jours ouvrés** sont réservables : du lundi au vendredi, hors jours fériés français.
  Les jours fériés suivent la même règle que le week-end.
  Si une période enjambe un week-end ou un jour férié, ces jours ne sont pas décomptés.
- Le coût de la réservation est le nombre de demi-journées ouvrées couvertes. Il ne peut pas dépasser le solde.
- Deux réservations ne peuvent pas se chevaucher.
- Il n'y a **aucun délai minimum** : une réservation peut commencer dès le prochain créneau.
- Le donneur **n'a pas à valider** : la réservation est effective dès sa création.
- Une réservation peut porter une note libre.
- **Annulation** : Aria peut annuler une réservation à tout moment, et le donneur est notifié.
  - Si la période n'a pas commencé, tous les crédits sont rendus.
  - Si la période a commencé, seules les demi-journées pas encore entamées sont rendues.
    La réservation est alors raccourcie : elle reste visible dans l'historique avec sa durée réellement consommée.

### 3.3 Tâches
- Il existe un **catalogue de tâches** prédéfinies (ex. courses, ménage, linge, repas, rendez-vous, enfants…).
- Aria peut **créer une nouvelle tâche** à la volée. Elle rejoint alors le catalogue et sera plus facile à sélectionner la fois suivante.
- Une réservation peut avoir **0 à n tâches** associées.
- *Bonus* : cocher une tâche comme faite.
- Aria peut **retirer une tâche** d'une réservation ou d'une demande à venir, sans annuler le reste.
  Si c'était la seule tâche d'une demande, la demande est annulée. Le donneur est notifié.

### 3.4 Demandes de tâches hors réservation
- Aria peut **envoyer des tâches à faire un jour non réservé**. Elle choisit un jour et des tâches
  (prises dans le catalogue ou créées à la volée), et peut ajouter une note.
- Ces demandes **ne coûtent aucun crédit**.
- Le donneur est notifié dès l'envoi.

### 3.5 Notifications
Côté donneur :
1. **À la création d'une réservation** : la notification indique la période, le nombre de demi-journées et les tâches.
2. **À l'annulation d'une réservation**, avec le nombre de crédits rendus.
3. **À la réception d'une demande de tâches hors réservation.**
4. **Au retrait d'une tâche** d'une réservation ou d'une demande.

Côté Aria :
5. **À l'ajout de crédits** : la notification indique le nombre de crédits ajoutés.

### 3.7 Horaires des demi-journées
- Le **matin** commence à 8 h et l'**après-midi** à 13 h (heure de Paris).
- Ces horaires servent à savoir si une demi-journée est déjà entamée, par exemple lors d'une annulation.
  Ce sont des constantes, faciles à modifier dans le code.

### 3.6 Tableau de bord (côté donneur)
- Solde actuel, crédits accordés et crédits consommés.
- Réservations à venir et passées, avec leurs tâches.
- Demandes de tâches hors réservation.
- **Vue calendrier** mensuelle, pour les deux : demi-journées réservées, demandes de tâches,
  week-ends et jours fériés. Un appui sur un jour affiche son détail.

### 3.6 bis Effacer les historiques
- « Effacer l'historique » masque les réservations et les demandes passées ou annulées, sur les deux téléphones.
- « Effacer la liste » (donneur) masque les lignes de la liste des crédits accordés.
- Rien n'est supprimé de la base : les entrées sont **archivées**, et le **solde ne change pas**.

## 4. Pistes pour la v2

- **Crédits spéciaux « week-end et jours fériés »** : une sorte de dérogation pour réserver un samedi,
  un dimanche ou un jour férié. C'est un type de crédit distinct des crédits normaux, à définir plus tard.
- **Rappels** : une notification au démarrage d'une période réservée, et le jour J d'une demande de tâches.
- Application iOS pour le donneur.

## 5. Points ouverts

Aucun pour l'instant.

## 6. Choix techniques (validés)

- **Flutter** pour l'application, avec une seule base de code et deux rôles.
- **Firebase** sur le forfait Blaze, avec une alerte de budget : Authentication, Firestore, Cloud Messaging et Cloud Functions.
