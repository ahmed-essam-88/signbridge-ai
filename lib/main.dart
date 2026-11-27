import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'l10n.dart';
import 'services/settings.dart';
import 'screens/splash.dart';
import 'screens/onboarding.dart';
import 'screens/home.dart';
import 'screens/settings_screen.dart';

final settings = Settings();

const kNavy = Color(0xFF0A1A3C);
const kBlue = Color(0xFF1E6FE8);
const kCyan = Color(0xFF39D0E8);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await settings.load();
  runApp(const SignBridgeApp());
}

class SignBridgeApp extends StatefulWidget {
  const SignBridgeApp({super.key});
  @override
  State<SignBridgeApp> createState() => _SignBridgeAppState();
}

class _SignBridgeAppState extends State<SignBridgeApp> {
  @override
  void initState() {
    super.initState();
    settings.addListener(() => setState(() {}));
  }

  @override
  Widget build(BuildContext context) {
    final locale = Locale(settings.lang);
    return MaterialApp(
      title: 'SignBridge AI',
      debugShowCheckedModeBanner: false,
      locale: locale,
      supportedLocales: L10n.supported,
      localizationsDelegates: const [
        L10nDelegate(),
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: kNavy,
        colorScheme: ColorScheme.fromSeed(
          seedColor: kBlue,
          brightness: Brightness.dark,
          primary: kCyan,
          secondary: kBlue,
          surface: const Color(0xFF12234D),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: kNavy,
          foregroundColor: Colors.white,
          centerTitle: true,
        ),
        cardTheme: CardThemeData(
          color: const Color(0xFF12234D),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: kBlue,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          ),
        ),
      ),
      builder: (context, child) {
        final scale = settings.textScale;
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(scale),
          ),
          child: child!,
        );
      },
      home: settings.onboarded ? const SplashThenHome() : const SplashThenOnboarding(),
    );
  }
}
