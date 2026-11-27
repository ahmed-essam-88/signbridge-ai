import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:hand_landmarker/hand_landmarker.dart';
import '../l10n.dart';
import '../main.dart';
import '../services/classifier.dart';

class LiveTranslateScreen extends StatefulWidget {
  const LiveTranslateScreen({super.key});
  @override
  State<LiveTranslateScreen> createState() => _LiveTranslateScreenState();
}

class _LiveTranslateScreenState extends State<LiveTranslateScreen> {
  CameraController? _controller;
  HandLandmarkerPlugin? _plugin;
  final _classifier = SignClassifier();
  final _tts = FlutterTts();
  bool _ready = false;
  bool _handVisible = false;
  Prediction? _current;
  String? _error;
  final List<String> _sentence = [];
  String? _lastAdded;
  DateTime _lastAddTime = DateTime.fromMillisecondsSinceEpoch(0);

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    try {
      await _classifier.load();
      final cams = await availableCameras();
      final cam = cams.firstWhere(
          (c) => c.lensDirection == CameraLensDirection.front,
          orElse: () => cams.first);
      _controller = CameraController(cam, ResolutionPreset.medium, enableAudio: false);
      _plugin = HandLandmarkerPlugin.create(
        numHands: 1,
        minHandDetectionConfidence: 0.5,
        delegate: HandLandmarkerDelegate.cpu,
      );
      await _controller!.initialize();
      await _controller!.startImageStream((img) {
        try {
          _plugin?.processFrame(img, _controller!.description.sensorOrientation);
        } catch (_) {}
      });
      if (mounted) setState(() => _ready = true);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    }
  }

  void _onHands(List<Hand> hands) {
    if (!mounted) return;
    if (hands.isEmpty) {
      if (_handVisible || _current != null) {
        setState(() {
          _handVisible = false;
          _current = null;
        });
        _classifier.resetSmoothing();
      }
      return;
    }
    final lms = hands.first.landmarks
        .map((lm) => <double>[lm.x, lm.y, lm.z])
        .toList();
    final pred = _classifier.predict(lms);
    final wasStable = _current?.stable ?? false;
    setState(() {
      _handVisible = true;
      _current = pred;
    });
    if (pred != null && pred.stable && !wasStable) {
      final now = DateTime.now();
      if (_lastAdded != pred.label.key ||
          now.difference(_lastAddTime).inMilliseconds > 1500) {
        setState(() {
          _sentence.add(pred.label.arabic);
          _lastAdded = pred.label.key;
          _lastAddTime = now;
        });
        settings.recordRecognition(pred.label.key);
        if (settings.haptics) HapticFeedback.lightImpact();
      }
    }
  }

  Future<void> _speak() async {
    if (_sentence.isEmpty || !settings.tts) return;
    await _tts.setLanguage(settings.lang == 'ar' ? 'ar' : 'en-US');
    await _tts.speak(_sentence.join(' '));
  }

  @override
  void dispose() {
    _controller?.stopImageStream();
    _controller?.dispose();
    _plugin?.dispose();
    _classifier.dispose();
    _tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.t('startLive'))),
      body: _error != null
          ? _errorView(l)
          : !_ready
              ? const Center(child: CircularProgressIndicator())
              : Column(children: [
                  Expanded(flex: 5, child: _cameraView(l)),
                  Expanded(flex: 4, child: _resultPanel(l)),
                ]),
    );
  }

  Widget _errorView(L10n l) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text('${l.t('cameraStatus')}: $_error',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70)),
        ),
      );

  Widget _cameraView(L10n l) {
    final controller = _controller!;
    final size = controller.value.previewSize!;
    return Stack(fit: StackFit.expand, children: [
      Center(
        child: AspectRatio(
          aspectRatio: size.height / size.width,
          child: Stack(children: [
            CameraPreview(controller),
            StreamBuilder<List<Hand>>(
              stream: _plugin!.landmarkStream,
              builder: (context, snap) {
                final hands = snap.data ?? [];
                WidgetsBinding.instance.addPostFrameCallback((_) => _onHands(hands));
                return const SizedBox.shrink();
              },
            ),
          ]),
        ),
      ),
      Positioned(
        top: 12,
        left: 12,
        right: 12,
        child: Row(children: [
          _chip(l.t('cameraOn'), Colors.green),
          const SizedBox(width: 8),
          _chip(_handVisible ? l.t('handStatus') : l.t('noHand'),
              _handVisible ? Colors.green : Colors.orange),
        ]),
      ),
      if (!_handVisible)
        Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            decoration: BoxDecoration(
                color: Colors.black54, borderRadius: BorderRadius.circular(12)),
            child: Text(l.t('positionGuide'),
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white)),
          ),
        ),
    ]);
  }

  Widget _chip(String text, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
            color: color.withValues(alpha: 0.25),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: color)),
        child: Text(text, style: const TextStyle(fontSize: 12, color: Colors.white)),
      );

  Widget _resultPanel(L10n l) {
    final pred = _current;
    return Container(
      width: double.infinity,
      color: const Color(0xFF0D2148),
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(l.t('recognized'),
                  style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.6))),
              Text(
                pred == null
                    ? (_handVisible ? l.t('lowConfidence') : l.t('unrecognized'))
                    : '${pred.label.arabic}  (${L10n.of(context).isAr ? '' : _nameOf(pred.label.key)})',
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.bold,
                  color: pred == null ? Colors.orange : const Color(0xFF39D0E8),
                ),
              ),
            ]),
          ),
          if (pred != null)
            Column(children: [
              Text(l.t('confidence'),
                  style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.6))),
              Text('${(pred.confidence * 100).toStringAsFixed(0)}%',
                  style: const TextStyle(fontSize: 22, color: Colors.white)),
            ]),
        ]),
        const SizedBox(height: 10),
        Text('${l.t('sentence')}:', style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.6))),
        const SizedBox(height: 4),
        Expanded(
          child: SingleChildScrollView(
            child: Text(
              _sentence.isEmpty ? '—' : _sentence.join(' '),
              style: const TextStyle(fontSize: 22, color: Colors.white, height: 1.6),
            ),
          ),
        ),
        Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
          TextButton.icon(
              onPressed: _sentence.isEmpty
                  ? null
                  : () => setState(() => _sentence.removeLast()),
              icon: const Icon(Icons.backspace),
              label: Text(l.t('deleteWord'))),
          TextButton.icon(
              onPressed: _sentence.isEmpty ? null : () => setState(() => _sentence.clear()),
              icon: const Icon(Icons.clear),
              label: Text(l.t('clear'))),
          TextButton.icon(
              onPressed: _sentence.isEmpty ? null : _speak,
              icon: const Icon(Icons.volume_up),
              label: Text(l.t('speak'))),
        ]),
      ]),
    );
  }

  String _nameOf(String key) {
    for (final s in _classifier.labels) {
      if (s.key == key) return s.key;
    }
    return key;
  }
}
