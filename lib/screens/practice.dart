import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hand_landmarker/hand_landmarker.dart';
import '../l10n.dart';
import '../main.dart';
import '../data/content.dart';
import '../services/classifier.dart';

class PracticeScreen extends StatefulWidget {
  const PracticeScreen({super.key});
  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  CameraController? _controller;
  HandLandmarkerPlugin? _plugin;
  final _classifier = SignClassifier();
  bool _ready = false;
  bool _cameraOn = false;
  late SignInfo _target;
  Prediction? _current;
  bool? _lastResult;
  String? _camError;

  @override
  void initState() {
    super.initState();
    _target = (List.of(signInfos)..shuffle()).first;
    _initModel();
  }

  Future<void> _initModel() async {
    await _classifier.load();
    if (mounted) setState(() => _ready = true);
  }

  Future<void> _startCamera() async {
    try {
      setState(() => _camError = null);
      final cams = await availableCameras();
      if (cams.isEmpty) throw 'No camera found';
      final cam = cams.firstWhere((c) => c.lensDirection == CameraLensDirection.front,
          orElse: () => cams.first);
      _controller = CameraController(cam, ResolutionPreset.medium, enableAudio: false);
      _plugin = HandLandmarkerPlugin.create(numHands: 1, minHandDetectionConfidence: 0.5);
      await _controller!.initialize();
      await _controller!.startImageStream((img) {
        try {
          _plugin?.processFrame(img, _controller!.description.sensorOrientation);
        } catch (_) {}
      });
      if (mounted) setState(() => _cameraOn = true);
    } catch (e) {
      await _stopCamera();
      if (mounted) setState(() => _camError = e.toString());
    }
  }

  Future<void> _stopCamera() async {
    await _controller?.stopImageStream();
    await _controller?.dispose();
    _controller = null;
    _plugin?.dispose();
    _plugin = null;
    if (mounted) setState(() => _cameraOn = false);
  }

  void _onHands(List<Hand> hands) {
    if (!mounted) return;
    if (hands.isEmpty) {
      if (_current != null) {
        setState(() => _current = null);
        _classifier.resetSmoothing();
      }
      return;
    }
    final lms =
        hands.first.landmarks.map((lm) => <double>[lm.x, lm.y, lm.z]).toList();
    final pred = _classifier.predict(lms);
    if (pred != null && pred.stable && (_current?.label.key != pred.label.key)) {
      final correct = pred.label.key == _target.key;
      settings.recordPractice(correct);
      setState(() => _lastResult = correct);
      if (correct && settings.haptics) HapticFeedback.mediumImpact();
      if (correct) {
        Future.delayed(const Duration(milliseconds: 900), () {
          if (mounted) {
            setState(() {
              _target = (List.of(signInfos)..shuffle()).first;
              _lastResult = null;
            });
            _classifier.resetSmoothing();
          }
        });
      }
    }
    setState(() => _current = pred);
  }

  @override
  void dispose() {
    _stopCamera();
    _classifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.t('practiceTitle'))),
      body: !_ready
          ? const Center(child: CircularProgressIndicator())
          : Column(children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.asset(_target.asset,
                            width: 90, height: 90, fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const SizedBox(width: 90, height: 90)),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(l.t('showSign'),
                              style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.7))),
                          Text('${_target.arabic} · ${l.isAr ? _target.nameAr : _target.nameEn}',
                              style: const TextStyle(
                                  fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white)),
                        ]),
                      ),
                    ]),
                  ),
                ),
              ),
              if (_lastResult != null)
                Text(_lastResult! ? l.t('correct') : l.t('tryAgain'),
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: _lastResult! ? Colors.greenAccent : Colors.orange)),
              Expanded(
                child: _cameraOn
                    ? Stack(fit: StackFit.expand, children: [
                        Center(
                          child: AspectRatio(
                            aspectRatio: _controller!.value.previewSize!.height /
                                _controller!.value.previewSize!.width,
                            child: Stack(children: [
                              CameraPreview(_controller!),
                              StreamBuilder<List<Hand>>(
                                stream: _plugin!.landmarkStream,
                                builder: (_, snap) {
                                  final hands = snap.data ?? [];
                                  WidgetsBinding.instance.addPostFrameCallback(
                                      (_) => _onHands(hands));
                                  return const SizedBox.shrink();
                                },
                              ),
                            ]),
                          ),
                        ),
                        Positioned(
                          bottom: 12, left: 0, right: 0,
                          child: Center(
                            child: Text(
                              _current == null
                                  ? l.t('lowConfidence')
                                  : '${_current!.label.arabic} ${(_current!.confidence * 100).toStringAsFixed(0)}%',
                              style: const TextStyle(fontSize: 20, color: Colors.white,
                                  backgroundColor: Colors.black54),
                            ),
                          ),
                        ),
                      ])
                    : Center(
                        child: Column(mainAxisSize: MainAxisSize.min, children: [
                          if (_camError != null)
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Text('${l.t('cameraStatus')}: $_camError',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(color: Colors.orange)),
                            ),
                          ElevatedButton.icon(
                            onPressed: _startCamera,
                            icon: const Icon(Icons.videocam),
                            label: Text(l.t('cameraOn')),
                          ),
                        ]),
                      ),
              ),
              if (_cameraOn)
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: OutlinedButton(
                      onPressed: _stopCamera, child: Text(l.t('cameraOff'))),
                ),
            ]),
    );
  }
}
