import 'package:flutter_test/flutter_test.dart';
import 'package:stokvelx/core/formatting/money.dart';

void main() {
  group('formatZar', () {
    test('formats with comma thousands and two decimals', () {
      expect(formatZar(520000), 'R5,200.00');
      expect(formatZar(18425000), 'R184,250.00');
      expect(formatZar(0), 'R0.00');
      expect(formatZar(5), 'R0.05');
      expect(formatZar(123456789), 'R1,234,567.89');
    });

    test('money out uses a true minus sign', () {
      expect(formatZar(-900000), '−R9,000.00');
    });

    test('signed adds a plus to money in only', () {
      expect(formatZar(50000, signed: true), '+R500.00');
      expect(formatZar(-1250, signed: true), '−R12.50');
      expect(formatZar(0, signed: true), 'R0.00');
    });

    test('whole-rand form for goals', () {
      expect(formatZarWhole(25000000), 'R250,000');
    });
  });

  group('formatTest', () {
    test('is never formatted as rand', () {
      expect(formatTest(1240), '1,240 TEST');
      expect(formatTest(500), '500 TEST');
      expect(formatTest(0.5), '0.5 TEST');
      expect(formatTest(1240).contains('R'), isFalse);
    });
  });

  test('shortenHash keeps head and tail', () {
    expect(shortenHash('0x7f3a9b2c4d5e6f708192a3b4c5d6e7f8091a2b3c4d5e6f7a8b9c0d1e2f3ac91e'), '0x7f3a…c91e');
    expect(shortenHash('0x1234'), '0x1234');
  });
}
