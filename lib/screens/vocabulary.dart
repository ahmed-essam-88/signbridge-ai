import 'package:flutter/material.dart';
import '../l10n.dart';
import '../main.dart';
import '../data/content.dart';
import 'sign_detail.dart';

class VocabularyScreen extends StatelessWidget {
  const VocabularyScreen({super.key, this.savedOnly = false});
  final bool savedOnly;

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    return AnimatedBuilder(animation: settings, builder: (context, _) {
    final list = savedOnly
        ? signInfos.where((s) => settings.savedSigns.contains(s.key)).toList()
        : signInfos;
    return Scaffold(
      appBar: AppBar(title: Text(savedOnly ? l.t('savedSigns') : l.t('vocabulary'))),
      body: list.isEmpty
          ? Center(child: Text(l.t('noRecent'), style: const TextStyle(color: Colors.white54)))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: list.length,
              itemBuilder: (_, i) {
                final s = list[i];
                return Card(
                  child: ListTile(
                    leading: Text(s.arabic, style: const TextStyle(fontSize: 28, color: Colors.white)),
                    title: Text(l.isAr ? s.nameAr : s.nameEn,
                        style: const TextStyle(color: Colors.white)),
                    subtitle: Text(s.key, style: const TextStyle(color: Colors.white54, fontSize: 11)),
                    trailing: Icon(
                        settings.savedSigns.contains(s.key)
                            ? Icons.bookmark
                            : Icons.bookmark_border,
                        color: const Color(0xFF39D0E8)),
                    onTap: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => SignDetailScreen(sign: s))),
                    onLongPress: () => settings.toggleSaved(s.key),
                  ),
                );
              },
            ),
    );
    });
  }
}
