import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Standard scrolling page: 20 px padding, 22 px between sections, extra
/// bottom room when the bottom bar is showing, optional pull-to-refresh.
class SxScreen extends StatelessWidget {
  const SxScreen({super.key, required this.children, this.withNav = false, this.onRefresh, this.gap = AppSpacing.section, this.bottom});

  final List<Widget> children;
  final bool withNav;
  final Future<void> Function()? onRefresh;
  final double gap;

  /// Pinned content below the scroll area (e.g. a primary action).
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    final list = ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
      padding: withNav ? AppSpacing.screenPaddingWithNav : AppSpacing.screenPadding,
      itemCount: children.length,
      separatorBuilder: (_, __) => SizedBox(height: gap),
      itemBuilder: (_, i) => children[i],
    );
    return Scaffold(
      backgroundColor: AppColors.obsidian,
      body: SafeArea(
        bottom: !withNav,
        child: Column(
          children: [
            Expanded(
              child: onRefresh == null
                  ? list
                  : RefreshIndicator(
                      color: AppColors.violet,
                      backgroundColor: AppColors.surface,
                      onRefresh: onRefresh!,
                      child: list,
                    ),
            ),
            if (bottom != null)
              Padding(padding: const EdgeInsets.fromLTRB(AppSpacing.screen, 8, AppSpacing.screen, 16), child: bottom),
          ],
        ),
      ),
    );
  }
}
