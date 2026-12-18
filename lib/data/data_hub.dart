/// Point d'accès unique aux données en temps réel, partagé par tous les écrans.
library;

import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../domain/booking_rules.dart' as rules;
import 'models.dart';
import 'repository.dart';

/// Écoute Firestore et expose des listes à jour ainsi que les valeurs calculées (solde, créneaux occupés).
class DataHub extends ChangeNotifier {
  DataHub(this.repo, this.me) {
    _subs = [
      _listen(repo.watchGrants(), (v) => grants = v),
      _listen(repo.watchBookings(), (v) => bookings = v),
      _listen(repo.watchTaskRequests(), (v) => requests = v),
      _listen(repo.watchTasks(), (v) => tasks = v),
      _listen(repo.watchUsers(), (v) => users = v),
    ];
  }

  final Repository repo;
  final AppUser me;

  List<Grant> grants = const [];
  List<Booking> bookings = const [];
  List<TaskRequest> requests = const [];
  List<TaskItem> tasks = const [];
  List<AppUser> users = const [];

  /// Prénom de l'autre personne (« Thomas » vu par Aria, « Aria » vu par Thomas).
  String get partnerName =>
      users
          .where((u) => u.uid != me.uid)
          .map((u) => u.name)
          .where((n) => n.isNotEmpty)
          .firstOrNull ??
      (me.role == Role.aria ? 'Ton binôme' : 'Aria');

  /// Dernière erreur de lecture, par exemple une règle de sécurité mal configurée.
  String? error;

  late final List<StreamSubscription<void>> _subs;
  int _loaded = 0;

  bool get ready => _loaded >= 5;

  StreamSubscription<void> _listen<T>(Stream<T> s, void Function(T) assign) {
    var first = true;
    return s.listen(
      (v) {
        assign(v);
        if (first) {
          first = false;
          _loaded++;
        }
        notifyListeners();
      },
      onError: (Object e) {
        error = e.toString();
        notifyListeners();
      },
    );
  }

  int get granted =>
      grants.where((g) => !g.revoked).fold(0, (a, g) => a + g.halfDays);

  int get consumed => bookings.fold(0, (a, b) => a + b.cost);

  int get balance => rules.balance(
    grantedHalfDays: grants.where((g) => !g.revoked).map((g) => g.halfDays),
    bookingCosts: bookings.map((b) => b.cost),
  );

  /// Créneaux qui bloquent une nouvelle réservation ou une demande.
  List<rules.Period> get occupied =>
      bookings.where((b) => b.occupies).map((b) => b.period).toList();

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    super.dispose();
  }
}

/// Rend le [DataHub] accessible aux écrans : `DataScope.of(context)`.
class DataScope extends InheritedNotifier<DataHub> {
  const DataScope({super.key, required DataHub hub, required super.child})
    : super(notifier: hub);

  /// Dans `build` : le widget se reconstruit à chaque changement de données.
  static DataHub of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<DataScope>()!.notifier!;

  /// Hors de `build` (dans un `onPressed` par exemple) : lecture ponctuelle.
  static DataHub read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<DataScope>()!.notifier!;
}

/// Ouvre un écran en lui transmettant le [DataHub]. Les nouvelles routes sont créées
/// au-dessus de l'arbre courant : sans ça, elles ne verraient pas le [DataScope].
Future<T?> pushWithHub<T>(BuildContext context, Widget screen) {
  final hub = DataScope.read(context);
  return Navigator.of(context).push<T>(
    MaterialPageRoute(
      builder: (_) => DataScope(hub: hub, child: screen),
    ),
  );
}
