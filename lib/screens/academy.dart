import 'package:flutter/material.dart';
import '../l10n.dart';
import '../main.dart';
import '../data/content.dart';
import 'sign_detail.dart';

class AcademyScreen extends StatelessWidget {
  const AcademyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    final levels = [l.t('beginner'), l.t('intermediate'), l.t('advanced')];
    return Scaffold(
      appBar: AppBar(title: Text(l.t('academy'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (var lvl = 1; lvl <= 3; lvl++) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(levels[lvl - 1],
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF39D0E8))),
            ),
            ...lessons.where((ls) => ls.level == lvl).map((ls) => _lessonCard(context, l, ls)),
          ],
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.sort_by_alpha, color: Color(0xFF39D0E8)),
              title: Text(l.t('alphabet'), style: const TextStyle(color: Colors.white)),
              subtitle: Text('31 ${l.t('signName')}', style: const TextStyle(color: Colors.white54, fontSize: 12)),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.white54),
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const SignListScreen(title: 'alphabet', keys: null))),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.pin, color: Colors.orange),
              title: Text(l.t('numbers'), style: const TextStyle(color: Colors.white)),
              subtitle: Text(l.isAr ? 'غير متاح: المجموعة الحالية للحروف فقط' : 'Not available: the current dataset covers letters only',
                  style: const TextStyle(color: Colors.white54, fontSize: 12)),
              enabled: false,
            ),
          ),
        ],
      ),
    );
  }

  Widget _lessonCard(BuildContext context, L10n l, Lesson ls) {
    final learnedCount = ls.signKeys.where((k) => settings.learnedSigns.contains(k)).length;
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: const Color(0xFF1E6FE8),
          child: Text('$learnedCount/${ls.signKeys.length}',
              style: const TextStyle(fontSize: 11, color: Colors.white)),
        ),
        title: Text(l.isAr ? ls.titleAr : ls.titleEn, style: const TextStyle(color: Colors.white)),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.white54),
        onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => SignListScreen(
                    title: l.isAr ? ls.titleAr : ls.titleEn, keys: ls.signKeys))),
      ),
    );
  }
}

class SignListScreen extends StatelessWidget {
  const SignListScreen({super.key, required this.title, required this.keys});
  final String title;
  final List<String>? keys;

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    final list = keys == null
        ? signInfos
        : keys!.map((k) => signByKey(k)).whereType<SignInfo>().toList();
    return Scaffold(
      appBar: AppBar(title: Text(title == 'alphabet' ? l.t('alphabet') : title)),
      body: GridView.builder(
        padding: const EdgeInsets.all(12),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3, childAspectRatio: 0.82, crossAxisSpacing: 8, mainAxisSpacing: 8),
        itemCount: list.length,
        itemBuilder: (_, i) {
          final s = list[i];
          final learned = settings.learnedSigns.contains(s.key);
          return Card(
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => Navigator.push(
                  context, MaterialPageRoute(builder: (_) => SignDetailScreen(sign: s))),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text(s.arabic, style: const TextStyle(fontSize: 34, color: Colors.white)),
                const SizedBox(height: 4),
                Text(l.isAr ? s.nameAr : s.nameEn,
                    style: const TextStyle(fontSize: 11, color: Colors.white70)),
                if (learned)
                  const Icon(Icons.check_circle, color: Color(0xFF39D0E8), size: 16),
              ]),
            ),
          );
        },
      ),
    );
  }
}
