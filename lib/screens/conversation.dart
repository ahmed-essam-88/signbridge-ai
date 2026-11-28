import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../l10n.dart';
import '../main.dart';
import 'live_translate.dart';
import 'text_to_sign.dart';

class ConversationScreen extends StatefulWidget {
  const ConversationScreen({super.key});
  @override
  State<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen> {
  final _input = TextEditingController();
  final _tts = FlutterTts();
  final List<({bool hearing, String text})> _messages = [];

  Future<void> _send({bool speak = true}) async {
    final text = _input.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _messages.add((hearing: true, text: text));
      _input.clear();
    });
    if (speak && settings.tts) {
      await _tts.setLanguage(settings.lang == 'ar' ? 'ar' : 'en-US');
      await _tts.speak(text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.t('conversation'))),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.all(8),
          child: Text(l.t('limitation1'),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11.5, color: Colors.white.withValues(alpha: 0.55))),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _messages.length,
            itemBuilder: (_, i) {
              final m = _messages[i];
              return Align(
                alignment: m.hearing
                    ? AlignmentDirectional.centerEnd
                    : AlignmentDirectional.centerStart,
                child: GestureDetector(
                 onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => TextToSignScreen(initial: m.text))),
                 child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: m.hearing ? const Color(0xFF1E6FE8) : const Color(0xFF12234D),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(m.text,
                      style: const TextStyle(fontSize: 21, color: Colors.white)),
                ),
                ),
              );
            },
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(children: [
              Expanded(
                child: TextField(
                  controller: _input,
                  style: const TextStyle(fontSize: 20, color: Colors.white),
                  decoration: InputDecoration(
                    hintText: l.t('typeMessage'),
                    hintStyle: const TextStyle(color: Colors.white38),
                    filled: true,
                    fillColor: const Color(0xFF12234D),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none),
                  ),
                  onSubmitted: (_) => _send(),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                  onPressed: _send,
                  icon: const Icon(Icons.send, color: Color(0xFF39D0E8), size: 28)),
              IconButton(
                tooltip: l.t('signReply'),
                onPressed: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const LiveTranslateScreen())),
                icon: const Icon(Icons.sign_language, color: Color(0xFF39D0E8), size: 28),
              ),
            ]),
          ),
        ),
      ]),
    );
  }
}
