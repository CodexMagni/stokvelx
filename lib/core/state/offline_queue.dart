import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/contribute/domain/contribution_repository.dart';
import '../../shared/domain/json.dart';
import '../di/providers.dart';
import '../network/api_exception.dart';

/// Contribution submissions that failed because the phone was offline.
/// They are kept on the device and resent with the same idempotency key,
/// so nothing is lost and nothing is recorded twice.
class OfflineQueue extends Notifier<List<ContributionSubmission>> {
  static const _key = 'sx_contribution_queue';

  @override
  List<ContributionSubmission> build() {
    _load();
    return const [];
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_key) ?? const [];
    state = raw.map((s) => ContributionSubmission.fromJson(Json.from(jsonDecode(s) as Map))).toList();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, state.map((s) => jsonEncode(s.toJson())).toList());
  }

  Future<void> enqueue(ContributionSubmission s) async {
    if (state.any((e) => e.idempotencyKey == s.idempotencyKey)) return;
    state = [...state, s];
    await _save();
  }

  /// Tries to send everything waiting. Returns how many were sent.
  Future<int> flush() async {
    final repo = ref.read(contributionRepositoryProvider);
    var sent = 0;
    for (final s in [...state]) {
      try {
        await repo.submit(s);
        state = state.where((e) => e.idempotencyKey != s.idempotencyKey).toList();
        sent++;
      } on ApiException catch (e) {
        if (e.isNetwork) break;
        // A non-network failure needs the member's attention; drop it from the
        // silent queue so it isn't retried forever.
        state = state.where((x) => x.idempotencyKey != s.idempotencyKey).toList();
      }
    }
    await _save();
    return sent;
  }
}

final offlineQueueProvider = NotifierProvider<OfflineQueue, List<ContributionSubmission>>(OfflineQueue.new);
