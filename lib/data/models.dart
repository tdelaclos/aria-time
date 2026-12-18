/// Modèles stockés dans Firestore. Le schéma est décrit dans docs/DATA_MODEL.md.
library;

import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/booking_rules.dart';
import '../domain/half_day.dart';

enum Role { giver, aria }

/// Un des deux utilisateurs : `users/{uid}`.
class AppUser {
  const AppUser({required this.uid, required this.role, required this.name});

  final String uid;
  final Role role;
  final String name;

  static AppUser fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data()!;
    return AppUser(
      uid: doc.id,
      role: Role.values.byName(d['role'] as String),
      name: (d['name'] as String?) ?? '',
    );
  }
}

/// Une tâche du catalogue : `tasks/{id}`.
class TaskItem {
  const TaskItem({
    required this.id,
    required this.label,
    this.emoji,
    this.usageCount = 0,
  });

  final String id;
  final String label;
  final String? emoji;
  final int usageCount;

  String get display => emoji == null ? label : '$emoji $label';

  static TaskItem fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data()!;
    return TaskItem(
      id: doc.id,
      label: d['label'] as String,
      emoji: d['emoji'] as String?,
      usageCount: (d['usageCount'] as num?)?.toInt() ?? 0,
    );
  }

  /// Copie figée dans une réservation ou une demande, pour garder l'historique lisible.
  Map<String, dynamic> toRef() => {'id': id, 'label': display};
}

/// Tâche telle qu'enregistrée dans une réservation ou une demande.
class TaskRef {
  const TaskRef(this.id, this.label);

  final String id;
  final String label;

  Map<String, dynamic> toMap() => {'id': id, 'label': label};

  static List<TaskRef> listFrom(Object? raw) => ((raw as List?) ?? const [])
      .map((e) => TaskRef(e['id'] as String, e['label'] as String))
      .toList();
}

DateTime? _date(Object? ts) => ts is Timestamp ? ts.toDate() : null;

/// Crédits ajoutés par le donneur : `grants/{id}`.
class Grant {
  const Grant({
    required this.id,
    required this.halfDays,
    required this.revoked,
    this.archived = false,
    this.note,
    this.createdAt,
  });

  final String id;
  final int halfDays;
  final bool revoked;

  /// Masqué de la liste après « Effacer » ; reste compté dans le solde.
  final bool archived;
  final String? note;
  final DateTime? createdAt;

  static Grant fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data()!;
    return Grant(
      id: doc.id,
      halfDays: (d['halfDays'] as num).toInt(),
      revoked: (d['revoked'] as bool?) ?? false,
      archived: (d['archived'] as bool?) ?? false,
      note: d['note'] as String?,
      createdAt: _date(d['createdAt']),
    );
  }
}

enum EntryStatus { active, cancelled }

/// Réservation de temps par Aria : `bookings/{id}`.
class Booking {
  const Booking({
    required this.id,
    required this.start,
    required this.end,
    required this.originalEnd,
    required this.cost,
    required this.status,
    required this.tasks,
    required this.doneTaskIds,
    this.note,
    this.refund,
    this.archived = false,
    this.createdAt,
  });

  final String id;
  final Slot start;

  /// Masquée de l'historique après « Effacer » ; reste comptée dans le solde.
  final bool archived;

  /// Fin actuelle (avancée en cas d'annulation en cours de période).
  final Slot end;

  /// Fin choisie à la réservation.
  final Slot originalEnd;

  /// Demi-journées réellement consommées : 0 si annulée avant le début.
  final int cost;
  final EntryStatus status;
  final List<TaskRef> tasks;
  final Set<String> doneTaskIds;
  final String? note;
  final int? refund;
  final DateTime? createdAt;

  Period get period => Period(start, end);

  /// Vrai si la réservation consomme encore des crédits et bloque son créneau.
  bool get occupies => cost > 0;

  /// Annulée en cours de période : une partie a été consommée.
  bool get isShortened => status == EntryStatus.cancelled && cost > 0;

  static Booking fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data()!;
    final end = Slot.fromKey(d['end'] as String);
    return Booking(
      id: doc.id,
      start: Slot.fromKey(d['start'] as String),
      end: end,
      originalEnd: d['originalEnd'] == null
          ? end
          : Slot.fromKey(d['originalEnd'] as String),
      cost: (d['cost'] as num).toInt(),
      status: EntryStatus.values.byName((d['status'] as String?) ?? 'active'),
      tasks: TaskRef.listFrom(d['tasks']),
      doneTaskIds: Set<String>.from((d['doneTaskIds'] as List?) ?? const []),
      note: d['note'] as String?,
      refund: (d['refund'] as num?)?.toInt(),
      archived: (d['archived'] as bool?) ?? false,
      createdAt: _date(d['createdAt']),
    );
  }
}

/// Demande de tâches un jour non réservé, sans crédit : `taskRequests/{id}`.
class TaskRequest {
  const TaskRequest({
    required this.id,
    required this.day,
    required this.status,
    required this.tasks,
    required this.doneTaskIds,
    this.note,
    this.archived = false,
    this.createdAt,
  });

  final String id;
  final DateTime day;

  /// Masquée de l'historique après « Effacer ».
  final bool archived;
  final EntryStatus status;
  final List<TaskRef> tasks;
  final Set<String> doneTaskIds;
  final String? note;
  final DateTime? createdAt;

  static TaskRequest fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data()!;
    return TaskRequest(
      id: doc.id,
      day: parseDateKey(d['day'] as String),
      status: EntryStatus.values.byName((d['status'] as String?) ?? 'active'),
      tasks: TaskRef.listFrom(d['tasks']),
      doneTaskIds: Set<String>.from((d['doneTaskIds'] as List?) ?? const []),
      note: d['note'] as String?,
      archived: (d['archived'] as bool?) ?? false,
      createdAt: _date(d['createdAt']),
    );
  }
}
