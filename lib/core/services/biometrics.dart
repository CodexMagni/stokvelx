import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Fingerprint / face unlock as an extra check on this device. It never
/// replaces backend authentication: it only unlocks a stored session.
class BiometricService {
  BiometricService([LocalAuthentication? auth]) : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;
  static const _prefKey = 'sx_biometric_enabled';

  Future<bool> isAvailable() async {
    try {
      return await _auth.isDeviceSupported() && await _auth.canCheckBiometrics;
    } catch (_) {
      return false;
    }
  }

  Future<bool> isEnabled() async => (await SharedPreferences.getInstance()).getBool(_prefKey) ?? false;

  Future<void> setEnabled(bool value) async => (await SharedPreferences.getInstance()).setBool(_prefKey, value);

  Future<bool> authenticate(String reason) async {
    try {
      return await _auth.authenticate(localizedReason: reason, options: const AuthenticationOptions(biometricOnly: true));
    } catch (_) {
      return false;
    }
  }
}

final biometricServiceProvider = Provider<BiometricService>((ref) => BiometricService());

/// Whether to show the fingerprint tile on the login screen.
final biometricLoginAvailableProvider = FutureProvider<bool>((ref) async {
  final s = ref.watch(biometricServiceProvider);
  return await s.isAvailable() && await s.isEnabled();
});
