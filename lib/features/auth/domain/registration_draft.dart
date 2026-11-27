import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What the person typed on Create account, kept in memory only (never saved
/// to disk) so "Change number" can go back with every field still filled.
class RegistrationDraft {
  const RegistrationDraft({
    this.fullName = '',
    this.email = '',
    this.phoneInput = '',
    this.password = '',
    this.photoPath,
    this.acceptedTerms = false,
    this.phone,
    this.otpSentTo,
  });

  final String fullName;
  final String email;

  /// As typed, e.g. "082 456 7890".
  final String phoneInput;
  final String password;
  final String? photoPath;
  final bool acceptedTerms;

  /// E.164 number the code was sent to, once registered.
  final String? phone;

  /// Masked number from the API, e.g. +2782*****90.
  final String? otpSentTo;

  bool get awaitingCode => phone != null && otpSentTo != null;

  RegistrationDraft sentCodeTo(String phone, String masked) => RegistrationDraft(
        fullName: fullName,
        email: email,
        phoneInput: phoneInput,
        password: password,
        photoPath: photoPath,
        acceptedTerms: acceptedTerms,
        phone: phone,
        otpSentTo: masked,
      );
}

/// Null when no sign-up is in progress. Cleared once the account is verified.
final registrationDraftProvider = StateProvider<RegistrationDraft?>((ref) => null);
