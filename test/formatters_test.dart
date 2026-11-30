import 'package:flutter_test/flutter_test.dart';
import 'package:qmath/utils/formatters.dart';

void main() {
  group('formatAnswer', () {
    test('usa vírgula decimal e remove zero de inteiros', () {
      expect(formatAnswer(12), '12');
      expect(formatAnswer(12.5), '12,5');
      expect(formatAnswer(12, forceDecimal: true), '12,0');
    });
  });

  test('formatNumber separa milhares', () {
    expect(formatNumber(0), '0');
    expect(formatNumber(999), '999');
    expect(formatNumber(1000), '1.000');
    expect(formatNumber(1234567), '1.234.567');
  });
}
