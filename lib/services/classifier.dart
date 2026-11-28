import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:flutter/services.dart' show rootBundle;
import 'package:tflite_flutter/tflite_flutter.dart';

class SignLabel {
  SignLabel(this.key, this.arabic, this.index);
  final String key;
  final String arabic;
  final int index;
}

class Prediction {
  Prediction(this.label, this.confidence, this.stable);
  final SignLabel label;
  final double confidence;
  final bool stable;
}

/// On-device Arabic sign alphabet classifier.
/// Pipeline: 21 hand landmarks -> wrist-relative normalization -> TFLite MLP
/// -> temporal smoothing (majority vote over a sliding window).
class SignClassifier {
  Interpreter? _interp;
  List<SignLabel> _labels = [];
  final List<int> _window = [];
  static const int windowSize = 8;
  static const int minVotes = 5;
  static const double minConfidence = 0.70;
  static const double minMargin = 0.30;
  List<double>? _lo;
  List<double>? _hi;
  int _maxOutside = 3;

  bool get isLoaded => _interp != null;
  List<SignLabel> get labels => _labels;

  Future<void> load() async {
    final raw = await rootBundle.loadString('assets/models/labels.json');
    final list = jsonDecode(raw) as List;
    _labels = list
        .map((e) => SignLabel(e['key'] as String, e['arabic'] as String, e['index'] as int))
        .toList()
      ..sort((a, b) => a.index.compareTo(b.index));
    try {
      final pr = jsonDecode(await rootBundle.loadString('assets/models/hand_prior.json'));
      _lo = (pr['lo'] as List).map((e) => (e as num).toDouble()).toList();
      _hi = (pr['hi'] as List).map((e) => (e as num).toDouble()).toList();
      _maxOutside = (pr['maxOutside'] as num).toInt();
    } catch (_) {}
    // The v2 model ships as base64 text (assets/models/arsl_v2.b64).
    final b64 = (await rootBundle.loadString('assets/models/arsl_v2_a.b64')) +
        (await rootBundle.loadString('assets/models/arsl_v2_b.b64'));
    final bytes = base64Decode(b64.replaceAll(RegExp(r'\s'), ''));
    _interp = Interpreter.fromBuffer(bytes);
  }

  /// landmarks: 21 points, each [x, y, z] as produced by MediaPipe hand landmarker.
  /// Features are rotation-invariant: the hand is rotated in the image plane so
  /// the wrist -> middle-finger-base direction points up, then scaled by that
  /// length. This must stay identical to training/feat.py (canon).
  Float32List normalize(List<List<double>> landmarks) {
    final w = landmarks[0];
    final pts = List.generate(21, (i) => <double>[
          landmarks[i][0] - w[0],
          landmarks[i][1] - w[1],
          landmarks[i][2] - w[2],
        ]);
    final phi = atan2(pts[9][1], pts[9][0]);
    final d = -pi / 2 - phi;
    final c = cos(d), s = sin(d);
    for (final p in pts) {
      final x = p[0] * c - p[1] * s;
      final y = p[0] * s + p[1] * c;
      p[0] = x;
      p[1] = y;
    }
    final scale = sqrt(pow(pts[9][0], 2) + pow(pts[9][1], 2) + pow(pts[9][2], 2));
    final out = Float32List(63);
    if (scale < 1e-6) return out;
    for (var i = 0; i < 21; i++) {
      for (var j = 0; j < 3; j++) {
        out[i * 3 + j] = pts[i][j] / scale;
      }
    }
    return out;
  }

  /// True when the 21 points form a plausible hand shape (compared with the
  /// range seen in the training data). Rejects garbage detections.
  bool _plausible(Float32List f) {
    final lo = _lo, hi = _hi;
    if (lo == null || hi == null) return true;
    var outside = 0;
    for (var i = 0; i < 21; i++) {
      for (var j = 0; j < 3; j++) {
        final v = f[i * 3 + j];
        if (v < lo[i * 3 + j] || v > hi[i * 3 + j]) {
          outside++;
          break;
        }
      }
    }
    return outside <= _maxOutside;
  }

  /// Returns a smoothed prediction, or null when the model is not sure
  /// (caller shows "uncertain", never an invented letter).
  Prediction? predict(List<List<double>> landmarks) {
    final interp = _interp;
    if (interp == null || landmarks.length != 21) return null;
    final feats = normalize(landmarks);
    if (!_plausible(feats)) {
      _window.clear();
      return null;
    }
    final input = feats.reshape([1, 63]);
    final output = List.filled(31, 0.0).reshape([1, 31]);
    interp.run(input, output);
    final probs = (output[0] as List).cast<double>();
    var best = 0;
    for (var i = 1; i < probs.length; i++) {
      if (probs[i] > probs[best]) best = i;
    }
    var second = -1.0;
    for (var i = 0; i < probs.length; i++) {
      if (i != best && probs[i] > second) second = probs[i];
    }
    final conf = probs[best];
    if (conf < minConfidence || conf - second < minMargin) {
      _window.clear();
      return null;
    }
    _window.add(best);
    if (_window.length > windowSize) _window.removeAt(0);
    final votes = _window.where((v) => v == best).length;
    final stable = _window.length >= minVotes && votes >= minVotes;
    return Prediction(_labels[best], conf, stable);
  }

  void resetSmoothing() => _window.clear();

  void dispose() {
    _interp?.close();
    _interp = null;
  }
}
