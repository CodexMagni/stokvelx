import 'package:flutter_test/flutter_test.dart';
import 'package:stokvelx/core/formatting/phone.dart';

void main() {
  group('normaliseSaMobile', () {
    test('accepts common South African formats', () {
      expect(normaliseSaMobile('082 456 7890'), '+27824567890');
      expect(normaliseSaMobile('0824567890'), '+27824567890');
      expect(normaliseSaMobile('+27 82 456 7890'), '+27824567890');
      expect(normaliseSaMobile('27824567890'), '+27824567890');
      expect(normaliseSaMobile('0027824567890'), '+27824567890');
      expect(normaliseSaMobile('82 456 7890'), '+27824567890');
      expect(normaliseSaMobile('061 234 5678'), '+27612345678');
      expect(normaliseSaMobile('071-234-5678'), '+27712345678');
    });

    test('rejects landlines, short numbers and other countries', () {
      expect(normaliseSaMobile('011 234 5678'), isNull); // Johannesburg landline
      expect(normaliseSaMobile('021 123 4567'), isNull); // Cape Town landline
      expect(normaliseSaMobile('082 456 789'), isNull);
      expect(normaliseSaMobile('082 456 78901'), isNull);
      expect(normaliseSaMobile('+44 7700 900123'), isNull);
      expect(normaliseSaMobile(''), isNull);
      expect(normaliseSaMobile('08245+67890'), isNull);
    });
  });

  test('displaySaMobile groups digits', () {
    expect(displaySaMobile('+27824567890'), '+27 82 456 7890');
  });
}
