import '../../../shared/domain/json.dart';
import '../../../shared/domain/models.dart';

enum PulseKind { milestone, deadline, announcement, newMember, payout }

class PulseItem {
  const PulseItem({
    required this.id,
    required this.kind,
    required this.title,
    required this.subtitle,
    required this.reactions,
    required this.reactedByMe,
    required this.canReact,
  });

  final String id;
  final PulseKind kind;
  final String title;
  final String subtitle;
  final int reactions;
  final bool reactedByMe;
  final bool canReact;

  PulseItem copyWith({int? reactions, bool? reactedByMe}) => PulseItem(
        id: id,
        kind: kind,
        title: title,
        subtitle: subtitle,
        reactions: reactions ?? this.reactions,
        reactedByMe: reactedByMe ?? this.reactedByMe,
        canReact: canReact,
      );

  factory PulseItem.fromJson(Json j) => PulseItem(
        id: readString(j, 'id'),
        kind: readEnum(j, 'kind', PulseKind.values, PulseKind.announcement),
        title: readString(j, 'title'),
        subtitle: readString(j, 'subtitle'),
        reactions: readInt(j, 'reactions'),
        reactedByMe: readBool(j, 'reactedByMe'),
        canReact: readBool(j, 'canReact', true),
      );
}

class HomeDashboard {
  const HomeDashboard({
    required this.groupBalanceCents,
    required this.myContributionsCents,
    required this.goalCents,
    required this.goalDate,
    required this.testnetBalance,
    required this.unreadNotifications,
    required this.recent,
    required this.pulse,
    required this.updatedAt,
  });

  final int groupBalanceCents;
  final int myContributionsCents;
  final int goalCents;
  final DateTime? goalDate;

  /// Fuji TEST tokens. Shown separately; never added to rand totals.
  final double testnetBalance;
  final int unreadNotifications;
  final List<TransactionRecord> recent;
  final List<PulseItem> pulse;
  final DateTime updatedAt;

  double get goalProgress => goalCents <= 0 ? 0 : (groupBalanceCents / goalCents).clamp(0, 1).toDouble();

  factory HomeDashboard.fromJson(Json j) => HomeDashboard(
        groupBalanceCents: readInt(j, 'groupBalanceCents'),
        myContributionsCents: readInt(j, 'myContributionsCents'),
        goalCents: readInt(j, 'goalCents'),
        goalDate: readDateOrNull(j, 'goalDate'),
        testnetBalance: readDouble(j, 'testnetBalance'),
        unreadNotifications: readInt(j, 'unreadNotifications'),
        recent: readList(j, 'recent').map(TransactionRecord.fromJson).toList(),
        pulse: readList(j, 'pulse').map(PulseItem.fromJson).toList(),
        updatedAt: readDateOrNull(j, 'updatedAt') ?? DateTime.now(),
      );
}

abstract interface class HomeRepository {
  Future<HomeDashboard> dashboard(String groupId);

  /// Toggles the current user's reaction and returns the updated item.
  Future<PulseItem> toggleReaction(String groupId, String pulseId);

  Future<void> sendEncouragement(String groupId, String pulseId);
}
