import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stokvelx/core/di/providers.dart';
import 'package:stokvelx/core/network/api_exception.dart';
import 'package:stokvelx/core/state/session_controller.dart';
import 'package:stokvelx/features/auth/domain/auth_repository.dart';
import 'package:stokvelx/features/auth/domain/registration_draft.dart';
import 'package:stokvelx/features/auth/domain/validators.dart';
import 'package:stokvelx/features/auth/presentation/login_screen.dart';
import 'package:stokvelx/features/auth/presentation/register_screen.dart';
import 'package:stokvelx/features/auth/presentation/verify_phone_screen.dart';
import 'package:stokvelx/shared/domain/models.dart';

import '../helpers.dart';

/// Controllable fake: each test decides what the "API" answers.
class _FakeAuth implements AuthRepository {
  final registered = <RegistrationRequest>[];
  final verified = <String>[];
  final resent = <String>[];
  Completer<RegistrationResult>? registerGate;
  Object? registerError;
  Object? loginError;
  int attemptsLeft = 5;

  @override
  Future<RegistrationResult> register(RegistrationRequest r) async {
    registered.add(r);
    if (registerError != null) throw registerError!;
    return (registerGate ??= Completer()).future;
  }

  @override
  Future<Session> verifyPhone({required String phone, required String code}) async {
    verified.add(code);
    if (code != '123456') {
      attemptsLeft--;
      throw ApiException(ApiErrorKind.validation, statusCode: 422, code: 'codeWrong', attemptsLeft: attemptsLeft);
    }
    return Session(
      token: 't',
      refreshToken: 'r',
      expiresAt: DateTime.now().add(const Duration(hours: 1)),
      user: UserProfile(id: 'u1', fullName: 'Ayanda Khumalo', phone: phone, idVerified: false),
    );
  }

  @override
  Future<void> resendCode(String phone) async => resent.add(phone);

  @override
  Future<UserProfile> uploadPhoto(String filePath) => throw UnimplementedError();

  @override
  Future<Session> login({required LoginMethod method, required String identifier, required String password}) async =>
      throw loginError ?? const ApiException(ApiErrorKind.unauthorized);

  @override
  Future<void> logout() async {}

  @override
  Future<Session?> restoreSession() async => null;
}

Future<_FakeAuth> _pumpRegister(WidgetTester tester) async {
  final auth = _FakeAuth();
  await pumpSx(tester, const RegisterScreen(), overrides: [authRepositoryProvider.overrideWithValue(auth)]);
  await tester.pumpAndSettle();
  return auth;
}

Future<void> _type(WidgetTester tester, String key, String text) async {
  await tester.enterText(find.descendant(of: find.byKey(ValueKey(key)), matching: find.byType(TextField)), text);
}

Future<void> _fillValid(WidgetTester tester, {bool terms = true}) async {
  await _type(tester, 'fullName', 'Ayanda Khumalo');
  await _type(tester, 'email', 'Ayanda@Example.co.za ');
  await _type(tester, 'phone', '073 000 0001');
  await _type(tester, 'password', 'Sizwe2026!');
  await _type(tester, 'confirm', 'Sizwe2026!');
  if (terms) {
    await tester.ensureVisible(find.byKey(const ValueKey('termsBox')));
    await tester.tap(find.byKey(const ValueKey('termsBox')));
  }
  await tester.pump();
}

Future<void> _tapCreate(WidgetTester tester) async {
  final button = find.byKey(const ValueKey('createAccountButton'));
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pump();
}

void main() {
  group('validators (same rules as the API)', () {
    test('password needs 8–128 characters with a letter and a number', () {
      expect(passwordMeetsRule('Phathutshedzo@23'), isTrue);
      expect(passwordMeetsRule('Sizwe2026!'), isTrue);
      expect(passwordMeetsRule('abcdefgh'), isFalse);
      expect(passwordMeetsRule('12345678'), isFalse);
      expect(passwordMeetsRule('Ab1'), isFalse);
      expect(passwordMeetsRule('a1${'x' * 127}'), isFalse);
    });

    test('email is saved trimmed and lower-case', () {
      expect(normaliseEmail('  Ayanda@Example.CO.ZA '), 'ayanda@example.co.za');
    });
  });

  group('Create account screen', () {
    testWidgets('an empty form shows a message for every field and sends nothing', (tester) async {
      final auth = await _pumpRegister(tester);
      await _tapCreate(tester);
      await tester.pumpAndSettle();
      expect(find.text('Enter your full legal name.'), findsOneWidget);
      expect(find.text('Enter your email address.'), findsOneWidget);
      expect(find.text('Enter your mobile number.'), findsOneWidget);
      // The rule is shown as the hint and again as the error.
      expect(find.text('Use 8 to 128 characters with at least one letter and one number.'), findsNWidgets(2));
      expect(find.text('Type your password again.'), findsOneWidget);
      expect(find.text('Accept the Terms of Use and the Privacy Policy to continue.'), findsOneWidget);
      expect(auth.registered, isEmpty);
    });

    testWidgets('invalid values get specific messages', (tester) async {
      final auth = await _pumpRegister(tester);
      await _type(tester, 'fullName', 'A');
      await _type(tester, 'email', 'not-an-email');
      await _type(tester, 'phone', '012 345 6789');
      await _type(tester, 'password', 'onlyletters');
      await _type(tester, 'confirm', 'different1');
      await _tapCreate(tester);
      await tester.pumpAndSettle();
      expect(find.text('Use 2 to 120 characters.'), findsOneWidget);
      expect(find.text('Enter a valid email address.'), findsOneWidget);
      expect(find.text('Enter a valid South African mobile number, e.g. 082 456 7890.'), findsOneWidget);
      expect(find.text('The passwords do not match.'), findsOneWidget);
      expect(auth.registered, isEmpty);
    });

    testWidgets('the terms box is required', (tester) async {
      final auth = await _pumpRegister(tester);
      await _fillValid(tester, terms: false);
      await _tapCreate(tester);
      await tester.pumpAndSettle();
      expect(find.text('Accept the Terms of Use and the Privacy Policy to continue.'), findsOneWidget);
      expect(auth.registered, isEmpty);
    });

    testWidgets('a double tap sends one request, with normalised details and consent', (tester) async {
      final auth = await _pumpRegister(tester);
      await _fillValid(tester);
      await _tapCreate(tester);
      await _tapCreate(tester); // still waiting for the first
      expect(auth.registered, hasLength(1));
      final r = auth.registered.single;
      expect(r.phone, '+27730000001');
      expect(r.email, 'ayanda@example.co.za');
      expect(r.fullName, 'Ayanda Khumalo');
      expect(r.acceptedTermsVersion, isNotEmpty);
      expect(r.acceptedPrivacyVersion, isNotEmpty);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      auth.registerGate!.completeError(const ApiException(ApiErrorKind.network));
      await tester.pumpAndSettle();
      expect(find.textContaining("You're offline"), findsOneWidget);
    });

    testWidgets('409 shows the message with Log in and Forgot password buttons', (tester) async {
      final auth = await _pumpRegister(tester);
      auth.registerError = const ApiException(ApiErrorKind.conflict, statusCode: 409, code: 'phoneTaken');
      await _fillValid(tester);
      await _tapCreate(tester);
      await tester.pumpAndSettle();
      expect(find.text('An account with this mobile number already exists.'), findsOneWidget);
      expect(find.byKey(const ValueKey('conflictLogIn')), findsOneWidget);
      expect(find.byKey(const ValueKey('conflictForgot')), findsOneWidget);
    });

    testWidgets('a 422 from the API shows next to its field', (tester) async {
      final auth = await _pumpRegister(tester);
      auth.registerError = const ApiException(ApiErrorKind.validation, statusCode: 422, field: 'email', message: 'Please check email: invalid.');
      await _fillValid(tester);
      await _tapCreate(tester);
      await tester.pumpAndSettle();
      expect(find.text('Please check email: invalid.'), findsOneWidget);
    });

    testWidgets('429 says to wait', (tester) async {
      final auth = await _pumpRegister(tester);
      auth.registerError = const ApiException(ApiErrorKind.tooManyRequests, statusCode: 429);
      await _fillValid(tester);
      await _tapCreate(tester);
      await tester.pumpAndSettle();
      expect(find.text('Too many attempts. Try again in a few minutes.'), findsOneWidget);
    });
  });

  group('Verify your number screen', () {
    Future<(_FakeAuth, dynamic)> pumpVerify(WidgetTester tester) async {
      final auth = _FakeAuth();
      final container = await pumpSx(tester, const VerifyPhoneScreen(), overrides: [
        authRepositoryProvider.overrideWithValue(auth),
        registrationDraftProvider.overrideWith((ref) => const RegistrationDraft(phone: '+27730000001', otpSentTo: '+2773*****01')),
      ]);
      await tester.pump();
      return (auth, container);
    }

    testWidgets('shows the masked number and submits by itself at 6 digits', (tester) async {
      final (auth, container) = await pumpVerify(tester);
      expect(find.text('We sent a 6-digit code to +2773*****01.'), findsOneWidget);
      await tester.enterText(find.byType(TextField), '12345');
      await tester.pump();
      expect(auth.verified, isEmpty);
      await tester.enterText(find.byType(TextField), '123456');
      await tester.pump();
      await tester.pump();
      expect(auth.verified, ['123456']);
      final session = container.read(sessionControllerProvider);
      expect(session.phase, SessionPhase.signedIn);
      expect(session.user?.fullName, 'Ayanda Khumalo');
      expect(container.read(registrationDraftProvider), isNull);
    });

    testWidgets('a wrong code says how many tries are left and clears the boxes', (tester) async {
      final (auth, _) = await pumpVerify(tester);
      await tester.enterText(find.byType(TextField), '000000');
      await tester.pump();
      await tester.pump();
      expect(find.text('That code is not right. 4 tries left.'), findsOneWidget);
      expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, isEmpty);
      expect(auth.verified, ['000000']);
    });

    testWidgets('resend is disabled for 60 seconds, then sends a new code', (tester) async {
      final (auth, _) = await pumpVerify(tester);
      expect(find.text('Resend code in 60s'), findsOneWidget);
      expect(find.byKey(const ValueKey('resendCode')), findsNothing);
      await tester.pump(const Duration(seconds: 30));
      expect(find.text('Resend code in 30s'), findsOneWidget);
      await tester.pump(const Duration(seconds: 30));
      final resend = find.byKey(const ValueKey('resendCode'));
      expect(resend, findsOneWidget);
      await tester.tap(resend);
      await tester.pump();
      await tester.pump();
      expect(auth.resent, ['+27730000001']);
      expect(find.text('We sent you a new code.'), findsOneWidget);
      expect(find.text('Resend code in 60s'), findsOneWidget);
    });
  });

  group('Login for an unverified account', () {
    testWidgets('shows "Verify your mobile number first" with a Verify now button', (tester) async {
      final auth = _FakeAuth()
        ..loginError = const ApiException(ApiErrorKind.forbidden, statusCode: 403, code: 'phoneNotVerified', maskedPhone: '+2773*****01');
      await pumpSx(tester, const LoginScreen(), overrides: [authRepositoryProvider.overrideWithValue(auth)]);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).at(0), '073 000 0001');
      await tester.enterText(find.byType(TextField).at(1), 'Sizwe2026!');
      final logIn = find.text('Log in').last; // the submit button (the title above says "Log in" too)
      await tester.ensureVisible(logIn);
      await tester.tap(logIn);
      await tester.pumpAndSettle();
      expect(find.text('Verify your mobile number first.'), findsOneWidget);
      expect(find.byKey(const ValueKey('verifyNow')), findsOneWidget);
    });
  });
}
