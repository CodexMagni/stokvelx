/// Money is stored as integer cents everywhere to avoid floating-point errors.
library;

/// Formats rand cents as `R5,200.00`.
/// With [signed], positive values get `+` and negative values a true minus `−`.
String formatZar(int cents, {bool signed = false}) {
  final negative = cents < 0;
  final abs = cents.abs();
  final rands = abs ~/ 100;
  final rem = (abs % 100).toString().padLeft(2, '0');
  final body = 'R${_groupThousands(rands)}.$rem';
  if (negative) return '−$body';
  if (signed && cents > 0) return '+$body';
  return body;
}

/// Whole-rand short form for goals: `R250,000`.
String formatZarWhole(int cents) => 'R${_groupThousands(cents ~/ 100)}';

/// Testnet amounts are never formatted as rand: `1,240 TEST`.
String formatTest(num amount) {
  final whole = amount.truncate();
  final frac = amount - whole;
  final base = _groupThousands(whole.abs());
  final sign = amount < 0 ? '−' : '';
  if (frac == 0) return '$sign$base TEST';
  final decimals = frac.abs().toStringAsFixed(4).substring(1).replaceFirst(RegExp(r'0+$'), '');
  return '$sign$base$decimals TEST';
}

/// The privacy mask shown instead of rand amounts.
const String maskedZar = 'R •••••';

String _groupThousands(int value) {
  final s = value.toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
    buf.write(s[i]);
  }
  return buf.toString();
}

/// Middle-truncates long hashes and addresses: `0x7f3a…c91e`.
String shortenHash(String value, {int head = 6, int tail = 4}) {
  if (value.length <= head + tail + 1) return value;
  return '${value.substring(0, head)}…${value.substring(value.length - tail)}';
}
