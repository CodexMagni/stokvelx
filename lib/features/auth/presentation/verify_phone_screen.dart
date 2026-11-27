import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/router/app_router.dart';
import '../../../core/state/session_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/async_states.dart';
import '../../../core/widgets/brand.dart';
import '../../../core/widgets/sx_button.dart';
import '../../../core/widgets/sx_code_input.dart';
import '../../../core/widgets/sx_icons.dart';
import '../../../core/widgets/sx_notice_banner.dart';
import '../../../core/widgets/sx_pill.dart';
import '../../../core/widgets/sx_screen.dart';
import '../../../core/widgets/sx_top_bar.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/labels.dart';
import '../domain/auth_repository.dart';
import '../domain/registration_draft.dart';

const codeLength = 6;
const resendWaitSeconds = 60;

class VerifyPhoneScreen extends ConsumerStatefulWidget {
  const VerifyPhoneScreen({super.key});

  @override
  ConsumerState<VerifyPhoneScreen> createState() => _VerifyPhoneScreenState();
}

class _VerifyPhoneScreenState extends ConsumerState<VerifyPhoneScreen> {
  final _code = TextEditingController();
  final _focus = FocusNode();
  Timer? _timer;
  int _secondsLeft = resendWaitSeconds;
  bool _verifying = false;
  bool _resending = false;
  String? _error;
  String? _info;

  /// Set when the account is verified but the photo did not upload.
  Session? _verifiedWithoutPhoto;

  @override
  void initState() {
    super.initState();
    _code.addListener(_onCodeChanged);
    _startCountdown();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _code.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _startCountdown() {
    _timer?.cancel();
    setState(() => _secondsLeft = resendWaitSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return t.cancel();
      setState(() => _secondsLeft--);
      if (_secondsLeft <= 0) t.cancel();
    });
  }

  void _onCodeChanged() {
    if (_error != null && _code.text.isNotEmpty) setState(() => _error = null);
    // Auto-submit as soon as all six digits are in (typed, pasted or autofilled).
    if (_code.text.length == codeLength && !_verifying) _verify();
  }

  Future<void> _verify() async {
    final draft = ref.read(registrationDraftProvider);
    if (draft?.phone == null) return;
    final l = context.l10n;
    final controller = ref.read(sessionControllerProvider);
    setState(() {
      _verifying = true;
      _error = null;
      _info = null;
    });
    try {
      var session = await controller.verifyPhone(phone: draft!.phone!, code: _code.text);
      if (draft.photoPath != null) {
        try {
          session = session.copyWith(user: await controller.uploadPhoto(draft.photoPath!));
        } catch (_) {
          // The account is real and verified; only the photo failed. Say so.
          if (mounted) {
            setState(() {
              _verifying = false;
              _verifiedWithoutPhoto = session;
            });
          }
          return;
        }
      }
      _finish(session);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _verifying = false;
        _error = switch (e.code) {
          'codeWrong' when e.attemptsLeft != null => l.codeWrongAttempts(e.attemptsLeft!),
          'codeWrong' => l.codeWrong,
          'codeLocked' => l.codeLocked,
          'codeExpired' => l.codeExpired,
          _ => l.errorMessage(e),
        };
        _code.clear();
      });
      _focus.requestFocus();
    } catch (e) {
      if (mounted) {
        setState(() {
          _verifying = false;
          _error = l.errorMessage(e);
        });
      }
    }
  }

  void _finish(Session session) {
    ref.read(registrationDraftProvider.notifier).state = null;
    // The router sees the signed-in session and opens Home.
    ref.read(sessionControllerProvider).adopt(session);
  }

  Future<void> _resend() async {
    final draft = ref.read(registrationDraftProvider);
    if (draft?.phone == null || _resending || _secondsLeft > 0) return;
    final l = context.l10n;
    setState(() {
      _resending = true;
      _error = null;
      _info = null;
    });
    try {
      await ref.read(sessionControllerProvider).resendCode(draft!.phone!);
      if (!mounted) return;
      setState(() => _info = l.codeResent);
      _code.clear();
      _startCountdown();
    } catch (e) {
      if (mounted) setState(() => _error = l.errorMessage(e));
    } finally {
      if (mounted) setState(() => _resending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final draft = ref.watch(registrationDraftProvider);
    final masked = draft?.otpSentTo ?? '';
    final pending = _verifiedWithoutPhoto;
    return SxScreen(
      children: [
        SxTopBar(backLabel: l.back, onBack: () => context.go(Routes.register)),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SxMark(size: 44),
            const SizedBox(height: 18),
            Semantics(header: true, child: Text(l.verifyTitle, style: AppText.headline(28))),
            const SizedBox(height: 8),
            Text(l.verifySentTo(masked), style: AppText.body),
            SxLinkButton(key: const ValueKey('changeNumber'), label: l.changeNumber, color: AppColors.lime, onPressed: () => context.go(Routes.register)),
          ],
        ),
        if (pending != null) ...[
          SxNoticeBanner(message: l.photoUploadFailed, tone: SxTone.warning, icon: SxIcons.warning),
          SxButton(label: l.continueToHome, onPressed: () => _finish(pending)),
        ] else ...[
          SxCodeInput(
            length: codeLength,
            controller: _code,
            focusNode: _focus,
            enabled: !_verifying,
            hasError: _error != null,
            semanticLabel: l.otpCodeLabel,
          ),
          if (_verifying)
            Row(children: [
              const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
              const SizedBox(width: 10),
              Text(l.checkingCode, style: AppText.caption),
            ]),
          if (_error != null) SxNoticeBanner(message: _error!, tone: SxTone.danger, icon: SxIcons.warning),
          if (_info != null) SxNoticeBanner(message: _info!, tone: SxTone.success, icon: SxIcons.check),
          Center(
            child: _secondsLeft > 0
                ? Text(key: const ValueKey('resendCountdown'), l.resendIn(_secondsLeft), style: AppText.bodySmall.copyWith(color: AppColors.muted))
                : SxLinkButton(key: const ValueKey('resendCode'), label: l.resendCode, icon: SxIcons.retry, onPressed: _resending ? null : _resend),
          ),
        ],
      ],
    );
  }
}

/// Opens Verify for someone who registered earlier but never verified
/// (from Login). Sends a fresh code first; if the last one was sent less than a
/// minute ago the API says so, and the existing code still works.
Future<void> openVerifyFor(BuildContext context, WidgetRef ref, {required String phone, required String masked}) async {
  try {
    await ref.read(sessionControllerProvider).resendCode(phone);
  } on ApiException catch (e) {
    if (e.kind != ApiErrorKind.tooManyRequests) {
      if (context.mounted) showSxSnack(context, context.l10n.errorMessage(e), error: true);
      return;
    }
  }
  ref.read(registrationDraftProvider.notifier).state = RegistrationDraft(phone: phone, otpSentTo: masked, phoneInput: phone);
  if (context.mounted) context.go(Routes.verifyPhone);
}
