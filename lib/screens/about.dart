import 'package:flutter/material.dart';
import '../l10n.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.t('about'))),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        const Icon(Icons.sign_language, size: 72, color: Color(0xFF39D0E8)),
        const SizedBox(height: 12),
        Text(l.t('appName'),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
        const SizedBox(height: 16),
        _t(l.t('aboutBody')),
        const SizedBox(height: 16),
        Text(l.t('privacy'),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF39D0E8))),
        const SizedBox(height: 6),
        _t(l.t('privacyBody')),
        const SizedBox(height: 16),
        _t('Developer · المطوّر: احمد عصام محمد توفيق حسن'),
        const SizedBox(height: 8),
        _t('SignBridge AI v1.0.0 · AASL dataset (CC BY-SA 4.0) · MediaPipe (Apache 2.0) · TensorFlow Lite (Apache 2.0)'),
      ]),
    );
  }

  Widget _t(String s) => Text(s,
      style: const TextStyle(fontSize: 14.5, color: Colors.white, height: 1.6));
}
