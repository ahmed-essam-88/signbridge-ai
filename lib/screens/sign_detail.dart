import 'package:flutter/material.dart';
import '../l10n.dart';
import '../main.dart';
import '../data/content.dart';

class SignDetailScreen extends StatelessWidget {
  const SignDetailScreen({super.key, required this.sign});
  final SignInfo sign;

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    return AnimatedBuilder(animation: settings, builder: (context, _) {
    final learned = settings.learnedSigns.contains(sign.key);
    final saved = settings.savedSigns.contains(sign.key);
    return Scaffold(
      appBar: AppBar(
        title: Text('${sign.arabic} · ${l.isAr ? sign.nameAr : sign.nameEn}'),
        actions: [
          IconButton(
            icon: Icon(saved ? Icons.bookmark : Icons.bookmark_border,
                color: const Color(0xFF39D0E8)),
            onPressed: () => settings.toggleSaved(sign.key),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.asset(sign.asset, height: 260, fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => Container(
                    height: 260,
                    color: Colors.white10,
                    child: Center(
                        child: Text(sign.arabic,
                            style: const TextStyle(fontSize: 80, color: Colors.white))))),
          ),
          const SizedBox(height: 6),
          Text('AASL dataset · CC BY-SA 4.0',
              style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.5))),
          const SizedBox(height: 16),
          _section(l.t('description'),
              l.isAr
                  ? 'إشارة حرف ${sign.nameAr} (${sign.arabic}) في أبجدية لغة الإشارة العربية كما وردت في مجموعة بيانات AASL.'
                  : 'The sign for ${sign.nameEn} (${sign.arabic}) in the Arabic sign alphabet as captured in the AASL dataset.'),
          _section(l.t('steps'), l.isAr ? sign.tipAr : sign.tipEn),
          _section(l.t('commonMistakes'),
              l.isAr
                  ? 'تحريك اليد أثناء التعرف، إضاءة ضعيفة، أو خروج جزء من اليد من الإطار.'
                  : 'Moving the hand during recognition, poor lighting, or part of the hand leaving the frame.'),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: learned ? null : () => settings.markLearned(sign.key),
            icon: Icon(learned ? Icons.check : Icons.school),
            label: Text(learned ? l.t('learned') : l.t('markLearned')),
          ),
        ],
      ),
    );
    });
  }

  Widget _section(String title, String body) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF39D0E8))),
          const SizedBox(height: 4),
          Text(body, style: const TextStyle(fontSize: 15, color: Colors.white, height: 1.5)),
        ]),
      );
}
