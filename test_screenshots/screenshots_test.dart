// Captures d'écran de l'application avec des données d'exemple.
//
// Ce n'est pas un test de non-régression : il sert à produire des visuels.
//   flutter test test_screenshots --update-goldens
// Les images sont écrites dans test_screenshots/captures/.

import 'dart:io';

import 'package:aria_time/data/data_hub.dart';
import 'package:aria_time/data/models.dart';
import 'package:aria_time/data/repository.dart';
import 'package:aria_time/domain/booking_rules.dart';
import 'package:aria_time/domain/french_calendar.dart';
import 'package:aria_time/domain/half_day.dart';
import 'package:aria_time/ui/aria/aria_home.dart';
import 'package:aria_time/ui/aria/booking_form.dart';
import 'package:aria_time/ui/giver/giver_home.dart';
import 'package:aria_time/ui/login_screen.dart';
import 'package:aria_time/ui/shared/confirmation_screen.dart';
import 'package:aria_time/ui/theme.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

/// Taille d'un téléphone Android courant (en points), et densité d'écran.
const _phone = Size(412, 915);
const _ratio = 2.625;

Future<void> _loadFont(String family, List<String> files) async {
  final root = Platform.environment['FLUTTER_ROOT'] ?? '/opt/flutter';
  final dir = '$root/bin/cache/artifacts/material_fonts';
  final loader = FontLoader(family);
  for (final f in files) {
    final bytes = File('$dir/$f').readAsBytesSync();
    loader.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await loader.load();
}

/// Polices de l'application (assets/fonts), que `flutter test` ne charge pas tout seul.
Future<void> _loadAssetFont(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final f in files) {
    final bytes = File('assets/fonts/$f').readAsBytesSync();
    loader.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await loader.load();
}

DateTime _nextWorkingDay(DateTime from, {int skip = 0}) {
  var d = from;
  var found = -1;
  while (true) {
    d = DateTime(d.year, d.month, d.day + 1);
    if (isWorkingDay(d) && ++found == skip) return d;
  }
}

DateTime _previousWorkingDay(DateTime from) {
  var d = from;
  do {
    d = DateTime(d.year, d.month, d.day - 1);
  } while (!isWorkingDay(d));
  return d;
}

/// Remplit une base Firestore simulée avec un scénario réaliste.
Future<Repository> _seed({bool pauseToday = false}) async {
  final db = FakeFirebaseFirestore();
  final repo = Repository(db);
  await db.collection('users').doc('giver').set({
    'role': 'giver',
    'name': 'Thomas',
  });
  await db.collection('users').doc('aria').set({
    'role': 'aria',
    'name': 'Aria',
  });
  await repo.seedTasksIfEmpty();
  final tasks = {
    for (final d in (await db.collection('tasks').get()).docs)
      d.id: TaskItem.fromDoc(d),
  };

  await repo.addGrant(6, note: 'Congés de Noël');
  await repo.addGrant(4, note: 'RTT de janvier');

  final now = DateTime.now();
  // Réservation passée, tâches faites.
  final past = _previousWorkingDay(_previousWorkingDay(now));
  await repo.createBooking(Period(Slot(past, Half.am), Slot(past, Half.pm)), [
    tasks['courses']!,
    tasks['linge']!,
  ]);
  final pastDoc = (await db.collection('bookings').get()).docs.first;
  await pastDoc.reference.update({
    'doneTaskIds': ['courses', 'linge'],
  });

  // Réservation à venir : deux jours.
  final start = _nextWorkingDay(now, skip: 2);
  final end = _nextWorkingDay(start);
  await repo.createBooking(Period(Slot(start, Half.am), Slot(end, Half.pm)), [
    tasks['menage']!,
    tasks['enfants']!,
    tasks['repas']!,
  ], note: 'Une vraie pause, enfin !');

  // Jour de pause : une réservation qui couvre aujourd'hui.
  if (pauseToday) {
    await repo.createBooking(Period(Slot(now, Half.am), Slot(now, Half.pm)), [
      tasks['courses']!,
    ]);
  }

  // Demande de tâches hors réservation.
  final requestDay = _nextWorkingDay(end, skip: 1);
  await repo.createTaskRequest(requestDay, [
    tasks['rendez-vous']!,
    tasks['administratif']!,
  ], note: 'Le dossier de la mutuelle');
  return repo;
}

/// Thème de l'application, avec la police d'émojis en secours (un téléphone Android a la sienne).
ThemeData _theme(Role role, Brightness brightness) {
  final t = appTheme(brightness: brightness);
  const fallback = ['NotoColorEmoji'];
  return t.copyWith(
    textTheme: t.textTheme.apply(fontFamilyFallback: fallback),
    primaryTextTheme: t.primaryTextTheme.apply(fontFamilyFallback: fallback),
    chipTheme: t.chipTheme.copyWith(
      labelStyle: t.chipTheme.labelStyle?.copyWith(
        fontFamilyFallback: fallback,
      ),
    ),
  );
}

Widget _app(Widget home, {Role role = Role.aria, bool dark = false}) =>
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: _theme(role, dark ? Brightness.dark : Brightness.light),
      locale: const Locale('fr', 'FR'),
      supportedLocales: const [Locale('fr', 'FR')],
      // « delegates » (au pluriel) inclut Material, Widgets et Cupertino.
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: home,
    );

void main() {
  setUpAll(() async {
    await initializeDateFormatting('fr_FR');
    await _loadFont('Roboto', [
      'Roboto-Regular.ttf',
      'Roboto-Medium.ttf',
      'Roboto-Bold.ttf',
    ]);
    await _loadFont('MaterialIcons', ['MaterialIcons-Regular.otf']);
    await _loadAssetFont('Nunito', [
      'Nunito_400Regular.ttf',
      'Nunito_600SemiBold.ttf',
      'Nunito_700Bold.ttf',
      'Nunito_800ExtraBold.ttf',
    ]);
    await _loadAssetFont('Fredoka', [
      'Fredoka_500Medium.ttf',
      'Fredoka_600SemiBold.ttf',
      'Fredoka_700Bold.ttf',
    ]);
    // Police d'émojis facultative (https://github.com/googlefonts/noto-emoji, 2D/fonts).
    final emoji = File(
      Platform.environment['EMOJI_FONT'] ?? '/opt/fonts/NotoColorEmoji.ttf',
    );
    if (emoji.existsSync()) {
      final loader = FontLoader('NotoColorEmoji')
        ..addFont(Future.value(ByteData.view(emoji.readAsBytesSync().buffer)));
      await loader.load();
    }
  });

  Future<DataHub> prepare(
    WidgetTester tester,
    Role role, {
    bool pauseToday = false,
  }) async {
    debugDisableShadows = false;
    tester.view.physicalSize = _phone * _ratio;
    tester.view.devicePixelRatio = _ratio;
    addTearDown(tester.view.reset);
    addTearDown(() => debugDisableShadows = true);

    late DataHub hub;
    await tester.runAsync(() async {
      final repo = await _seed(pauseToday: pauseToday);
      final me = AppUser(
        uid: role.name,
        role: role,
        name: role == Role.aria ? 'Aria' : 'Thomas',
      );
      hub = DataHub(repo, me);
      while (!hub.ready) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
    });
    addTearDown(hub.dispose);
    return hub;
  }

  Future<void> shoot(String name) => expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('captures/$name.png'),
  );

  Future<void> home(
    WidgetTester tester,
    Role role, {
    bool dark = false,
    bool pauseToday = false,
  }) async {
    final hub = await prepare(tester, role, pauseToday: pauseToday);
    final screen = role == Role.aria ? const AriaHome() : const GiverHome();
    await tester.pumpWidget(
      _app(
        DataScope(hub: hub, child: screen),
        role: role,
        dark: dark,
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final dark in [false, true]) {
    final mode = dark ? 'sombre' : 'clair';

    testWidgets('accueil d\'Aria ($mode)', (tester) async {
      await home(tester, Role.aria, dark: dark);
      await shoot('1-aria-accueil-$mode');
    });

    testWidgets('tableau de bord du donneur ($mode)', (tester) async {
      await home(tester, Role.giver, dark: dark);
      await shoot('5-donneur-$mode');
    });

    testWidgets('calendrier d\'Aria ($mode)', (tester) async {
      await home(tester, Role.aria, dark: dark);
      await tester.tap(find.text('Calendrier'));
      await tester.pumpAndSettle();
      await shoot('4-aria-calendrier-$mode');
    });

    testWidgets('réservation ($mode)', (tester) async {
      final hub = await prepare(tester, Role.aria);
      await tester.pumpWidget(
        _app(
          DataScope(hub: hub, child: const BookingForm()),
          dark: dark,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('Courses'));
      await tester.pump();
      await tester.tap(find.textContaining('Repas'));
      await tester.pumpAndSettle();
      await shoot('3-aria-reserver-$mode');
    });
  }

  testWidgets('jour de pause', (tester) async {
    await home(tester, Role.aria, pauseToday: true);
    await shoot('2-aria-jour-de-pause');
  });

  testWidgets('confirmation', (tester) async {
    await prepare(tester, Role.aria);
    await tester.pumpWidget(
      _app(
        const ConfirmationScreen(
          title: 'C\'est réservé !',
          subtitle: 'du lun. 21 déc. au mar. 22 déc.',
          lines: [
            ConfirmationLine(
              Icons.hourglass_bottom_rounded,
              '4 demi-journées (2 j) utilisée(s)',
            ),
            ConfirmationLine(
              Icons.savings_rounded,
              'Il te reste 2 demi-journées (1 j)',
            ),
            ConfirmationLine(
              Icons.notifications_active_rounded,
              'Notification envoyée à Thomas',
            ),
          ],
          tasks: ['🛒 Courses', '🍲 Repas'],
        ),
      ),
    );
    // Au milieu de la gerbe de confettis.
    await tester.pump(const Duration(milliseconds: 800));
    await shoot('3b-aria-confirmation');
  });

  testWidgets('connexion', (tester) async {
    await prepare(tester, Role.aria);
    await tester.pumpWidget(_app(const LoginScreen(), role: Role.giver));
    // Les images se décodent hors du temps simulé des tests.
    await tester.runAsync(() async {
      await precacheImage(
        const AssetImage('assets/icon/logo.png'),
        tester.element(find.byType(LoginScreen)),
      );
    });
    await tester.pumpAndSettle();
    await shoot('0-connexion');
  });
}
