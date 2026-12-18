import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../data/data_hub.dart';
import '../data/models.dart';
import '../data/notifications.dart';
import '../data/repository.dart';
import 'aria/aria_home.dart';
import 'giver/giver_home.dart';
import 'login_screen.dart';
import 'shared/sign_out_button.dart';
import 'theme.dart';

/// Aiguillage : connexion, puis l'accueil qui correspond au rôle du compte.
class HomeGate extends StatelessWidget {
  const HomeGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const _Loading();
        }
        final user = snap.data;
        if (user == null) return const LoginScreen();
        return _RoleGate(key: ValueKey(user.uid), uid: user.uid);
      },
    );
  }
}

class _RoleGate extends StatefulWidget {
  const _RoleGate({super.key, required this.uid});

  final String uid;

  @override
  State<_RoleGate> createState() => _RoleGateState();
}

class _RoleGateState extends State<_RoleGate> {
  final _repo = Repository(FirebaseFirestore.instance);
  DataHub? _hub;

  @override
  void dispose() {
    _hub?.dispose();
    // Déconnexion : retour à l'univers par défaut.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => currentRole.value = null,
    );
    super.dispose();
  }

  void _start(AppUser me) {
    if (_hub != null) return;
    // Après l'affichage : changer de thème pendant une construction est interdit.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => currentRole.value = me.role,
    );
    _hub = DataHub(_repo, me);
    // Sans attendre : le catalogue par défaut et l'abonnement aux notifications.
    _repo.seedTasksIfEmpty().catchError((Object e) => debugPrint('seed: $e'));
    registerForNotifications(
      _repo,
      me.uid,
    ).catchError((Object e) => debugPrint('notifications: $e'));
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AppUser?>(
      stream: _repo.watchUser(widget.uid),
      builder: (context, snap) {
        if (snap.hasError) {
          return _Problem(
            'Impossible de lire ton profil.\n\n${snap.error}',
            uid: widget.uid,
          );
        }
        if (!snap.hasData && snap.connectionState == ConnectionState.waiting) {
          return const _Loading();
        }
        final me = snap.data;
        if (me == null) {
          return _Problem(
            'Ce compte n\'est pas encore configuré.\n'
            'Crée le document users/<uid> dans Firestore (voir docs/SETUP.md).',
            uid: widget.uid,
          );
        }
        _start(me);
        final hub = _hub!;
        return DataScope(
          hub: hub,
          child: ListenableBuilder(
            listenable: hub,
            builder: (context, _) {
              if (hub.error != null) {
                return _Problem(hub.error!, uid: widget.uid);
              }
              if (!hub.ready) return const _Loading();
              return me.role == Role.aria
                  ? const AriaHome()
                  : const GiverHome();
            },
          ),
        );
      },
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: CircularProgressIndicator()));
}

/// Écran d'erreur qui affiche l'identifiant du compte, utile pendant l'installation.
class _Problem extends StatelessWidget {
  const _Problem(this.message, {required this.uid});

  final String message;
  final String uid;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(actions: const [SignOutButton()]),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(message),
            const SizedBox(height: 24),
            const Text('Identifiant du compte (uid) :'),
            SelectableText(
              uid,
              style: const TextStyle(fontFamily: 'monospace'),
            ),
          ],
        ),
      ),
    );
  }
}
