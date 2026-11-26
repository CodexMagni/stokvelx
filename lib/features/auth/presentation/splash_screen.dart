import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/state/session_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/brand.dart';
import '../../../core/widgets/sx_button.dart';
import '../../../core/widgets/sx_icons.dart';
import '../../../l10n/l10n.dart';

/// Restores the session; the router's redirect moves on to Home or Welcome.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _dots = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _dots.stop();
    } else if (!_dots.isAnimating) {
      _dots.repeat();
    }
  }

  Future<void> _start() async {
    setState(() => _failed = false);
    try {
      await ref.read(sessionControllerProvider).restore().timeout(const Duration(seconds: 15));
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  void dispose() {
    _dots.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      backgroundColor: AppColors.obsidian,
      body: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -0.1),
                  radius: 0.75,
                  colors: [AppColors.violet.withValues(alpha: 0.28), AppColors.obsidian.withValues(alpha: 0)],
                ),
              ),
            ),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SxAppIconTile(size: 116),
                const SizedBox(height: 30),
                const SxWordmark(width: 236),
                const SizedBox(height: 14),
                Text(l.tagline, textAlign: TextAlign.center, style: AppText.tagline),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 150,
            child: _failed
                ? Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 48),
                    child: Column(
                      children: [
                        Text(l.splashFailed, textAlign: TextAlign.center, style: AppText.caption),
                        const SizedBox(height: 12),
                        SxButton(label: l.retry, icon: SxIcons.retry, variant: SxButtonVariant.dark, compact: true, onPressed: _start),
                      ],
                    ),
                  )
                : Semantics(label: l.loading, child: _LoadingDots(animation: _dots)),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 24,
            child: SafeArea(
              top: false,
              child: Column(
                children: [
                  const SxHeritagePattern(),
                  const SizedBox(height: 18),
                  Text(l.builtInSouthAfrica, style: AppText.small.copyWith(fontSize: 11)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Three pills; the long one moves left to right.
class _LoadingDots extends AnimatedWidget {
  const _LoadingDots({required Animation<double> animation}) : super(listenable: animation);

  @override
  Widget build(BuildContext context) {
    final t = (listenable as Animation<double>).value;
    final active = (t * 3).floor() % 3;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < 3; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: i == active ? 22 : 6,
            height: 6,
            decoration: BoxDecoration(
              color: i == active ? AppColors.violet : (i == (active + 1) % 3 ? AppColors.lime : AppColors.dotInactive),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
      ],
    );
  }
}
