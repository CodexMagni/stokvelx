import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/formatting/phone.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/services/biometrics.dart';
import '../../../core/state/session_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/async_states.dart';
import '../../../core/widgets/brand.dart';
import '../../../core/widgets/sx_button.dart';
import '../../../core/widgets/sx_card.dart';
import '../../../core/widgets/sx_icons.dart';
import '../../../core/widgets/sx_notice_banner.dart';
import '../../../core/widgets/sx_pill.dart';
import '../../../core/widgets/sx_screen.dart';
import '../../../core/widgets/sx_segmented_tabs.dart';
import '../../../core/widgets/sx_text_field.dart';
import '../../../core/widgets/sx_top_bar.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/labels.dart';
import '../../../core/router/app_router.dart';
import '../domain/auth_repository.dart';
import 'verify_phone_screen.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _identifier = TextEditingController();
  final _password = TextEditingController();
  LoginMethod _method = LoginMethod.mobile;
  bool _remember = true;
  bool _busy = false;
  String? _error;

  /// Set when the API says this account still needs its number verified.
  ({String phone, String masked})? _unverified;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (ref.read(sessionControllerProvider).consumeExpiredNotice()) {
        setState(() => _error = context.l10n.errorSessionExpired);
      }
    });
  }

  @override
  void dispose() {
    _identifier.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l = context.l10n;
    if (!_form.currentState!.validate() || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
      _unverified = null;
    });
    final id = _method == LoginMethod.mobile ? normaliseSaMobile(_identifier.text)! : _identifier.text.trim();
    try {
      await ref.read(sessionControllerProvider).login(method: _method, identifier: id, password: _password.text);
      await _offerBiometrics();
      // The router redirect takes the member to Home.
    } catch (e) {
      if (!mounted) return;
      setState(() {
        if (e is ApiException && e.code == 'phoneNotVerified') {
          // Only for mobile login do we know the full number to send a new code to.
          _error = _method == LoginMethod.mobile ? l.verifyNumberFirst : '${l.verifyNumberFirst} ${l.verifyUseMobile}';
          if (_method == LoginMethod.mobile) _unverified = (phone: id, masked: e.maskedPhone ?? id);
        } else {
          _error = (e is ApiException && e.kind == ApiErrorKind.unauthorized) ? l.loginWrongCredentials : l.errorMessage(e);
        }
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _offerBiometrics() async {
    final bio = ref.read(biometricServiceProvider);
    if (!_remember || !await bio.isAvailable() || await bio.isEnabled()) return;
    await bio.setEnabled(true);
    ref.invalidate(biometricLoginAvailableProvider);
  }

  Future<void> _biometricLogin() async {
    final l = context.l10n;
    final bio = ref.read(biometricServiceProvider);
    if (!await bio.authenticate(l.biometricReason)) return;
    final session = ref.read(sessionControllerProvider);
    await session.restore();
    if (session.phase != SessionPhase.signedIn && mounted) {
      await bio.setEnabled(false);
      ref.invalidate(biometricLoginAvailableProvider);
      setState(() => _error = l.biometricNeedsPassword);
    }
  }

  String? _validateIdentifier(String? v) {
    final l = context.l10n;
    final value = v?.trim() ?? '';
    if (value.isEmpty) return _method == LoginMethod.mobile ? l.validationMobileRequired : l.validationEmailRequired;
    if (_method == LoginMethod.mobile && !isValidSaMobile(value)) return l.validationMobileInvalid;
    if (_method == LoginMethod.email && !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value)) return l.validationEmailInvalid;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final showBiometric = ref.watch(biometricLoginAvailableProvider).valueOrNull ?? false;
    return Form(
      key: _form,
      child: AutofillGroup(
        child: SxScreen(
          children: [
            SxTopBar(backLabel: l.back, onBack: () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go('/welcome');
                }
              }),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SxMark(size: 44),
                const SizedBox(height: 18),
                Semantics(header: true, child: Text(l.loginTitle, style: AppText.headline(28))),
                const SizedBox(height: 8),
                Text(l.loginSubtitle, style: AppText.body),
              ],
            ),
            SxSegmentedTabs<LoginMethod>(
              options: LoginMethod.values,
              selected: _method,
              selectedColor: AppColors.surface2,
              semanticLabel: l.loginWith,
              labelOf: (m) => m == LoginMethod.mobile ? l.mobileNumber : l.email,
              onChanged: (m) => setState(() {
                _method = m;
                _identifier.clear();
                _error = null;
              }),
            ),
            if (_method == LoginMethod.mobile)
              SxTextField(
                key: const ValueKey('mobile'),
                label: l.saMobileNumber,
                controller: _identifier,
                prefix: '+27',
                placeholder: '82 456 7890',
                hint: l.otpHint,
                keyboardType: TextInputType.phone,
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9 +]')), LengthLimitingTextInputFormatter(16)],
                autofillHints: const [AutofillHints.telephoneNumber],
                textInputAction: TextInputAction.next,
                validator: _validateIdentifier,
              )
            else
              SxTextField(
                key: const ValueKey('email'),
                label: l.email,
                controller: _identifier,
                icon: SxIcons.mail,
                placeholder: 'name@example.co.za',
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                textInputAction: TextInputAction.next,
                validator: _validateIdentifier,
              ),
            Column(
              children: [
                SxTextField(
                  label: l.password,
                  controller: _password,
                  icon: SxIcons.lock,
                  obscure: true,
                  showObscureToggleLabel: l.showPassword,
                  hideObscureToggleLabel: l.hidePassword,
                  autofillHints: const [AutofillHints.password],
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _submit(),
                  validator: (v) => (v == null || v.isEmpty) ? l.validationPasswordRequired : null,
                ),
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () => setState(() => _remember = !_remember),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: AppSizes.minTouch),
                          child: Row(
                            children: [
                              Checkbox(value: _remember, onChanged: (v) => setState(() => _remember = v ?? false)),
                              Flexible(child: Text(l.rememberDevice, style: AppText.label.copyWith(fontWeight: FontWeight.w400))),
                            ],
                          ),
                        ),
                      ),
                    ),
                    SxLinkButton(label: l.forgotPassword, onPressed: () => showSxSnack(context, l.forgotPasswordComingNext)),
                  ],
                ),
              ],
            ),
            if (_error != null) SxNoticeBanner(message: _error!, tone: SxTone.danger, icon: SxIcons.warning),
            if (_unverified case final u?)
              SxButton(
                key: const ValueKey('verifyNow'),
                label: l.verifyNow,
                variant: SxButtonVariant.ghost,
                onPressed: () => openVerifyFor(context, ref, phone: u.phone, masked: u.masked),
              ),
            SxButton(label: l.logIn, isLoading: _busy, onPressed: _submit),
            if (showBiometric)
              SxLinkCard(
                icon: SxIcons.fingerprint,
                title: l.useFingerprint,
                subtitle: l.fingerprintSubtitle,
                onTap: _biometricLogin,
              ),
            Center(
              child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(l.newToStokvelX, style: AppText.bodySmall.copyWith(color: AppColors.muted)),
                  SxLinkButton(label: l.createAccount, color: AppColors.lime, onPressed: () => context.push(Routes.register)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
