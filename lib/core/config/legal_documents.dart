/// Terms of Use and Privacy Policy shown at sign-up.
///
/// PLACEHOLDERS until the real pages exist and have been reviewed by a lawyer
/// (docs/LEGAL_REVIEW.md). Override per build without code changes:
///   --dart-define=TERMS_URL=https://… --dart-define=TERMS_VERSION=2027-01
/// The version a person accepted is stored with their account (user_consents),
/// so change it whenever the document's wording changes.
abstract final class LegalDocuments {
  static const termsUrl = String.fromEnvironment('TERMS_URL', defaultValue: 'https://stokvelx.co.za/terms');
  static const privacyUrl = String.fromEnvironment('PRIVACY_URL', defaultValue: 'https://stokvelx.co.za/privacy');
  static const termsVersion = String.fromEnvironment('TERMS_VERSION', defaultValue: 'terms-2026-11-draft');
  static const privacyVersion = String.fromEnvironment('PRIVACY_VERSION', defaultValue: 'privacy-2026-11-draft');
}
