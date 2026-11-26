import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/async_states.dart';
import '../../../core/widgets/brand.dart';
import '../../../core/widgets/sx_avatar.dart';
import '../../../core/widgets/sx_button.dart';
import '../../../core/widgets/sx_icons.dart';
import '../../../core/widgets/sx_screen.dart';
import '../../../l10n/l10n.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SxScreen(
      gap: AppSpacing.section,
      children: [
        Row(
          children: [
            const SxWordmark(width: 118),
            const Spacer(),
            _LanguageChip(label: l.languageEnglish),
          ],
        ),
        const _HeroCards(),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text.rich(
                TextSpan(children: [
                  TextSpan(text: '${l.welcomeHeadline1}\n${l.welcomeHeadline2}\n'),
                  TextSpan(text: l.welcomeHeadline3, style: const TextStyle(color: AppColors.lime)),
                ]),
                style: AppText.headline(32),
              ),
            ),
            const SizedBox(height: 12),
            Text(l.welcomeBody, style: AppText.body),
          ],
        ),
        Column(
          children: [
            SxButton(label: l.createAccount, onPressed: () => showSxSnack(context, l.registrationComingNext)),
            const SizedBox(height: 12),
            SxButton(label: l.haveAccount, variant: SxButtonVariant.ghost, onPressed: () => context.push(Routes.login)),
            const SizedBox(height: 4),
            SxLinkButton(label: l.joinWithCode, icon: SxIcons.community, color: AppColors.lime, onPressed: () => context.push(Routes.join)),
          ],
        ),
      ],
    );
  }
}

class _LanguageChip extends StatelessWidget {
  const _LanguageChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Material(
      color: AppColors.surface,
      shape: const StadiumBorder(side: BorderSide(color: AppColors.line)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: () => showLanguageSheet(context),
        child: Container(
          constraints: const BoxConstraints(minHeight: AppSizes.minTouch),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(SxIcons.globe, size: 16, color: AppColors.white),
              const SizedBox(width: 6),
              Text(label, style: AppText.bodySmall.copyWith(color: AppColors.white, fontSize: 13)),
              const SizedBox(width: 2),
              Icon(SxIcons.chevronDown, size: 16, color: AppColors.white, semanticLabel: l.changeLanguage),
            ],
          ),
        ),
      ),
    );
  }
}

/// Language list. English ships first; the others are prepared in ARB files.
Future<void> showLanguageSheet(BuildContext context) {
  final l = context.l10n;
  final languages = [l.languageEnglish, 'isiZulu', 'isiXhosa', 'Sesotho', 'Setswana', 'Tshivenda', 'Afrikaans'];
  return showModalBottomSheet<void>(
    context: context,
    builder: (ctx) => SafeArea(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        children: [
          Text(l.chooseLanguage, style: AppText.sectionTitle),
          const SizedBox(height: 8),
          for (var i = 0; i < languages.length; i++)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(languages[i], style: AppText.bodyStrong),
              trailing: i == 0 ? const Icon(SxIcons.check, color: AppColors.lime) : Text(l.comingSoon, style: AppText.small),
              onTap: () {
                Navigator.pop(ctx);
                if (i != 0) showSxSnack(context, l.languageComingSoon(languages[i]));
              },
            ),
        ],
      ),
    ),
  );
}

class _HeroCards extends StatelessWidget {
  const _HeroCards();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return ExcludeSemantics(
      child: SizedBox(
        height: 290,
        child: LayoutBuilder(builder: (context, c) {
          final w = math.min(c.maxWidth, 350.0);
          final left = (c.maxWidth - w) / 2;
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: left + w * 0.18,
                top: 0,
                child: Transform.rotate(
                  angle: 9 * math.pi / 180,
                  child: Container(width: w * 0.71, height: 156, decoration: BoxDecoration(color: AppColors.lime, borderRadius: BorderRadius.circular(24))),
                ),
              ),
              Positioned(
                left: left + w * 0.11,
                top: 22,
                child: Transform.rotate(
                  angle: -4 * math.pi / 180,
                  child: Container(
                    width: w * 0.74,
                    height: 162,
                    decoration: BoxDecoration(color: AppColors.surface2, borderRadius: BorderRadius.circular(24), border: Border.all(color: AppColors.line)),
                  ),
                ),
              ),
              Positioned(
                left: left + w * 0.06,
                top: 70,
                child: Container(
                  width: w * 0.86,
                  height: 186,
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    gradient: AppColors.violetGradient,
                    borderRadius: BorderRadius.circular(AppRadius.largeCard),
                    boxShadow: [BoxShadow(color: AppColors.violetStart.withValues(alpha: 0.45), blurRadius: 60, offset: const Offset(0, 30))],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Expanded(child: Text(l.sampleGroupName, style: AppText.label.copyWith(color: AppColors.white, fontSize: 12))),
                          const SxMark(size: 26),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l.groupVault, style: AppText.small.copyWith(color: AppColors.white.withValues(alpha: 0.85))),
                          Text('R184,250.00', style: AppText.displayAmount(30)),
                        ],
                      ),
                      const SxAvatarStack(names: ['Thabo Mokoena', 'Lerato Ndlovu', 'Sipho Dlamini'], size: 28, overlap: 8, extraCount: 15),
                    ],
                  ),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}
