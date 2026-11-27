/// Sign-up rules, checked on the device before anything is sent. They are the
/// same rules the API enforces (stokvelx-api/src/modules/auth/schema.ts), so a
/// form that passes here is not rejected there for the same reason.
library;

import '../../../core/formatting/phone.dart';

enum SignupError {
  nameRequired,
  nameLength,
  emailRequired,
  emailInvalid,
  mobileRequired,
  mobileInvalid,
  passwordRule,
  confirmRequired,
  passwordMismatch,
}

final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
final _letter = RegExp(r'\p{L}', unicode: true);
final _digit = RegExp(r'[0-9]');

SignupError? validateFullName(String? v) {
  final t = v?.trim() ?? '';
  if (t.isEmpty) return SignupError.nameRequired;
  if (t.length < 2 || t.length > 120) return SignupError.nameLength;
  return null;
}

SignupError? validateEmail(String? v) {
  final t = v?.trim() ?? '';
  if (t.isEmpty) return SignupError.emailRequired;
  if (t.length > 254 || !_email.hasMatch(t)) return SignupError.emailInvalid;
  return null;
}

SignupError? validateMobile(String? v) {
  final t = v?.trim() ?? '';
  if (t.isEmpty) return SignupError.mobileRequired;
  return isValidSaMobile(t) ? null : SignupError.mobileInvalid;
}

/// 8–128 characters with at least one letter and one number.
bool passwordMeetsRule(String v) => v.length >= 8 && v.length <= 128 && _letter.hasMatch(v) && _digit.hasMatch(v);

SignupError? validateNewPassword(String? v) => passwordMeetsRule(v ?? '') ? null : SignupError.passwordRule;

SignupError? validateConfirmPassword(String? v, String password) {
  if (v == null || v.isEmpty) return SignupError.confirmRequired;
  return v == password ? null : SignupError.passwordMismatch;
}

enum PasswordStrength { weak, fair, strong }

/// A simple hint, not a rule: length plus the mix of character kinds.
PasswordStrength passwordStrength(String v) {
  if (!passwordMeetsRule(v)) return PasswordStrength.weak;
  var kinds = 0;
  if (RegExp('[a-z]').hasMatch(v)) kinds++;
  if (RegExp('[A-Z]').hasMatch(v)) kinds++;
  if (_digit.hasMatch(v)) kinds++;
  if (RegExp(r'[^A-Za-z0-9]').hasMatch(v)) kinds++;
  return v.length >= 12 && kinds >= 3 ? PasswordStrength.strong : PasswordStrength.fair;
}

/// Email as the API stores it.
String normaliseEmail(String v) => v.trim().toLowerCase();
