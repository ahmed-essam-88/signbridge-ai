import 'package:flutter/material.dart';
import '../l10n.dart';
import 'onboarding.dart';
import 'home.dart';

class SplashThenOnboarding extends StatefulWidget {
  const SplashThenOnboarding({super.key});
  @override
  State<SplashThenOnboarding> createState() => _SplashThenOnboardingState();
}

class _SplashThenOnboardingState extends State<SplashThenOnboarding> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1800), () {
      if (mounted) {
        Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const OnboardingScreen()));
      }
    });
  }

  @override
  Widget build(BuildContext context) => const SplashBody();
}

class SplashThenHome extends StatefulWidget {
  const SplashThenHome({super.key});
  @override
  State<SplashThenHome> createState() => _SplashThenHomeState();
}

class _SplashThenHomeState extends State<SplashThenHome> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1400), () {
      if (mounted) {
        Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const HomeShell()));
      }
    });
  }

  @override
  Widget build(BuildContext context) => const SplashBody();
}

class SplashBody extends StatefulWidget {
  const SplashBody({super.key});
  @override
  State<SplashBody> createState() => _SplashBodyState();
}

class _SplashBodyState extends State<SplashBody> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))
        ..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    return Scaffold(
      body: Center(
        child: FadeTransition(
          opacity: CurvedAnimation(parent: _c, curve: Curves.easeIn),
          child: ScaleTransition(
            scale: Tween(begin: 0.85, end: 1.0)
                .animate(CurvedAnimation(parent: _c, curve: Curves.easeOutBack)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 110,
                  height: 110,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [Color(0xFF1E6FE8), Color(0xFF39D0E8)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(color: const Color(0xFF39D0E8).withValues(alpha: 0.35), blurRadius: 30),
                    ],
                  ),
                  child: const Icon(Icons.sign_language, size: 58, color: Colors.white),
                ),
                const SizedBox(height: 22),
                Text(l.t('appName'),
                    style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: Colors.white)),
                const SizedBox(height: 8),
                Text(l.t('splashTagline'),
                    style: TextStyle(fontSize: 15, color: Colors.white.withValues(alpha: 0.75))),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
