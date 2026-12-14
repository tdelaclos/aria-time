# Aria Time — Cahier des charges

> Document vivant : il évolue au fil de nos échanges. Les points encore ouverts sont listés à la fin.

## 1. Contexte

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
- Le donneur ajoute des crédits au fil de l'eau, avec une note facultative (ex. « congés de Noël »).
- Le solde se calcule ainsi : crédits accordés − crédits consommés par les réservations actives.

### 3.2 Réservations
- Aria choisit une **période** : un début (date + matin/après-midi) et une fin (date + matin/après-midi).
- Une période peut couvrir **plusieurs jours consécutifs**.
- Le coût de la réservation est le nombre de demi-journées couvertes. Il ne peut pas dépasser le solde.
- Le donneur **n'a pas à valider** : la réservation est effective dès sa création.
- Une réservation peut porter une note libre.

### 3.3 Tâches
- Il existe un **catalogue de tâches** prédéfinies (ex. courses, ménage, linge, repas, rendez-vous, enfants…).
- Aria peut **créer une nouvelle tâche** à la volée. Elle rejoint alors le catalogue et sera plus facile à sélectionner la fois suivante.
- Une réservation peut avoir **0 à n tâches** associées.
- *Bonus* : cocher une tâche comme faite.

### 3.4 Notifications (côté donneur)
1. **À la création d'une réservation** : la notification indique la période, le nombre de demi-journées et les tâches.
2. **Au démarrage de la période** : rappel de la liste des tâches à effectuer.

### 3.5 Tableau de bord (côté donneur)
- Solde actuel, crédits accordés et crédits consommés.
- Réservations à venir et passées, avec leurs tâches.
- Vue calendrier des créneaux réservés.

## 4. Points ouverts

- [ ] Annulation d'une réservation par Aria : est-ce autorisé ? Le crédit est-il rendu ?
- [ ] Jours réservables : seulement les jours ouvrés, ou aussi les week-ends et jours fériés ?
- [ ] Délai minimum entre la réservation et le début de la période (le temps pour moi de poser le congé) ?
- [ ] Les crédits expirent-ils (ex. fin d'année) ?
- [ ] Stack technique : à valider (voir README).
