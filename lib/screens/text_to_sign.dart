import 'package:flutter/material.dart';
import '../l10n.dart';
import '../data/content.dart';
import 'sign_detail.dart';

class TextToSignScreen extends StatefulWidget {
  const TextToSignScreen({super.key});
  @override
  State<TextToSignScreen> createState() => _TextToSignScreenState();
}

class _TextToSignScreenState extends State<TextToSignScreen> {
  final _input = TextEditingController();
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    final hit = _query.isEmpty ? null : signForQuery(_query);
    return Scaffold(
      appBar: AppBar(title: Text(l.t('textToSign'))),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          TextField(
            controller: _input,
            style: const TextStyle(fontSize: 22, color: Colors.white),
            decoration: InputDecoration(
              hintText: l.t('typeWord'),
              hintStyle: const TextStyle(color: Colors.white38),
              filled: true,
              fillColor: const Color(0xFF12234D),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
              suffixIcon: IconButton(
                  icon: const Icon(Icons.search, color: Color(0xFF39D0E8)),
                  onPressed: () => setState(() => _query = _input.text)),
            ),
            onChanged: (v) => setState(() => _query = v),
          ),
          const SizedBox(height: 24),
          if (_query.isNotEmpty && hit == null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(l.t('signNotFound'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white70, fontSize: 15)),
              ),
            ),
          if (hit != null)
            Card(
              child: ListTile(
                leading: Text(hit.arabic, style: const TextStyle(fontSize: 34, color: Colors.white)),
                title: Text(l.isAr ? hit.nameAr : hit.nameEn,
                    style: const TextStyle(color: Colors.white)),
                trailing: const Icon(Icons.arrow_forward_ios, color: Colors.white54, size: 16),
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => SignDetailScreen(sign: hit))),
              ),
            ),
          if (_query.isEmpty)
            Wrap(
              spacing: 8, runSpacing: 8,
              children: ['أ', 'ب', 'س', 'م', 'ال', 'لا', 'ة', 'ي']
                  .map((w) => ActionChip(
                      label: Text(w, style: const TextStyle(fontSize: 18)),
                      onPressed: () {
                        _input.text = w;
                        setState(() => _query = w);
                      }))
                  .toList(),
            ),
        ]),
      ),
    );
  }
}
