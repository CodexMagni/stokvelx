/// South African mobile number helpers.
library;

/// Normalises input such as `082 456 7890`, `0824567890`, `27824567890` or
/// `+27 82 456 7890` to E.164 (`+27824567890`). Returns null if invalid.
String? normaliseSaMobile(String input) {
  var digits = input.replaceAll(RegExp(r'[^0-9+]'), '');
  if (digits.startsWith('+27')) {
    digits = digits.substring(3);
  } else if (digits.startsWith('0027')) {
    digits = digits.substring(4);
  } else if (digits.startsWith('27') && digits.length == 11) {
    digits = digits.substring(2);
  } else if (digits.startsWith('0')) {
    digits = digits.substring(1);
  }
  if (digits.contains('+')) return null;
  // SA mobile numbers: 9 digits after the country code, starting 6, 7 or 8.
  if (!RegExp(r'^[678][0-9]{8}$').hasMatch(digits)) return null;
  return '+27$digits';
}

bool isValidSaMobile(String input) => normaliseSaMobile(input) != null;

/// Display form: `+27 82 456 7890`.
String displaySaMobile(String e164) {
  final n = normaliseSaMobile(e164);
  if (n == null) return e164;
  final d = n.substring(3);
  return '+27 ${d.substring(0, 2)} ${d.substring(2, 5)} ${d.substring(5)}';
}
