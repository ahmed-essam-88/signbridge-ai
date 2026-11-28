import 'package:flutter_test/flutter_test.dart';
import 'dart:math';
import 'package:signbridge_ai/data/content.dart';
import 'package:signbridge_ai/services/classifier.dart';

void main() {
  test('content: 31 signs with unique keys and assets', () {
    expect(signInfos.length, 31);
    final keys = signInfos.map((s) => s.key).toSet();
    expect(keys.length, 31);
    for (final s in signInfos) {
      expect(s.arabic.isNotEmpty, true);
      expect(s.asset.startsWith('assets/signs/'), true);
    }
  });

  test('content: lessons reference existing signs', () {
    for (final ls in lessons) {
      for (final k in ls.signKeys) {
        expect(signByKey(k), isNotNull, reason: k);
      }
    }
  });

  test('query: arabic letter, english name, and miss return', () {
    expect(signForQuery('أ')?.key, 'Alef');
    expect(signForQuery('meem')?.key, 'Meem');
    expect(signForQuery('xyz'), isNull);
    expect(signForQuery(''), isNull);
  });

  test('spellText: sentence spelled letter by letter', () {
    final w = spellText('السلام عليكم');
    expect(w.length, 2);
    expect(w[0].units.first.sign?.key, 'Al');
    expect(w[0].units.every((u) => u.sign != null), true);
    expect(w[1].units.map((u) => u.sign?.key).toList(),
        ['Ain', 'Lam', 'Yeh', 'Kaf', 'Meem']);
  });

  test('spellText: laa, digits skipped, empty', () {
    expect(spellText('لا').first.units.single.sign?.key, 'Laa');
    final w = spellText('أحمد 12');
    expect(w.last.missing, 2);
    expect(spellText('  ').isEmpty, true);
    expect(spellText('!!!').isEmpty, true);
  });

  test('classifier features are rotation invariant', () {
    final rnd = Random(3);
    final pts = List.generate(21, (_) => [rnd.nextDouble(), rnd.nextDouble(), rnd.nextDouble() * 0.1]);
    List<List<double>> rot(double a) => pts
        .map((p) => [p[0] * cos(a) - p[1] * sin(a), p[0] * sin(a) + p[1] * cos(a), p[2]])
        .toList();
    final c = SignClassifier();
    final base = c.normalize(pts);
    for (final a in [pi / 2, pi, -pi / 2, 0.7]) {
      final r = c.normalize(rot(a));
      for (var i = 0; i < 63; i++) {
        expect((r[i] - base[i]).abs() < 1e-4, true, reason: 'angle $a idx $i');
      }
    }
  });
}
