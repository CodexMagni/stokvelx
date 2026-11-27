import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/config/legal_documents.dart';
import '../../../core/formatting/phone.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/router/app_router.dart';
import '../../../core/state/session_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/async_states.dart';
import '../../../core/widgets/sx_avatar.dart';
import '../../../core/widgets/sx_button.dart';
import '../../../core/widgets/sx_icons.dart';
import '../../../core/widgets/sx_notice_banner.dart';
import '../../../core/widgets/sx_pill.dart';
import '../../../core/widgets/sx_screen.dart';
import '../../../core/widgets/sx_text_field.dart';
import '../../../core/widgets/sx_top_bar.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/labels.dart';
import '../domain/auth_repository.dart';
import '../domain/registration_draft.dart';
import '../domain/validators.dart';

/// Lets tests replace the camera/gallery picker.
typedef PhotoPicker = Future<XFile?> Function(ImageSource source);

final photoPickerProvider = Provider<PhotoPicker>((ref) {
  final picker = ImagePicker();
  // Downscaled and compressed on the phone: smaller uploads on mobile data.
  return (source) => picker.pickImage(source: source, maxWidth: 1080, maxHeight: 1080, imageQuality: 85);
});

const maxPhotoBytes = 2 * 1024 * 1024;

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  late final RegistrationDraft _initial = ref.read(registrationDraftProvider) ?? const RegistrationDraft();
  late final _name = TextEditingController(text: _initial.fullName);
  late final _email = TextEditingController(text: _initial.email);
  late final _phone = TextEditingController(text: _initial.phoneInput);
  late final _password = TextEditingController(text: _initial.password);
  late final _confirm = TextEditingController(text: _initial.password);
  late String? _photoPath = _initial.photoPath;
  late bool _acceptedTerms = _initial.acceptedTerms;
  bool _termsError = false;
  bool _busy = false;
  String? _error;
  String? _photoError;
  String? _conflictCode; // phoneTaken / emailTaken
  final _serverFieldErrors = <String, String>{};

  @override
  void initState() {
    super.initState();
    _password.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    for (final c in [_name, _email, _phone, _password, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  String _message(SignupError e) {
    final l = context.l10n;
    return switch (e) {
      SignupError.nameRequired => l.validationNameRequired,
      SignupError.nameLength => l.validationNameLength,
      SignupError.emailRequired => l.validationEmailRequired,
      SignupError.emailInvalid => l.validationEmailInvalid,
      SignupError.mobileRequired => l.validationMobileRequired,
      SignupError.mobileInvalid => l.validationMobileInvalid,
      SignupError.passwordRule => l.validationPasswordRule,
      SignupError.confirmRequired => l.validationConfirmRequired,
      SignupError.passwordMismatch => l.validationPasswordMismatch,
    };
  }

  /// Device rule first; a message from the server for this field second.
  String? Function(String?) _check(String field, SignupError? Function(String?) rule) =>
      (v) => switch (rule(v)) { final e? => _message(e), null => _serverFieldErrors[field] };

  RegistrationDraft _draft() => RegistrationDraft(
        fullName: _name.text.trim(),
        email: normaliseEmail(_email.text),
        phoneInput: _phone.text,
        password: _password.text,
        photoPath: _photoPath,
        acceptedTerms: _acceptedTerms,
      );

  Future<void> _submit() async {
    if (_busy) return; // a second tap while the first request runs does nothing
    final l = context.l10n;
    _serverFieldErrors.clear();
    final formOk = _form.currentState!.validate();
    setState(() {
      _termsError = !_acceptedTerms;
      _error = null;
      _conflictCode = null;
    });
    if (!formOk || !_acceptedTerms) return;

    final draft = _draft();
    final phone = normaliseSaMobile(draft.phoneInput)!;
    setState(() => _busy = true);
    try {
      final result = await ref.read(sessionControllerProvider).register(RegistrationRequest(
            fullName: draft.fullName,
            email: draft.email,
            phone: phone,
            password: draft.password,
            acceptedTermsVersion: LegalDocuments.termsVersion,
            acceptedPrivacyVersion: LegalDocuments.privacyVersion,
          ));
      ref.read(registrationDraftProvider.notifier).state = draft.sentCodeTo(phone, result.otpSentTo);
      if (mounted) context.go(Routes.verifyPhone);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        switch (e.kind) {
          case ApiErrorKind.conflict:
            _conflictCode = e.code == 'emailTaken' ? 'emailTaken' : 'phoneTaken';
          case ApiErrorKind.validation when e.field != null && _fieldKeys.contains(e.field):
            _serverFieldErrors[e.field!] = e.message ?? l.errorValidation;
          default:
            _error = l.errorMessage(e);
        }
      });
      if (_serverFieldErrors.isNotEmpty) _form.currentState!.validate();
    } catch (e) {
      if (mounted) setState(() => _error = l.errorMessage(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  static const _fieldKeys = {'fullName', 'email', 'phone', 'password'};

  Future<void> _pickPhoto() async {
    final l = context.l10n;
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(leading: const Icon(SxIcons.person), title: Text(l.takePhoto), onTap: () => Navigator.pop(ctx, ImageSource.camera)),
            ListTile(leading: const Icon(SxIcons.upload), title: Text(l.chooseFromGallery), onTap: () => Navigator.pop(ctx, ImageSource.gallery)),
          ],
        ),
      ),
    );
    if (source == null) return;
    final file = await ref.read(photoPickerProvider)(source);
    if (file == null || !mounted) return;
    // Quick checks on the phone; the server checks the real file content again.
    final name = file.name.toLowerCase();
    final okType = name.endsWith('.jpg') || name.endsWith('.jpeg') || name.endsWith('.png') || name.endsWith('.webp');
    final size = await file.length();
    setState(() {
      if (!okType) {
        _photoError = l.photoWrongType;
      } else if (size > maxPhotoBytes) {
        _photoError = l.photoTooLarge;
      } else {
        _photoError = null;
        _photoPath = file.path;
      }
    });
  }

  Future<void> _open(String url) async {
    final ok = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication).catchError((Object _) => false);
    if (!ok && mounted) showSxSnack(context, context.l10n.couldNotOpenLink);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final strength = passwordStrength(_password.text);
    return Form(
      key: _form,
      child: AutofillGroup(
        child: SxScreen(
          children: [
            SxTopBar(
              backLabel: l.back,
              onBack: () => context.canPop() ? context.pop() : context.go(Routes.welcome),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(header: true, child: Text(l.registerTitle, style: AppText.headline(28))),
                const SizedBox(height: 8),
                Text(l.registerSubtitle, style: AppText.body),
              ],
            ),
            _PhotoPicker(
              path: _photoPath,
              name: _name.text,
              error: _photoError,
              onPick: _busy ? null : _pickPhoto,
              onRemove: _busy ? null : () => setState(() => _photoPath = null),
            ),
            SxTextField(
              key: const ValueKey('fullName'),
              label: l.fullLegalName,
              controller: _name,
              icon: SxIcons.user,
              hint: l.fullNameHint,
              keyboardType: TextInputType.name,
              autofillHints: const [AutofillHints.name],
              textInputAction: TextInputAction.next,
              inputFormatters: [LengthLimitingTextInputFormatter(120)],
              validator: _check('fullName', validateFullName),
            ),
            SxTextField(
              key: const ValueKey('email'),
              label: l.email,
              controller: _email,
              icon: SxIcons.mail,
              placeholder: 'name@example.co.za',
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              textInputAction: TextInputAction.next,
              validator: _check('email', validateEmail),
            ),
            SxTextField(
              key: const ValueKey('phone'),
              label: l.saMobileNumber,
              controller: _phone,
              prefix: '+27',
              placeholder: '82 456 7890',
              hint: l.mobileSignupHint,
              keyboardType: TextInputType.phone,
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9 +]')), LengthLimitingTextInputFormatter(16)],
              autofillHints: const [AutofillHints.telephoneNumber],
              textInputAction: TextInputAction.next,
              validator: _check('phone', validateMobile),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SxTextField(
                  key: const ValueKey('password'),
                  label: l.password,
                  controller: _password,
                  icon: SxIcons.lock,
                  obscure: true,
                  hint: l.validationPasswordRule,
                  showObscureToggleLabel: l.showPassword,
                  hideObscureToggleLabel: l.hidePassword,
                  autofillHints: const [AutofillHints.newPassword],
                  textInputAction: TextInputAction.next,
                  inputFormatters: [LengthLimitingTextInputFormatter(128)],
                  validator: _check('password', validateNewPassword),
                ),
                if (_password.text.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.sm),
                  _StrengthHint(strength: strength),
                ],
              ],
            ),
            SxTextField(
              key: const ValueKey('confirm'),
              label: l.confirmPassword,
              controller: _confirm,
              icon: SxIcons.lock,
              obscure: true,
              showObscureToggleLabel: l.showPassword,
              hideObscureToggleLabel: l.hidePassword,
              autofillHints: const [AutofillHints.newPassword],
              textInputAction: TextInputAction.done,
              validator: (v) => switch (validateConfirmPassword(v, _password.text)) { final e? => _message(e), null => null },
            ),
            _TermsBox(
              accepted: _acceptedTerms,
              showError: _termsError,
              onChanged: (v) => setState(() {
                _acceptedTerms = v;
                if (v) _termsError = false;
              }),
              onReadTerms: () => _open(LegalDocuments.termsUrl),
              onReadPrivacy: () => _open(LegalDocuments.privacyUrl),
            ),
            if (_conflictCode != null)
              _ConflictNotice(
                message: _conflictCode == 'emailTaken' ? l.emailTaken : l.phoneTaken,
                onLogIn: () => context.go(Routes.login),
                onForgot: () => context.go(Routes.login),
              ),
            if (_error != null) SxNoticeBanner(message: _error!, tone: SxTone.danger, icon: SxIcons.warning),
            SxButton(key: const ValueKey('createAccountButton'), label: l.createAccountAction, isLoading: _busy, onPressed: _submit),
            Center(
              child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(l.alreadyHaveAccount, style: AppText.bodySmall.copyWith(color: AppColors.muted)),
                  SxLinkButton(label: l.logIn, color: AppColors.lime, onPressed: () => context.go(Routes.login)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PhotoPicker extends StatelessWidget {
  const _PhotoPicker({required this.path, required this.name, required this.error, required this.onPick, required this.onRemove});

  final String? path;
  final String name;
  final String? error;
  final VoidCallback? onPick;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final photo = path;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.profilePhotoOptional, style: AppText.label),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Semantics(
              image: true,
              label: l.profilePhotoOptional,
              child: ClipOval(
                child: SizedBox.square(
                  dimension: 72,
                  child: photo != null
                      ? Image.file(File(photo), fit: BoxFit.cover, errorBuilder: (_, __, ___) => SxAvatar(name: name.isEmpty ? '?' : name, size: 72))
                      : SxAvatar(name: name.trim().isEmpty ? '?' : name, size: 72),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.lg),
            Expanded(
              child: Wrap(
                spacing: 4,
                children: [
                  SxLinkButton(label: photo == null ? l.addPhoto : l.changePhoto, icon: SxIcons.upload, onPressed: onPick),
                  if (photo != null) SxLinkButton(label: l.removePhoto, icon: SxIcons.close, color: AppColors.rose, onPressed: onRemove),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(error ?? l.profilePhotoHint, style: AppText.small.copyWith(color: error != null ? AppColors.rose : null)),
      ],
    );
  }
}

class _StrengthHint extends StatelessWidget {
  const _StrengthHint({required this.strength});

  final PasswordStrength strength;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final (label, color, filled) = switch (strength) {
      PasswordStrength.weak => (l.passwordStrengthWeak, AppColors.rose, 1),
      PasswordStrength.fair => (l.passwordStrengthFair, AppColors.amber, 2),
      PasswordStrength.strong => (l.passwordStrengthStrong, AppColors.lime, 3),
    };
    return Semantics(
      label: label,
      child: Row(
        children: [
          for (var i = 0; i < 3; i++) ...[
            if (i > 0) const SizedBox(width: 6),
            Expanded(
              child: Container(height: 4, decoration: BoxDecoration(color: i < filled ? color : AppColors.line, borderRadius: BorderRadius.circular(2))),
            ),
          ],
          const SizedBox(width: 10),
          ExcludeSemantics(child: Text(label, style: AppText.small.copyWith(color: color))),
        ],
      ),
    );
  }
}

class _TermsBox extends StatelessWidget {
  const _TermsBox({
    required this.accepted,
    required this.showError,
    required this.onChanged,
    required this.onReadTerms,
    required this.onReadPrivacy,
  });

  final bool accepted;
  final bool showError;
  final ValueChanged<bool> onChanged;
  final VoidCallback onReadTerms;
  final VoidCallback onReadPrivacy;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          key: const ValueKey('termsBox'),
          onTap: () => onChanged(!accepted),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.minTouch),
            child: Row(
              children: [
                Checkbox(value: accepted, onChanged: (v) => onChanged(v ?? false), isError: showError),
                Expanded(child: Text(l.acceptTerms, style: AppText.label.copyWith(fontWeight: FontWeight.w400))),
              ],
            ),
          ),
        ),
        Wrap(
          children: [
            SxLinkButton(label: l.readTerms, icon: SxIcons.external, onPressed: onReadTerms),
            SxLinkButton(label: l.readPrivacy, icon: SxIcons.external, onPressed: onReadPrivacy),
          ],
        ),
        if (showError) Text(l.validationTermsRequired, style: AppText.small.copyWith(color: AppColors.rose)),
      ],
    );
  }
}

class _ConflictNotice extends StatelessWidget {
  const _ConflictNotice({required this.message, required this.onLogIn, required this.onForgot});

  final String message;
  final VoidCallback onLogIn;
  final VoidCallback onForgot;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SxNoticeBanner(message: message, tone: SxTone.warning, icon: SxIcons.warning),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(child: SxButton(key: const ValueKey('conflictLogIn'), label: l.logIn, variant: SxButtonVariant.ghost, onPressed: onLogIn)),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: SxButton(key: const ValueKey('conflictForgot'), label: l.forgotPassword, variant: SxButtonVariant.ghost, onPressed: onForgot)),
          ],
        ),
      ],
    );
  }
}
