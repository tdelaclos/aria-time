import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

class SignOutButton extends StatelessWidget {
  const SignOutButton({super.key, this.color});

  final Color? color;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<void>(
      iconColor: color,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      itemBuilder: (_) => [
        PopupMenuItem<void>(
          onTap: () => FirebaseAuth.instance.signOut(),
          child: const Text('Se déconnecter'),
        ),
      ],
    );
  }
}
