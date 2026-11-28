import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'models.dart';
import 'state.dart';
import 'screens/onboarding.dart';
import 'screens/shell.dart';
import 'demo.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final state = AppState();
  await state.load();
  final demo = demoKey();
  if (demo != null) applyDemoState(state);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(statusBarColor: Colors.transparent));
  runApp(MasarApp(state: state, demo: demo));
}

class MasarApp extends StatelessWidget {
  final AppState state;
  final String? demo;
  const MasarApp({super.key, required this.state, this.demo});

  @override
  Widget build(BuildContext context) {
    return AppScope(
      notifier: state,
      child: ListenableBuilder(
        listenable: state,
        builder: (context, _) => MaterialApp(
          title: 'Masar | مَسار',
          debugShowCheckedModeBanner: false,
          locale: Locale(state.lang),
          supportedLocales: const [Locale('ar'), Locale('en')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: buildTheme(),
          builder: (context, child) {
            final mq = MediaQuery.of(context);
            if (mq.size.width <= 520) return child!;
            return ColoredBox(
              color: const Color(0xFF0A2E4D),
              child: Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: SizedBox(
                    width: 430,
                    height: mq.size.height,
                    child: MediaQuery(
                      data: mq.copyWith(size: Size(430, mq.size.height)),
                      child: child!,
                    ),
                  ),
                ),
              ),
            );
          },
          home: demo == null || demo == 'splash' ? const SplashScreen() : demoScreen(demo!, state),
        ),
      ),
    );
  }
}

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: MC.teal, primary: MC.deep, secondary: MC.coral, surface: Colors.white);
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: 'Tajawal',
    scaffoldBackgroundColor: MC.bg,
    appBarTheme: const AppBarTheme(
      backgroundColor: MC.bg,
      foregroundColor: MC.navy,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(fontFamily: 'Tajawal', fontSize: 19, fontWeight: FontWeight.w800, color: MC.navy),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      margin: EdgeInsets.zero,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: MC.deep,
        minimumSize: const Size(48, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontFamily: 'Tajawal', fontWeight: FontWeight.w800, fontSize: 16),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 52),
        foregroundColor: MC.deep,
        side: const BorderSide(color: MC.deep, width: 1.4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontFamily: 'Tajawal', fontWeight: FontWeight.w800, fontSize: 16),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      side: BorderSide.none,
      backgroundColor: Colors.white,
      selectedColor: MC.teal.withValues(alpha: .18),
      labelStyle: const TextStyle(fontFamily: 'Tajawal', fontWeight: FontWeight.w600, color: MC.ink),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: MC.teal.withValues(alpha: .2),
      labelTextStyle: WidgetStateProperty.all(const TextStyle(fontFamily: 'Tajawal', fontSize: 12, fontWeight: FontWeight.w700)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ),
  );
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..forward();

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 2000), () {
      if (!mounted) return;
      final s = AppScope.read(context);
      Navigator.of(context).pushReplacement(PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (_, _, _) => s.onboarded ? const Shell() : const OnboardingScreen(),
        transitionsBuilder: (_, a, _, child) => FadeTransition(opacity: a, child: child),
      ));
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [MC.navy, MC.deep, MC.teal]),
        ),
        child: Center(
          child: FadeTransition(
            opacity: CurvedAnimation(parent: _c, curve: Curves.easeOut),
            child: ScaleTransition(
              scale: Tween(begin: .7, end: 1.0).animate(CurvedAnimation(parent: _c, curve: Curves.elasticOut)),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Container(
                  width: 150,
                  height: 150,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(40), boxShadow: [
                    BoxShadow(color: Colors.black.withValues(alpha: .25), blurRadius: 30, offset: const Offset(0, 12)),
                  ]),
                  child: Image.asset('assets/img/mark.png'),
                ),
                const SizedBox(height: 26),
                const Text('مَسار', style: TextStyle(color: Colors.white, fontSize: 54, fontWeight: FontWeight.w800, height: 1)),
                const SizedBox(height: 6),
                const Text('M A S A R', style: TextStyle(color: Color(0xFF9FF1E9), fontSize: 20, fontWeight: FontWeight.w800, letterSpacing: 4)),
                const SizedBox(height: 14),
                const Text('دليلك الذكي لواجهة جدة البحرية', style: TextStyle(color: Colors.white70, fontSize: 16)),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
