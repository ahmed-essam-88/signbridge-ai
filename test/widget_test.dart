import 'package:flutter_test/flutter_test.dart';
import 'package:signbridge_ai/data/content.dart';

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
}
