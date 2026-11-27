import 'package:flutter/material.dart';
import '../l10n.dart';
import '../main.dart';
import '../data/content.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    final s = settings;
    final rate = s.practiceAttempts == 0
        ? 0.0
        : s.practiceCorrect / s.practiceAttempts;
    return Scaffold(
      appBar: AppBar(title: Text(l.t('progress'))),
      body: AnimatedBuilder(
        animation: s,
        builder: (_, __) => ListView(padding: const EdgeInsets.all(20), children: [
          _stat(l.t('signsLearned'), '${s.learnedSigns.length} / ${signInfos.length}', Icons.school),
          _stat(l.t('practiceAttempts'), '${s.practiceAttempts}', Icons.fitness_center),
          _stat(l.t('practiceSuccess'), '${(rate * 100).toStringAsFixed(0)}%', Icons.emoji_events),
          _stat(l.t('recognitionsDone'), '${s.recognitions}', Icons.back_hand),
          const SizedBox(height: 20),
          LinearProgressIndicator(
            value: signInfos.isEmpty ? 0 : s.learnedSigns.length / signInfos.length,
            minHeight: 12,
            borderRadius: BorderRadius.circular(6),
            backgroundColor: Colors.white12,
            color: const Color(0xFF39D0E8),
          ),
        ]),
      ),
    );
  }

  Widget _stat(String label, String value, IconData icon) => Card(
        child: ListTile(
          leading: Icon(icon, color: const Color(0xFF39D0E8)),
          title: Text(label, style: const TextStyle(color: Colors.white70)),
          trailing: Text(value,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
        ),
      );
}
