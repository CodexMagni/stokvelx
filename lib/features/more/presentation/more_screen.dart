import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/formatting/phone.dart';
import '../../../core/state/group_context.dart';
import '../../../core/state/session_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/async_states.dart';
import '../../../core/widgets/sx_avatar.dart';
import '../../../core/widgets/sx_button.dart';
import '../../../core/widgets/sx_icons.dart';
import '../../../core/widgets/sx_pill.dart';
import '../../../core/widgets/sx_screen.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/labels.dart';
import '../../auth/presentation/welcome_screen.dart';
import '../../home/presentation/home_providers.dart';

class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final user = ref.watch(sessionControllerProvider.select((s) => s.user));
    final group = ref.watch(currentGroupProvider).valueOrNull;
    final unread = ref.watch(homeDashboardProvider).valueOrNull?.unreadNotifications ?? 0;

    void soon(String feature) => showSxSnack(context, l.featureComingNext(feature));

    final items = <(IconData, String, int)>[
      (SxIcons.user, l.profile, 0),
      (SxIcons.bell, l.notifications, unread),
      (SxIcons.receipt, l.paymentHistory, 0),
      (SxIcons.file, l.documentsAndContracts, 0),
      (SxIcons.reports, l.financialReports, 0),
      (SxIcons.settings, l.settings, 0),
      (SxIcons.shield, l.security, 0),
      (SxIcons.help, l.helpAndSupport, 0),
    ];

    return SxScreen(
      withNav: true,
      children: [
        Semantics(header: true, child: Text(l.navMore, style: AppText.screenTitle)),
        if (user != null)
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.card),
              border: Border.all(color: AppColors.line),
            ),
            child: Row(children: [
              SxAvatar(name: user.fullName, imageUrl: user.photoUrl, size: 56, ring: true),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(user.fullName, style: AppText.cardTitle.copyWith(fontSize: 17)),
                  const SizedBox(height: 3),
                  Text(displaySaMobile(user.phone), style: AppText.caption.copyWith(fontSize: 13)),
                  const SizedBox(height: 6),
                  Wrap(spacing: 6, runSpacing: 6, children: [
                    if (group != null) SxPill(label: l.role(group.myRole), tone: SxTone.info),
                    if (user.idVerified) SxPill(label: l.idVerified, tone: SxTone.success, icon: SxIcons.verified),
                  ]),
                ]),
              ),
            ]),
          ),
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.card),
            border: Border.all(color: AppColors.line),
          ),
          child: Column(children: [
            for (var i = 0; i < items.length; i++)
              _MenuRow(icon: items[i].$1, label: items[i].$2, badge: items[i].$3, last: i == items.length - 1, onTap: () => soon(items[i].$2)),
          ]),
        ),
        Material(
          color: AppColors.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.stat), side: const BorderSide(color: AppColors.line)),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.stat),
            onTap: () => showLanguageSheet(context),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 14),
              child: Row(children: [
                const Icon(SxIcons.globe, color: AppColors.muted, size: 20),
                const SizedBox(width: 12),
                Expanded(child: Text(l.language, style: AppText.bodyStrong.copyWith(fontWeight: FontWeight.w500))),
                Text(l.languageEnglish, style: AppText.bodySmall.copyWith(color: AppColors.muted)),
                const Icon(SxIcons.chevronDown, color: AppColors.muted, size: 18),
              ]),
            ),
          ),
        ),
        SxButton(label: l.logOut, icon: SxIcons.logout, variant: SxButtonVariant.danger, onPressed: () => _confirmLogout(context, ref)),
        Text(l.versionFooter('1.0.0'), textAlign: TextAlign.center, style: AppText.small.copyWith(fontSize: 11.5, color: AppColors.muted)),
      ],
    );
  }

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final l = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(l.logOutConfirmTitle, style: AppText.sectionTitle),
        content: Text(l.logOutConfirmBody, style: AppText.bodySmall),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.rose),
            child: Text(l.logOut),
          ),
        ],
      ),
    );
    if (ok == true) {
      try {
        await ref.read(sessionControllerProvider).logout();
      } catch (e) {
        if (context.mounted) showSxSnack(context, l.errorMessage(e), error: true);
      }
    }
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({required this.icon, required this.label, required this.badge, required this.last, required this.onTap});

  final IconData icon;
  final String label;
  final int badge;
  final bool last;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: badge > 0 ? '$label, $badge' : label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 58),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          decoration: BoxDecoration(border: last ? null : const Border(bottom: BorderSide(color: AppColors.line))),
          child: Row(children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(color: AppColors.surface2, borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, size: 19, color: AppColors.softText),
            ),
            const SizedBox(width: 14),
            Expanded(child: Text(label, style: AppText.bodyStrong.copyWith(fontWeight: FontWeight.w500))),
            if (badge > 0)
              Container(
                constraints: const BoxConstraints(minWidth: 22),
                height: 22,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                alignment: Alignment.center,
                decoration: BoxDecoration(color: AppColors.lime, borderRadius: BorderRadius.circular(11)),
                child: Text('$badge', style: AppText.pill.copyWith(color: AppColors.obsidian, fontSize: 12, fontWeight: FontWeight.w700)),
              ),
            const SizedBox(width: 4),
            const Icon(SxIcons.chevronRight, color: AppColors.muted, size: 20),
          ]),
        ),
      ),
    );
  }
}
