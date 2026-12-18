import 'package:aria_time/data/models.dart';
import 'package:aria_time/data/repository.dart';
import 'package:aria_time/domain/booking_rules.dart';
import 'package:aria_time/domain/half_day.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late FakeFirebaseFirestore db;
  late Repository repo;
  late Map<String, TaskItem> tasks;

  Future<List<Booking>> bookings() async =>
      (await db.collection('bookings').get()).docs
          .map(Booking.fromDoc)
          .toList();
  Future<List<TaskRequest>> requests() async =>
      (await db.collection('taskRequests').get()).docs
          .map(TaskRequest.fromDoc)
          .toList();
  Future<List<Grant>> grants() async =>
      (await db.collection('grants').get()).docs.map(Grant.fromDoc).toList();

  setUp(() async {
    db = FakeFirebaseFirestore();
    repo = Repository(db);
    await repo.seedTasksIfEmpty();
    tasks = {
      for (final d in (await db.collection('tasks').get()).docs)
        d.id: TaskItem.fromDoc(d),
    };
  });

  group('Retrait d\'une tâche', () {
    test('dans une réservation : les autres tâches restent', () async {
      final day = DateTime(2027, 1, 4);
      await repo.createBooking(Period(Slot(day, Half.am), Slot(day, Half.pm)), [
        tasks['courses']!,
        tasks['linge']!,
      ]);
      var b = (await bookings()).single;
      await repo.setBookingTaskDone(b, 'courses', true);
      b = (await bookings()).single;

      await repo.removeBookingTask(b, 'courses');
      b = (await bookings()).single;
      expect(b.tasks.map((t) => t.id), ['linge']);
      expect(b.doneTaskIds, isEmpty);
      expect(b.status, EntryStatus.active);
      expect(b.cost, 2);
    });

    test('dernière tâche d\'une demande : la demande est annulée', () async {
      await repo.createTaskRequest(DateTime(2027, 1, 5), [tasks['repas']!]);
      final r = (await requests()).single;
      await repo.removeRequestTask(r, 'repas');
      expect((await requests()).single.status, EntryStatus.cancelled);
    });

    test('demande avec plusieurs tâches : elle reste active', () async {
      await repo.createTaskRequest(DateTime(2027, 1, 5), [
        tasks['repas']!,
        tasks['jardin']!,
      ]);
      final r = (await requests()).single;
      await repo.removeRequestTask(r, 'repas');
      final after = (await requests()).single;
      expect(after.status, EntryStatus.active);
      expect(after.tasks.map((t) => t.id), ['jardin']);
    });
  });

  test('effacer les historiques ne change pas le solde', () async {
    await repo.addGrant(6);
    final day = DateTime(2026, 12, 14);
    await repo.createBooking(
      Period(Slot(day, Half.am), Slot(day, Half.pm)),
      const [],
    );
    int currentBalance(List<Grant> g, List<Booking> b) => balance(
      grantedHalfDays: g.where((x) => !x.revoked).map((x) => x.halfDays),
      bookingCosts: b.map((x) => x.cost),
    );
    final before = currentBalance(await grants(), await bookings());

    await repo.archiveEntries(bookings: await bookings(), requests: const []);
    await repo.archiveGrants(await grants());

    expect((await bookings()).single.archived, isTrue);
    expect((await grants()).single.archived, isTrue);
    expect(currentBalance(await grants(), await bookings()), before);
    expect(before, 4);
  });
}
