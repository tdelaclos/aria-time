import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'data/models.dart';
import 'data/notifications.dart';
import 'firebase_options.dart';
import 'ui/home_gate.dart';
import 'ui/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('fr_FR');
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const AriaTimeApp());
}

class AriaTimeApp extends StatelessWidget {
  const AriaTimeApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Le thème suit le réglage clair/sombre du téléphone, et passe dans l'univers
    // chaud d'Aria quand c'est elle qui est connectée.
    return ValueListenableBuilder<Role?>(
      valueListenable: currentRole,
      builder: (context, role, _) => MaterialApp(
        title: 'Pour toi',
        debugShowCheckedModeBanner: false,
        scaffoldMessengerKey: messengerKey,
        themeMode: ThemeMode.system,
        theme: appTheme(warmHero: role == Role.aria),
        darkTheme: appTheme(
          brightness: Brightness.dark,
          warmHero: role == Role.aria,
        ),
        locale: const Locale('fr', 'FR'),
        supportedLocales: const [Locale('fr', 'FR')],
        // « delegates » (au pluriel) inclut Material, Widgets et Cupertino.
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: const HomeGate(),
      ),
    );
  }
}
