import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/date_symbol_data_local.dart';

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
    // Le thème suit le réglage clair/sombre du téléphone.
    return MaterialApp(
      title: 'Pour toi',
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: messengerKey,
      themeMode: ThemeMode.system,
      theme: appTheme(),
      darkTheme: appTheme(brightness: Brightness.dark),
      locale: const Locale('fr', 'FR'),
      supportedLocales: const [Locale('fr', 'FR')],
      // « delegates » (au pluriel) inclut Material, Widgets et Cupertino.
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: const HomeGate(),
    );
  }
}
