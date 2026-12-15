import 'package:material_ui/material_ui.dart';

import 'home.dart';
import 'onboarding.dart';
import 'sounds.dart';
import 'store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  store = await Store.load();
  runApp(const OdakOkurApp());
  await loadSounds();
}

ThemeData _theme(Brightness b) {
  final scheme = ColorScheme.fromSeed(
    seedColor: const Color(0xFF4F46E5),
    primary: b == Brightness.light ? const Color(0xFF4F46E5) : null,
    secondary: b == Brightness.light ? const Color(0xFF0F766E) : const Color(0xFF5EEAD4),
    surface: b == Brightness.light ? const Color(0xFFF8FAFC) : const Color(0xFF0F172A),
    brightness: b,
  );
  return ThemeData(
    colorScheme: scheme,
    cardTheme: CardThemeData(
      margin: const EdgeInsets.only(bottom: 16),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: const Size(64, 52)),
    ),
  );
}

class OdakOkurApp extends StatelessWidget {
  const OdakOkurApp({super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (context, _) => MaterialApp(
      title: 'OdakOkur',
      debugShowCheckedModeBanner: false,
      locale: const Locale('tr'),
      supportedLocales: const [Locale('tr')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      themeMode: store.themeMode,
      home: store.ageBand == null ? const OnboardingScreen() : const HomeShell(),
    ),
  );
}
