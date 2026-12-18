import 'package:aria_time/domain/booking_rules.dart';
import 'package:aria_time/domain/french_calendar.dart';
import 'package:aria_time/domain/half_day.dart';
import 'package:flutter_test/flutter_test.dart';

Slot am(int y, int m, int d) => Slot(DateTime(y, m, d), Half.am);
Slot pm(int y, int m, int d) => Slot(DateTime(y, m, d), Half.pm);

void main() {
  group('Slot', () {
    test('clé texte aller-retour', () {
      final s = pm(2026, 12, 15);
      expect(s.key, '2026-12-15-pm');
      expect(Slot.fromKey(s.key), s);
    });

    test('demi-journée suivante', () {
      expect(am(2026, 12, 31).next(), pm(2026, 12, 31));
      expect(pm(2026, 12, 31).next(), am(2027, 1, 1));
    });

    test('ordre, y compris autour du changement d\'heure', () {
      expect(pm(2026, 3, 28) < am(2026, 3, 29), isTrue);
      expect(pm(2026, 3, 29).next(), am(2026, 3, 30));
      expect(slotsBetween(am(2026, 3, 28), pm(2026, 3, 30)).length, 6);
    });

    test('les clés se trient comme les demi-journées', () {
      final keys = [
        pm(2026, 12, 15),
        am(2026, 12, 15),
        am(2026, 12, 14),
      ].map((s) => s.key).toList()..sort();
      expect(keys, ['2026-12-14-am', '2026-12-15-am', '2026-12-15-pm']);
    });
  });

  group('Calendrier français', () {
    test('dimanche de Pâques', () {
      expect(easterSunday(2025), DateTime(2025, 4, 20));
      expect(easterSunday(2026), DateTime(2026, 4, 5));
      expect(easterSunday(2027), DateTime(2027, 3, 28));
    });

    test('fériés mobiles 2026', () {
      expect(holidayName(DateTime(2026, 4, 6)), 'Lundi de Pâques');
      expect(holidayName(DateTime(2026, 5, 14)), 'Ascension');
      expect(holidayName(DateTime(2026, 5, 25)), 'Lundi de Pentecôte');
    });

    test('jours ouvrés', () {
      expect(isWorkingDay(DateTime(2026, 12, 14)), isTrue); // lundi
      expect(isWorkingDay(DateTime(2026, 12, 19)), isFalse); // samedi
      expect(isWorkingDay(DateTime(2026, 12, 25)), isFalse); // Noël, vendredi
    });
  });

  group('Coût d\'une période', () {
    test('une demi-journée', () {
      expect(Period(am(2026, 12, 14), am(2026, 12, 14)).cost, 1);
    });

    test('une journée entière', () {
      expect(Period(am(2026, 12, 14), pm(2026, 12, 14)).cost, 2);
    });

    test('après-midi au lendemain matin', () {
      expect(Period(pm(2026, 12, 14), am(2026, 12, 15)).cost, 2);
    });

    test('le week-end n\'est pas décompté', () {
      // Vendredi 18 matin → lundi 21 après-midi : vendredi (2) + week-end (0) + lundi (2).
      expect(Period(am(2026, 12, 18), pm(2026, 12, 21)).cost, 4);
    });

    test('un jour férié n\'est pas décompté', () {
      // Lundi 21 → vendredi 25 décembre 2026 (Noël) : 4 jours ouvrés.
      expect(Period(am(2026, 12, 21), pm(2026, 12, 25)).cost, 8);
    });
  });

  group('Validation d\'une réservation', () {
    final now = DateTime(2026, 12, 14, 10);

    test('réservation valide', () {
      expect(
        validateBooking(
          period: Period(am(2026, 12, 15), pm(2026, 12, 16)),
          currentBalance: 4,
          occupied: const [],
          now: now,
        ),
        isNull,
      );
    });

    test('solde insuffisant', () {
      expect(
        validateBooking(
          period: Period(am(2026, 12, 15), pm(2026, 12, 16)),
          currentBalance: 3,
          occupied: const [],
          now: now,
        ),
        contains('Il faut 4 crédits'),
      );
    });

    test('début un samedi refusé', () {
      expect(
        validateBooking(
          period: Period(am(2026, 12, 19), pm(2026, 12, 21)),
          currentBalance: 10,
          occupied: const [],
          now: now,
        ),
        contains('jour ouvré'),
      );
    });

    test('chevauchement refusé', () {
      expect(
        validateBooking(
          period: Period(pm(2026, 12, 15), pm(2026, 12, 15)),
          currentBalance: 10,
          occupied: [Period(am(2026, 12, 15), pm(2026, 12, 15))],
          now: now,
        ),
        contains('chevauche'),
      );
    });

    test('demi-journées voisines acceptées', () {
      expect(
        validateBooking(
          period: Period(pm(2026, 12, 15), pm(2026, 12, 15)),
          currentBalance: 10,
          occupied: [Period(am(2026, 12, 15), am(2026, 12, 15))],
          now: now,
        ),
        isNull,
      );
    });

    test('matin du jour même refusé une fois l\'après-midi commencé', () {
      final afternoon = DateTime(2026, 12, 14, 14);
      expect(
        validateBooking(
          period: Period(am(2026, 12, 14), pm(2026, 12, 14)),
          currentBalance: 10,
          occupied: const [],
          now: afternoon,
        ),
        contains('déjà passé'),
      );
      expect(
        validateBooking(
          period: Period(pm(2026, 12, 14), pm(2026, 12, 14)),
          currentBalance: 10,
          occupied: const [],
          now: afternoon,
        ),
        isNull,
      );
    });

    test('passé refusé', () {
      expect(
        validateBooking(
          period: Period(am(2026, 12, 11), am(2026, 12, 11)),
          currentBalance: 10,
          occupied: const [],
          now: now,
        ),
        contains('passé'),
      );
    });
  });

  group('Demande de tâches hors réservation', () {
    final now = DateTime(2026, 12, 14, 10);

    test('jour libre accepté, même un samedi', () {
      expect(
        validateTaskRequest(
          day: DateTime(2026, 12, 19),
          taskCount: 1,
          occupied: const [],
          now: now,
        ),
        isNull,
      );
    });

    test('jour réservé refusé', () {
      expect(
        validateTaskRequest(
          day: DateTime(2026, 12, 15),
          taskCount: 1,
          occupied: [Period(pm(2026, 12, 15), pm(2026, 12, 15))],
          now: now,
        ),
        contains('déjà réservé'),
      );
    });

    test('aucune tâche refusé', () {
      expect(
        validateTaskRequest(
          day: DateTime(2026, 12, 16),
          taskCount: 0,
          occupied: const [],
          now: now,
        ),
        isNotNull,
      );
    });
  });

  group('Annulation', () {
    // Lundi 21 matin → mercredi 23 après-midi : 6 demi-journées.
    final period = Period(am(2026, 12, 21), pm(2026, 12, 23));

    test('avant le début : tout est rendu', () {
      final r = cancelAt(period, DateTime(2026, 12, 20, 22))!;
      expect(r.isFull, isTrue);
      expect(r.refund, 6);
      expect(r.newCost, 0);
    });

    test('en cours, mardi 10 h : lundi + mardi matin consommés', () {
      final r = cancelAt(period, DateTime(2026, 12, 22, 10))!;
      expect(r.isFull, isFalse);
      expect(r.newEnd, am(2026, 12, 22));
      expect(r.newCost, 3);
      expect(r.refund, 3);
    });

    test('dernière demi-journée entamée : plus rien à annuler', () {
      expect(cancelAt(period, DateTime(2026, 12, 23, 14)), isNull);
    });

    test('à 8 h pile, le matin est entamé', () {
      final r = cancelAt(period, DateTime(2026, 12, 21, morningStartHour))!;
      expect(r.newEnd, am(2026, 12, 21));
      expect(r.refund, 5);
    });
  });

  group('Premier créneau réservable', () {
    test('lundi 10 h : le matin même', () {
      expect(firstBookableSlot(DateTime(2026, 12, 14, 10)), am(2026, 12, 14));
    });

    test('lundi 17 h : l\'après-midi même', () {
      expect(firstBookableSlot(DateTime(2026, 12, 14, 17)), pm(2026, 12, 14));
    });

    test('vendredi soir après minuit : lundi matin', () {
      // Samedi 19 décembre, 1 h du matin.
      expect(firstBookableSlot(DateTime(2026, 12, 19, 1)), am(2026, 12, 21));
    });

    test('le jour de Noël : saute Noël et le week-end', () {
      // Vendredi 25 décembre 2026 (Noël), samedi, dimanche → lundi 28.
      expect(firstBookableSlot(DateTime(2026, 12, 25, 9)), am(2026, 12, 28));
    });
  });

  test('solde', () {
    expect(balance(grantedHalfDays: [4, 6], bookingCosts: [3, 0, 2]), 5);
  });
}
