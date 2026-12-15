import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

class SignOutButton extends StatelessWidget {
  const SignOutButton({super.key});

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<void>(
      itemBuilder: (_) => [
        PopupMenuItem<void>(
          onTap: () => FirebaseAuth.instance.signOut(),
          child: const Text('Se déconnecter'),
        ),
      ],
    );
  }
}
