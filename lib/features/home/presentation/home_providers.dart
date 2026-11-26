import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/providers.dart';
import '../../../core/state/group_context.dart';
import '../domain/home_repository.dart';

/// Null when the member doesn't belong to any group yet.
final homeDashboardProvider = FutureProvider.autoDispose<HomeDashboard?>((ref) async {
  final group = await ref.watch(currentGroupProvider.future);
  if (group == null) return null;
  return ref.watch(homeRepositoryProvider).dashboard(group.id);
});
