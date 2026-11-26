import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/l10n.dart';
import '../../l10n/labels.dart';
import '../network/api_exception.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'sx_button.dart';
import 'sx_icons.dart';

/// Shimmer-free skeleton block (cheap on low-end devices).
class SxSkeleton extends StatelessWidget {
  const SxSkeleton({super.key, this.height = 16, this.width, this.radius = 10});

  final double height;
  final double? width;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
        height: height,
        width: width,
        decoration: BoxDecoration(color: AppColors.surface2, borderRadius: BorderRadius.circular(radius)),
      );
}

/// A generic page skeleton: a big block and a few rows.
class SxPageSkeleton extends StatelessWidget {
  const SxPageSkeleton({super.key, this.heroHeight = 220, this.rows = 4});

  final double heroHeight;
  final int rows;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.loading,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SxSkeleton(height: heroHeight, radius: AppRadius.largeCard),
          const SizedBox(height: AppSpacing.section),
          for (var i = 0; i < rows; i++) ...[
            const Row(
              children: [
                SxSkeleton(height: 44, width: 44, radius: 22),
                SizedBox(width: 12),
                Expanded(child: SxSkeleton(height: 14)),
                SizedBox(width: 40),
                SxSkeleton(height: 14, width: 70),
              ],
            ),
            const SizedBox(height: 18),
          ],
        ],
      ),
    );
  }
}

class SxErrorView extends StatelessWidget {
  const SxErrorView({super.key, required this.error, required this.onRetry, this.compact = false});

  final Object error;
  final VoidCallback onRetry;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final offline = error is ApiException && (error as ApiException).isNetwork;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: compact ? 12 : 48),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(offline ? SxIcons.offline : SxIcons.warning, size: compact ? 26 : 36, color: AppColors.muted),
          const SizedBox(height: 12),
          Text(l.errorMessage(error), textAlign: TextAlign.center, style: AppText.bodySmall),
          const SizedBox(height: 16),
          SxButton(label: l.retry, icon: SxIcons.retry, variant: SxButtonVariant.dark, compact: true, expand: false, onPressed: onRetry),
        ],
      ),
    );
  }
}

class SxEmptyView extends StatelessWidget {
  const SxEmptyView({super.key, required this.message, this.icon = SxIcons.empty, this.actionLabel, this.onAction});

  final String message;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28),
      child: Column(
        children: [
          Icon(icon, size: 30, color: AppColors.muted),
          const SizedBox(height: 10),
          Text(message, textAlign: TextAlign.center, style: AppText.caption),
          if (actionLabel != null) ...[
            const SizedBox(height: 12),
            SxButton(label: actionLabel!, onPressed: onAction, variant: SxButtonVariant.dark, compact: true, expand: false),
          ],
        ],
      ),
    );
  }
}

/// Renders an AsyncValue with consistent loading, error and data states.
class SxAsync<T> extends StatelessWidget {
  const SxAsync({super.key, required this.value, required this.data, required this.onRetry, this.loading, this.wrap});

  final AsyncValue<T> value;
  final Widget Function(T data) data;
  final VoidCallback onRetry;
  final Widget? loading;

  /// Wraps the loading and error states, e.g. in a full screen with a back button.
  final Widget Function(Widget child)? wrap;

  @override
  Widget build(BuildContext context) {
    Widget w(Widget child) => wrap == null ? child : wrap!(child);
    return value.when(
      skipLoadingOnRefresh: true,
      data: data,
      loading: () => w(loading ?? const SxPageSkeleton()),
      error: (e, _) => w(SxErrorView(error: e, onRetry: onRetry)),
    );
  }
}

/// Shows a floating message. Used for action results.
void showSxSnack(BuildContext context, String message, {bool error = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Row(
        children: [
          Icon(error ? SxIcons.warning : SxIcons.check, color: error ? AppColors.rose : AppColors.emerald, size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text(message)),
        ],
      ),
    ));
}
