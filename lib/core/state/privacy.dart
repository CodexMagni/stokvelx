import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Hides every rand amount app-wide when true. Persisted on the device.
class PrivacyNotifier extends Notifier<bool> {
  static const _key = 'sx_hide_amounts';

  @override
  bool build() {
    _load();
    return false;
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final v = prefs.getBool(_key) ?? false;
    if (v != state) state = v;
  }

  Future<void> toggle() async {
    state = !state;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, state);
  }
}

final hideAmountsProvider = NotifierProvider<PrivacyNotifier, bool>(PrivacyNotifier.new);
