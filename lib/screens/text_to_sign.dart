import 'dart:async';
import 'package:flutter/material.dart';
import '../l10n.dart';
import '../data/content.dart';
import 'sign_detail.dart';

class TextToSignScreen extends StatefulWidget {
  const TextToSignScreen({super.key, this.initial = ''});
  final String initial;
  @override
  State<TextToSignScreen> createState() => _TextToSignScreenState();
}

class _TextToSignScreenState extends State<TextToSignScreen> {
  final _input = TextEditingController();
  String _query = '';
  Timer? _timer;
  int _playIndex = -1;

  @override
  void initState() {
    super.initState();
    _input.text = widget.initial;
    _query = widget.initial;
  }

  List<SignInfo> _flat(List<SpelledWord> words) => [
        for (final w in words)
          for (final u in w.units)
            if (u.sign != null) u.sign!
      ];

  void _play(List<SignInfo> seq) {
    _timer?.cancel();
    if (seq.isEmpty) return;
    setState(() => _playIndex = 0);
    _timer = Timer.periodic(const Duration(milliseconds: 1100), (t) {
      if (!mounted) return t.cancel();
      if (_playIndex + 1 >= seq.length) {
        t.cancel();
        setState(() => _playIndex = -1);
      } else {
        setState(() => _playIndex++);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    final words = _query.trim().isEmpty ? <SpelledWord>[] : spellText(_query);
    final seq = _flat(words);
    final missing = words.fold<int>(0, (a, w) => a + w.missing);
    return Scaffold(
      appBar: AppBar(title: Text(l.t('textToSign'))),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            controller: _input,
            minLines: 1,
            maxLines: 3,
            style: const TextStyle(fontSize: 22, color: Colors.white),
            decoration: InputDecoration(
              hintText: l.t('typeWord'),
              hintStyle: const TextStyle(color: Colors.white38),
              filled: true,
              fillColor: const Color(0xFF12234D),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.clear, color: Colors.white54),
                      onPressed: () {
                        _timer?.cancel();
                        _input.clear();
                        setState(() {
                          _query = '';
                          _playIndex = -1;
                        });
                      }),
            ),
            onChanged: (v) {
              _timer?.cancel();
              setState(() {
                _query = v;
                _playIndex = -1;
              });
            },
          ),
          const SizedBox(height: 8),
          Text(
              l.isAr
                  ? 'يتم تهجئة أي كلمة أو جملة حرفاً حرفاً بإشارات الأبجدية (قاعدة ثابتة وليست ذكاءً اصطناعياً). لا توجد هنا إشارات للكلمات الكاملة.'
                  : 'Any word or sentence is spelled letter by letter with the alphabet signs (a fixed rule, not AI). Whole-word signs are not included.',
              style: TextStyle(fontSize: 11.5, color: Colors.white.withValues(alpha: 0.55))),
          const SizedBox(height: 16),
          if (_query.trim().isEmpty)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ['مرحبا', 'السلام عليكم', 'شكرا', 'اسمي أحمد', 'مصر', 'لا']
                  .map((w) => ActionChip(
                      label: Text(w, style: const TextStyle(fontSize: 18)),
                      onPressed: () {
                        _input.text = w;
                        setState(() => _query = w);
                      }))
                  .toList(),
            )
          else if (words.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(l.t('signNotFound'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white70, fontSize: 15)),
              ),
            )
          else ...[
            if (_playIndex >= 0 && _playIndex < seq.length)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(children: [
                    Image.asset(seq[_playIndex].asset, height: 200, fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => Text(seq[_playIndex].arabic,
                            style: const TextStyle(fontSize: 80, color: Colors.white))),
                    Text('${seq[_playIndex].arabic}  ${l.isAr ? seq[_playIndex].nameAr : seq[_playIndex].nameEn}',
                        style: const TextStyle(fontSize: 24, color: Colors.white)),
                  ]),
                ),
              ),
            Row(children: [
              ElevatedButton.icon(
                  onPressed: seq.isEmpty ? null : () => _play(seq),
                  icon: const Icon(Icons.play_arrow),
                  label: Text(l.isAr ? 'عرض متتابع' : 'Play in sequence')),
              const SizedBox(width: 12),
              Text('${seq.length} ${l.isAr ? 'إشارة' : 'signs'}',
                  style: const TextStyle(color: Colors.white70)),
            ]),
            if (missing > 0)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                    l.isAr
                        ? 'تم تخطي $missing رمز ليس له إشارة في الأبجدية المدعومة (أرقام أو رموز أو حروف غير عربية).'
                        : '$missing character(s) skipped: no sign in the supported alphabet (digits, symbols or non-Arabic letters).',
                    style: const TextStyle(color: Colors.orange, fontSize: 12.5)),
              ),
            const SizedBox(height: 12),
            for (final w in words) ...[
              Text(w.word, style: const TextStyle(fontSize: 18, color: Color(0xFF39D0E8))),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final u in w.units)
                    InkWell(
                      onTap: u.sign == null
                          ? null
                          : () => Navigator.push(context,
                              MaterialPageRoute(builder: (_) => SignDetailScreen(sign: u.sign!))),
                      child: Container(
                        width: 84,
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                            color: const Color(0xFF12234D),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                                color: u.sign == null ? Colors.orange : Colors.white12)),
                        child: Column(children: [
                          SizedBox(
                            height: 70,
                            child: u.sign == null
                                ? const Icon(Icons.block, color: Colors.orange)
                                : Image.asset(u.sign!.asset, fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => const Icon(Icons.pan_tool, color: Colors.white54)),
                          ),
                          Text(u.char, style: const TextStyle(fontSize: 22, color: Colors.white)),
                        ]),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),
            ],
          ],
        ],
      ),
    );
  }
}
