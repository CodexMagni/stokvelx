import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/l10n.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../widgets/sx_icons.dart';
import 'app_router.dart';

/// Hosts the five tabs and the custom bottom bar with the centred
/// Contribute button. Each tab keeps its own stack and scroll position.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  void _go(int index) {
    if (index != shell.currentIndex) HapticFeedback.selectionClick();
    shell.goBranch(index, initialLocation: index == shell.currentIndex);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: shell,
      bottomNavigationBar: SxBottomNav(currentIndex: shell.currentIndex, onTap: _go),
    );
  }
}

class SxBottomNav extends StatelessWidget {
  const SxBottomNav({super.key, required this.currentIndex, required this.onTap});

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final items = [
      (SxIcons.home, l.navHome),
      (SxIcons.vault, l.navVault),
      (SxIcons.community, l.navCommunity),
      (SxIcons.loans, l.navLoans),
      (SxIcons.more, l.navMore),
    ];
    Widget tab(int i) => Expanded(child: _NavItem(icon: items[i].$1, label: items[i].$2, active: currentIndex == i, onTap: () => onTap(i)));

    // The bar is taller than its visible background by the FAB's overhang so
    // the whole raised button stays inside the hit-test area.
    const overhang = (AppSizes.fab + 12) / 2;
    return SizedBox(
      height: overhang + AppSizes.navHeight - 18 + (bottomInset > 0 ? bottomInset : 18),
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: overhang,
            bottom: 0,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.surface.withValues(alpha: 0.96),
                border: const Border(top: BorderSide(color: AppColors.line)),
              ),
              child: Padding(
                padding: EdgeInsets.only(left: 8, right: 8, bottom: bottomInset > 0 ? bottomInset : 18),
                // Home + Vault share the left half, Community + Loans + More the
                // right half, so the Contribute button sits exactly in the centre.
                child: Row(
                  children: [
                    Expanded(child: Row(children: [tab(0), tab(1)])),
                    const SizedBox(width: AppSizes.fab + 12),
                    Expanded(child: Row(children: [tab(2), tab(3), tab(4)])),
                  ],
                ),
              ),
            ),
          ),
          const Positioned(top: 0, child: _ContributeFab()),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({required this.icon, required this.label, required this.active, required this.onTap});

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.lime : AppColors.muted;
    return Semantics(
      button: true,
      selected: active,
      label: label,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        radius: 32,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSizes.minTouch),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 22, color: color),
              const SizedBox(height: 4),
              // Right-hand tabs are ~50 px wide; long labels ("Community")
              // shrink slightly rather than being cut off.
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  softWrap: false,
                  style: AppText.navLabel.copyWith(color: color, fontWeight: active ? FontWeight.w700 : FontWeight.w500),
                ),
              ),
              const SizedBox(height: 4),
              Container(width: 4, height: 4, decoration: BoxDecoration(shape: BoxShape.circle, color: active ? AppColors.lime : Colors.transparent)),
            ],
          ),
        ),
      ),
    );
  }
}

class _ContributeFab extends StatelessWidget {
  const _ContributeFab();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: context.l10n.contributeFabLabel,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: () {
          HapticFeedback.mediumImpact();
          context.push(Routes.contribute);
        },
        child: Container(
          width: AppSizes.fab + 12,
          height: AppSizes.fab + 12,
          decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.obsidian),
          alignment: Alignment.center,
          child: Container(
            width: AppSizes.fab,
            height: AppSizes.fab,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.violetGradient,
              boxShadow: [BoxShadow(color: AppColors.violet.withValues(alpha: 0.45), blurRadius: 28, offset: const Offset(0, 10))],
            ),
            child: const Icon(SxIcons.add, size: 28, color: AppColors.white),
          ),
        ),
      ),
    );
  }
}
