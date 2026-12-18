import 'package:aria_time/domain/booking_rules.dart';
import 'package:aria_time/domain/half_day.dart';
import 'package:aria_time/domain/moments.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('moments de la journée', () {
    expect(momentOf(DateTime(2026, 12, 18, 7)), DayMoment.morning);
    expect(momentOf(DateTime(2026, 12, 18, 12)), DayMoment.afternoon);
    expect(momentOf(DateTime(2026, 12, 18, 20)), DayMoment.evening);
    expect(momentOf(DateTime(2026, 12, 18, 2)), DayMoment.night);
    expect(greetingFor(DayMoment.evening), 'Bonsoir');
  });

  group('compte à rebours', () {
    final now = DateTime(2026, 12, 18, 20);

    test('dans plusieurs jours', () {
      expect(
        countdownTo(Slot(DateTime(2026, 12, 22), Half.am), now).label,
        'Dans 4 jours',
      );
    });

    test('demain', () {
      expect(
        countdownTo(Slot(DateTime(2026, 12, 19), Half.pm), now).label,
        'Demain',
      );
    });

    test('le jour même', () {
      final morning = DateTime(2026, 12, 18, 6);
      expect(
        countdownTo(Slot(DateTime(2026, 12, 18), Half.am), morning).label,
        'Ce matin',
      );
      expect(
        countdownTo(Slot(DateTime(2026, 12, 18), Half.pm), morning).label,
        'Cet après-midi',
      );
    });

    test('la jauge avance entre la réservation et le début', () {
      final start = Slot(DateTime(2026, 12, 21), Half.am); // lundi 8 h
      final bookedAt = DateTime(2026, 12, 17, 8); // 4 jours avant
      final half = countdownTo(
        start,
        DateTime(2026, 12, 19, 8),
        bookedAt: bookedAt,
      );
      expect(half.progress, closeTo(0.5, 0.01));
    });
  });

  test('pause en cours aujourd\'hui', () {
    final p = Period(
      Slot(DateTime(2026, 12, 17), Half.pm),
      Slot(DateTime(2026, 12, 18), Half.am),
    );
    expect(coversToday(p, DateTime(2026, 12, 18, 15)), isTrue);
    expect(coversToday(p, DateTime(2026, 12, 19, 9)), isFalse);
  });
}
