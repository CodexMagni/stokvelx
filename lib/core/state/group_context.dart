import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/domain/models.dart';
import '../di/providers.dart';
import 'session_controller.dart';

/// The user's groups, reloaded whenever the session changes.
final myGroupsProvider = FutureProvider<List<GroupSummary>>((ref) async {
  final session = ref.watch(sessionControllerProvider.select((c) => c.session));
  if (session == null) return const [];
  return ref.watch(groupRepositoryProvider).myGroups();
});

/// The id the user picked in the group selector (null = first group).
final selectedGroupIdProvider = StateProvider<String?>((ref) => null);

/// The currently selected group, read by Home, Vault, Community, Loans and Contribute.
final currentGroupProvider = FutureProvider<GroupSummary?>((ref) async {
  final groups = await ref.watch(myGroupsProvider.future);
  if (groups.isEmpty) return null;
  final id = ref.watch(selectedGroupIdProvider);
  return groups.firstWhere((g) => g.id == id, orElse: () => groups.first);
});
