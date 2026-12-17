/// Règles métier des crédits et des réservations, sans dépendance à Firebase.
/// Tout ce fichier est couvert par des tests unitaires (test/booking_rules_test.dart).
library;

import 'french_calendar.dart';
import 'half_day.dart';

/// Une période réservée : de [start] à [end] inclus.
class Period {
  const Period(this.start, this.end);

  final Slot start;
  final Slot end;

  /// Demi-journées ouvrées couvertes : c'est le coût en crédits.
  int get cost =>
      slotsBetween(start, end).where((s) => isWorkingDay(s.date)).length;

  bool overlaps(Period other) => start <= other.end && other.start <= end;

  /// Vrai si la journée [day] est touchée par la période, même pour une seule demi-journée.
  bool touchesDay(DateTime day) {
    final d = DateTime(day.year, day.month, day.day);
    return !d.isBefore(start.date) && !d.isAfter(end.date);
  }

  @override
  String toString() => '$start → $end';
}

/// Solde = crédits accordés − crédits consommés par les réservations.
int balance({
  required Iterable<int> grantedHalfDays,
  required Iterable<int> bookingCosts,
}) =>
    grantedHalfDays.fold(0, (a, b) => a + b) -
    bookingCosts.fold(0, (a, b) => a + b);

/// Vérifie qu'une nouvelle réservation est possible.
/// Renvoie un message d'erreur lisible par Aria, ou `null` si tout va bien.
///
/// [occupied] : périodes des réservations qui consomment encore des crédits.
String? validateBooking({
  required Period period,
  required int currentBalance,
  required Iterable<Period> occupied,
  required DateTime now,
}) {
  final today = DateTime(now.year, now.month, now.day);
  if (period.start.date.isBefore(today)) {
    return 'La période ne peut pas commencer dans le passé.';
  }
  if (!now.isBefore(period.start.next().startsAt)) {
    return 'Ce créneau est déjà passé : choisis un début plus tard.';
  }
  if (period.end < period.start) {
    return 'La fin doit être après le début.';
  }
  if (!isWorkingDay(period.start.date) || !isWorkingDay(period.end.date)) {
    return 'Le début et la fin doivent tomber un jour ouvré '
        '(ni week-end, ni jour férié).';
  }
  final cost = period.cost;
  if (cost == 0) {
    return 'Cette période ne contient aucune demi-journée ouvrée.';
  }
  if (cost > currentBalance) {
    return 'Il faut $cost crédit${cost > 1 ? 's' : ''}, '
        'mais il n\'en reste que $currentBalance.';
  }
  for (final o in occupied) {
    if (period.overlaps(o)) {
      return 'Cette période chevauche une réservation existante.';
    }
  }
  return null;
}

/// Première demi-journée ouvrée qu'on peut encore réserver à l'instant [now].
///
/// Une demi-journée en cours reste réservable : à 10 h, le matin même est proposé.
/// Une fois la suivante commencée, elle ne l'est plus : à 17 h, le matin est passé.
Slot firstBookableSlot(DateTime now) {
  var s = Slot(now, Half.am);
  while (!isWorkingDay(s.date) || !now.isBefore(s.next().startsAt)) {
    s = s.next();
  }
  return s;
}

/// Vérifie qu'une demande de tâches hors réservation est possible.
String? validateTaskRequest({
  required DateTime day,
  required int taskCount,
  required Iterable<Period> occupied,
  required DateTime now,
}) {
  final today = DateTime(now.year, now.month, now.day);
  if (DateTime(day.year, day.month, day.day).isBefore(today)) {
    return 'Le jour ne peut pas être dans le passé.';
  }
  if (taskCount == 0) {
    return 'Choisis au moins une tâche.';
  }
  for (final o in occupied) {
    if (o.touchesDay(day)) {
      return 'Ce jour est déjà réservé : ajoute plutôt les tâches à la réservation.';
    }
  }
  return null;
}

/// Résultat d'une annulation.
class CancelOutcome {
  const CancelOutcome({
    required this.newEnd,
    required this.newCost,
    required this.refund,
  });

  /// Nouvelle fin de la période, ou `null` si la réservation est entièrement annulée.
  final Slot? newEnd;

  /// Demi-journées réellement consommées après annulation.
  final int newCost;

  /// Crédits rendus à Aria.
  final int refund;

  bool get isFull => newEnd == null;
}

/// Calcule l'effet d'une annulation à l'instant [now].
///
/// - Avant le début : tout est rendu.
/// - En cours : les demi-journées déjà entamées restent consommées, les suivantes sont rendues.
/// - Toutes les demi-journées entamées : renvoie `null` (plus rien à annuler).
CancelOutcome? cancelAt(Period period, DateTime now) {
  if (now.isBefore(period.start.startsAt)) {
    return CancelOutcome(newEnd: null, newCost: 0, refund: period.cost);
  }
  Slot? lastStarted;
  for (final s in slotsBetween(period.start, period.end)) {
    if (now.isBefore(s.startsAt)) break;
    lastStarted = s;
  }
  // lastStarted ne peut pas être null ici : le début est déjà entamé.
  if (lastStarted == null || lastStarted == period.end) return null;
  final newCost = Period(period.start, lastStarted).cost;
  return CancelOutcome(
    newEnd: lastStarted,
    newCost: newCost,
    refund: period.cost - newCost,
  );
}
