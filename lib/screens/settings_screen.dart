import 'package:flutter/material.dart';
import '../l10n.dart';
import '../main.dart';
import 'research.dart';
import 'about.dart';
import 'text_to_sign.dart';
import 'vocabulary.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.t('settingsTitle'))),
      body: AnimatedBuilder(
        animation: settings,
        builder: (_, __) => ListView(padding: const EdgeInsets.all(16), children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.language, color: Color(0xFF39D0E8)),
              title: Text(l.t('language'), style: const TextStyle(color: Colors.white)),
              trailing: SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'ar', label: Text('عربي')),
                  ButtonSegment(value: 'en', label: Text('EN')),
                ],
                selected: {settings.lang},
                onSelectionChanged: (s) => settings.setLang(s.first),
              ),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.format_size, color: Color(0xFF39D0E8)),
              title: Text(l.t('textSize'), style: const TextStyle(color: Colors.white)),
              subtitle: Slider(
                value: settings.textScale,
                min: 0.85,
                max: 1.5,
                divisions: 5,
                label: '${(settings.textScale * 100).round()}%',
                onChanged: (v) => settings.setTextScale(v),
              ),
            ),
          ),
          Card(
            child: SwitchListTile(
              secondary: const Icon(Icons.volume_up, color: Color(0xFF39D0E8)),
              title: Text(l.t('ttsVoice'), style: const TextStyle(color: Colors.white)),
              value: settings.tts,
              onChanged: (v) => settings.setTts(v),
            ),
          ),
          Card(
            child: SwitchListTile(
              secondary: const Icon(Icons.vibration, color: Color(0xFF39D0E8)),
              title: Text(l.t('haptics'), style: const TextStyle(color: Colors.white)),
              value: settings.haptics,
              onChanged: (v) => settings.setHaptics(v),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.text_fields, color: Color(0xFF39D0E8)),
              title: Text(l.t('textToSign'), style: const TextStyle(color: Colors.white)),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.white54),
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const TextToSignScreen())),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.menu_book, color: Color(0xFF39D0E8)),
              title: Text(l.t('vocabulary'), style: const TextStyle(color: Colors.white)),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.white54),
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const VocabularyScreen())),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.science, color: Color(0xFF39D0E8)),
              title: Text(l.t('research'), style: const TextStyle(color: Colors.white)),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.white54),
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const ResearchScreen())),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.info, color: Color(0xFF39D0E8)),
              title: Text(l.t('about'), style: const TextStyle(color: Colors.white)),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.white54),
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const AboutScreen())),
            ),
          ),
        ]),
      ),
    );
  }
}
