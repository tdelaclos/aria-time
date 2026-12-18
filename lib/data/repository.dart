/// Lecture et écriture dans Firestore.
library;

import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/booking_rules.dart';
import '../domain/half_day.dart';
import 'models.dart';

/// Tâches proposées au premier lancement. Aria pourra en ajouter d'autres.
const _defaultTasks = <(String id, String emoji, String label)>[
  ('courses', '🛒', 'Courses'),
  ('menage', '🧹', 'Ménage'),
  ('linge', '👕', 'Linge'),
  ('repas', '🍲', 'Repas'),
  ('vaisselle', '🍽️', 'Vaisselle'),
  ('enfants', '🧒', 'Enfants'),
  ('rendez-vous', '📅', 'Rendez-vous'),
  ('administratif', '📄', 'Démarches administratives'),
  ('jardin', '🌿', 'Jardin'),
  ('bricolage', '🔧', 'Bricolage'),
];

class Repository {
  Repository(this.db);

  final FirebaseFirestore db;

  CollectionReference<Map<String, dynamic>> get _users =>
      db.collection('users');
  CollectionReference<Map<String, dynamic>> get _grants =>
      db.collection('grants');
  CollectionReference<Map<String, dynamic>> get _bookings =>
      db.collection('bookings');
  CollectionReference<Map<String, dynamic>> get _requests =>
      db.collection('taskRequests');
  CollectionReference<Map<String, dynamic>> get _tasks =>
      db.collection('tasks');

  // ---------- Lecture ----------

  /// `null` si le document `users/{uid}` n'existe pas encore.
  Stream<AppUser?> watchUser(String uid) => _users
      .doc(uid)
      .snapshots()
      .map((d) => d.exists ? AppUser.fromDoc(d) : null);

  /// Les deux comptes (pour afficher le prénom de l'autre personne).
  Stream<List<AppUser>> watchUsers() => _users.snapshots().map(
    (s) => s.docs
        .where((d) => d.data()['role'] != null)
        .map(AppUser.fromDoc)
        .toList(),
  );

  Stream<List<Grant>> watchGrants() => _grants
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((s) => s.docs.map(Grant.fromDoc).toList());

  Stream<List<Booking>> watchBookings() => _bookings
      .orderBy('start')
      .snapshots()
      .map((s) => s.docs.map(Booking.fromDoc).toList());

  Stream<List<TaskRequest>> watchTaskRequests() => _requests
      .orderBy('day')
      .snapshots()
      .map((s) => s.docs.map(TaskRequest.fromDoc).toList());

  Stream<List<TaskItem>> watchTasks() => _tasks
      .orderBy('usageCount', descending: true)
      .snapshots()
      .map((s) => s.docs.map(TaskItem.fromDoc).toList());

  // ---------- Crédits (donneur) ----------

  Future<void> addGrant(int halfDays, {String? note}) => _grants.add({
    'halfDays': halfDays,
    'note': _clean(note),
    'revoked': false,
    'createdAt': FieldValue.serverTimestamp(),
  });

  Future<void> revokeGrant(Grant grant) =>
      _grants.doc(grant.id).update({'revoked': true});

  // ---------- Réservations (Aria) ----------

  Future<void> createBooking(
    Period period,
    List<TaskItem> tasks, {
    String? note,
  }) async {
    final batch = db.batch();
    batch.set(_bookings.doc(), {
      'start': period.start.key,
      'end': period.end.key,
      'originalEnd': period.end.key,
      'cost': period.cost,
      'status': EntryStatus.active.name,
      'tasks': tasks.map((t) => t.toRef()).toList(),
      'doneTaskIds': <String>[],
      'note': _clean(note),
      'createdAt': FieldValue.serverTimestamp(),
    });
    _countUsage(batch, tasks);
    await batch.commit();
  }

  Future<void> cancelBooking(Booking booking, CancelOutcome outcome) =>
      _bookings.doc(booking.id).update({
        'status': EntryStatus.cancelled.name,
        'end': (outcome.newEnd ?? booking.end).key,
        'cost': outcome.newCost,
        'refund': outcome.refund,
        'cancelledAt': FieldValue.serverTimestamp(),
      });

  // ---------- Demandes hors réservation (Aria) ----------

  Future<void> createTaskRequest(
    DateTime day,
    List<TaskItem> tasks, {
    String? note,
  }) async {
    final batch = db.batch();
    batch.set(_requests.doc(), {
      'day': dateKey(day),
      'status': EntryStatus.active.name,
      'tasks': tasks.map((t) => t.toRef()).toList(),
      'doneTaskIds': <String>[],
      'note': _clean(note),
      'createdAt': FieldValue.serverTimestamp(),
    });
    _countUsage(batch, tasks);
    await batch.commit();
  }

  Future<void> cancelTaskRequest(TaskRequest request) =>
      _requests.doc(request.id).update({
        'status': EntryStatus.cancelled.name,
        'cancelledAt': FieldValue.serverTimestamp(),
      });

  // ---------- Retrait d'une tâche (Aria) ----------

  /// Retire une tâche d'une réservation. Les autres tâches et la réservation sont conservées.
  Future<void> removeBookingTask(Booking b, String taskId) =>
      _bookings.doc(b.id).update({
        'tasks': [
          for (final t in b.tasks)
            if (t.id != taskId) t.toMap(),
        ],
        'doneTaskIds': FieldValue.arrayRemove([taskId]),
      });

  /// Retire une tâche d'une demande. S'il n'en reste aucune, la demande est annulée.
  Future<void> removeRequestTask(TaskRequest r, String taskId) {
    final remaining = [
      for (final t in r.tasks)
        if (t.id != taskId) t.toMap(),
    ];
    if (remaining.isEmpty) return cancelTaskRequest(r);
    return _requests.doc(r.id).update({
      'tasks': remaining,
      'doneTaskIds': FieldValue.arrayRemove([taskId]),
    });
  }

  // ---------- Effacer les historiques (archivage) ----------

  /// Masque des réservations et des demandes passées, sur les deux téléphones.
  /// Rien n'est supprimé, et le solde ne change pas.
  Future<void> archiveEntries({
    required Iterable<Booking> bookings,
    required Iterable<TaskRequest> requests,
  }) async {
    final batch = db.batch();
    for (final b in bookings) {
      batch.update(_bookings.doc(b.id), {'archived': true});
    }
    for (final r in requests) {
      batch.update(_requests.doc(r.id), {'archived': true});
    }
    await batch.commit();
  }

  /// Masque des lignes de la liste des crédits accordés. Le solde ne change pas.
  Future<void> archiveGrants(Iterable<Grant> grants) async {
    final batch = db.batch();
    for (final g in grants) {
      batch.update(_grants.doc(g.id), {'archived': true});
    }
    await batch.commit();
  }

  // ---------- Tâches faites (bonus) ----------

  Future<void> setBookingTaskDone(Booking b, String taskId, bool done) =>
      _bookings.doc(b.id).update({
        'doneTaskIds': done
            ? FieldValue.arrayUnion([taskId])
            : FieldValue.arrayRemove([taskId]),
      });

  Future<void> setRequestTaskDone(TaskRequest r, String taskId, bool done) =>
      _requests.doc(r.id).update({
        'doneTaskIds': done
            ? FieldValue.arrayUnion([taskId])
            : FieldValue.arrayRemove([taskId]),
      });

  // ---------- Catalogue de tâches ----------

  Future<TaskItem> createTask(String label) async {
    final clean = label.trim();
    final ref = _tasks.doc();
    await ref.set({
      'label': clean,
      'usageCount': 0,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return TaskItem(id: ref.id, label: clean);
  }

  /// Ajoute les tâches par défaut si le catalogue est vide. Sans effet sinon.
  Future<void> seedTasksIfEmpty() async {
    final existing = await _tasks.limit(1).get();
    if (existing.docs.isNotEmpty) return;
    final batch = db.batch();
    for (final (id, emoji, label) in _defaultTasks) {
      batch.set(_tasks.doc(id), {
        'label': label,
        'emoji': emoji,
        'usageCount': 0,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
    await batch.commit();
  }

  // ---------- Notifications ----------

  /// Enregistre l'identifiant d'installation FCM (FID) de ce téléphone.
  Future<void> saveFid(String uid, String fid) => _users.doc(uid).update({
    'fids': FieldValue.arrayUnion([fid]),
  });

  Future<void> removeFid(String uid, String fid) => _users.doc(uid).update({
    'fids': FieldValue.arrayRemove([fid]),
  });

  // ---------- Utilitaires ----------

  /// Fait remonter les tâches les plus utilisées en tête de liste.
  void _countUsage(WriteBatch batch, List<TaskItem> tasks) {
    for (final t in tasks) {
      batch.update(_tasks.doc(t.id), {'usageCount': FieldValue.increment(1)});
    }
  }

  static String? _clean(String? s) {
    final t = s?.trim();
    return (t == null || t.isEmpty) ? null : t;
  }
}
