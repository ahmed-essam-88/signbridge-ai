import 'package:flutter/material.dart';
import '../l10n.dart';
import '../main.dart';
import 'home.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pc = PageController();
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    final slides = [
      (Icons.sign_language, l.t('onb1t'), l.t('onb1b')),
      (Icons.school, l.t('onb2t'), l.t('onb2b')),
      (Icons.lock, l.t('onb3t'), l.t('onb3b')),
    ];
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: AlignmentDirectional.topEnd,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  _langButton('ar', 'عربي'),
                  const SizedBox(width: 8),
                  _langButton('en', 'EN'),
                  TextButton(
                    onPressed: _finish,
                    child: Text(l.t('skip')),
                  ),
                ]),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pc,
                itemCount: slides.length,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (_, i) {
                  final s = slides[i];
                  return Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(s.$1, size: 120, color: const Color(0xFF39D0E8)),
                        const SizedBox(height: 32),
                        Text(s.$2,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
                        const SizedBox(height: 16),
                        Text(s.$3,
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 16, height: 1.5, color: Colors.white.withValues(alpha: 0.8))),
                      ],
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: List.generate(
                        slides.length,
                        (i) => Container(
                              margin: const EdgeInsetsDirectional.only(end: 6),
                              width: _page == i ? 22 : 8,
                              height: 8,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(4),
                                color: _page == i ? const Color(0xFF39D0E8) : Colors.white24,
                              ),
                            )),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      if (_page < slides.length - 1) {
                        _pc.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
                      } else {
                        _finish();
                      }
                    },
                    child: Text(_page < slides.length - 1 ? l.t('next') : l.t('getStarted')),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _langButton(String code, String label) {
    final active = settings.lang == code;
    return GestureDetector(
      onTap: () => settings.setLang(code),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: active ? const Color(0xFF1E6FE8) : Colors.white12,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(label, style: const TextStyle(color: Colors.white)),
      ),
    );
  }

  Future<void> _finish() async {
    await settings.completeOnboarding();
    if (mounted) {
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const HomeShell()));
    }
  }
}
