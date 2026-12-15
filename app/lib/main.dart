import 'package:material_ui/material_ui.dart';

import 'home.dart';
import 'onboarding.dart';
import 'palette.dart';
import 'sounds.dart';
import 'store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  store = await Store.load();
  runApp(const OdakOkurApp());
  await loadSounds();
}

ThemeData appTheme(Brightness b) {
  final light = b == Brightness.light;
  final scheme = ColorScheme.fromSeed(seedColor: petrol, brightness: b).copyWith(
    primary: light ? petrol : turquoise,
    onPrimary: light ? Colors.white : night,
    primaryContainer: light ? const Color(0xFFD3EFEA) : const Color(0xFF1E4E60),
    onPrimaryContainer: light ? petrol : mist,
    secondary: turquoise,
    onSecondary: light ? petrol : night,
    secondaryContainer: light ? const Color(0xFFB9E6DE) : const Color(0xFF1F5F5C),
    onSecondaryContainer: light ? petrol : mist,
    tertiary: sun,
    onTertiary: petrol,
    surface: light ? paper : night,
    onSurface: light ? ink : mist,
    surfaceContainerLow: light ? Colors.white : const Color(0xFF17313C),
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
      theme: appTheme(Brightness.light),
      darkTheme: appTheme(Brightness.dark),
      themeMode: store.themeMode,
      home: store.ageBand == null ? const OnboardingScreen() : const HomeShell(),
    ),
  );
}
