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
  static const double minConfidence = 0.55;

  bool get isLoaded => _interp != null;
  List<SignLabel> get labels => _labels;

  Future<void> load() async {
    final raw = await rootBundle.loadString('assets/models/labels.json');
    final list = jsonDecode(raw) as List;
    _labels = list
        .map((e) => SignLabel(e['key'] as String, e['arabic'] as String, e['index'] as int))
        .toList()
      ..sort((a, b) => a.index.compareTo(b.index));
    _interp = await Interpreter.fromAsset('assets/models/arsl_classifier.tflite');
  }

  /// landmarks: 21 points, each [x, y, z] as produced by MediaPipe hand landmarker.
  Float32List normalize(List<List<double>> landmarks) {
    final pts = List.generate(21, (i) => List<double>.from(landmarks[i]));
    final wrist = pts[0];
    for (final p in pts) {
      p[0] -= wrist[0];
      p[1] -= wrist[1];
      p[2] -= wrist[2];
    }
    final scale = sqrt(pow(pts[12][0], 2) + pow(pts[12][1], 2) + pow(pts[12][2], 2));
    final out = Float32List(63);
    for (var i = 0; i < 21; i++) {
      for (var j = 0; j < 3; j++) {
        out[i * 3 + j] = scale > 1e-6 ? pts[i][j] / scale : 0.0;
      }
    }
    return out;
  }

  /// Returns a smoothed prediction, or null when the model is not confident
  /// enough (caller shows "low confidence", never an invented letter).
  Prediction? predict(List<List<double>> landmarks) {
    final interp = _interp;
    if (interp == null || landmarks.length != 21) return null;
    final input = normalize(landmarks).reshape([1, 63]);
    final output = List.filled(31, 0.0).reshape([1, 31]);
    interp.run(input, output);
    final probs = (output[0] as List).cast<double>();
    var best = 0;
    for (var i = 1; i < probs.length; i++) {
      if (probs[i] > probs[best]) best = i;
    }
    final conf = probs[best];
    if (conf < minConfidence) {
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
