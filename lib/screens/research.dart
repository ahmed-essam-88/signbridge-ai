import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import '../l10n.dart';

class ResearchScreen extends StatefulWidget {
  const ResearchScreen({super.key});
  @override
  State<ResearchScreen> createState() => _ResearchScreenState();
}

class _ResearchScreenState extends State<ResearchScreen> {
  Map<String, dynamic>? _m;

  @override
  void initState() {
    super.initState();
    rootBundle.loadString('assets/data/metrics.json').then((s) {
      setState(() => _m = jsonDecode(s) as Map<String, dynamic>);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    final m = _m;
    return Scaffold(
      appBar: AppBar(title: Text(l.t('research'))),
      body: m == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(padding: const EdgeInsets.all(20), children: [
              _h(l.t('dataset')),
              _p('AASL - RGB Arabic Alphabets Sign Language Dataset.\n'
                  '7,857 raw RGB images, 31 Arabic alphabet signs, 200+ participants.\n'
                  'License: CC BY-SA 4.0. Source: huggingface.co/datasets/pain/AASL\n'
                  'Landmarks extracted with Google MediaPipe Hand Landmarker; '
                  '${m['samples_total']} usable samples after detection filtering.'),
              _h(l.t('model')),
              _p('Pipeline: camera frame -> MediaPipe hand landmarks (21 x 3D) -> '
                  'wrist-relative normalization -> MLP classifier (128-64-31, TFLite, 76 KB) -> '
                  'temporal smoothing (majority vote, 8-frame window) -> text.\n'
                  'Split: ${(m['split'] as Map)['method']}.'),
              _h(l.t('metrics')),
              _metric('Test accuracy', _pct(m['tflite_test_accuracy'])),
              _metric('Precision (macro)', _pct(m['precision_macro'])),
              _metric('Recall (macro)', _pct(m['recall_macro'])),
              _metric('F1 (macro)', _pct(m['f1_macro'])),
              _metric('Inference (single sample, sandbox CPU)', '${m['inference_ms_single_sample_cpu']} ms'),
              _metric('Validation accuracy (final epoch)', _pct(m['final_val_accuracy'])),
              const SizedBox(height: 8),
              _p('Measured on a held-out test split of dataset images, not on live camera '
                  'streams. Real-world accuracy is lower and depends on lighting, camera '
                  'quality, and hand positioning.'),
              _h(l.t('limitations')),
              _p(l.t('limitation1')),
              _p(l.t('limitation2')),
              _p(l.t('limitation3')),
              _p(l.t('limitation4')),
            ]),
    );
  }

  String _pct(dynamic v) => '${((v as num) * 100).toStringAsFixed(1)}%';

  Widget _h(String t) => Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 6),
      child: Text(t,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF39D0E8))));

  Widget _p(String t) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(t, style: const TextStyle(fontSize: 14.5, color: Colors.white, height: 1.55)));

  Widget _metric(String k, String v) => Card(
        child: ListTile(
          dense: true,
          title: Text(k, style: const TextStyle(color: Colors.white70)),
          trailing: Text(v,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
        ),
      );
}
