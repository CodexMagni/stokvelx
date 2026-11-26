import '../../../shared/domain/json.dart';
import '../../../shared/domain/models.dart';

class Member {
  const Member({
    required this.id,
    required this.fullName,
    required this.role,
    required this.status,
    required this.consistencyPercent,
    required this.missedContributions,
    required this.contributedCents,
    required this.isMe,
  });

  final String id;
  final String fullName;
  final MemberRole role;
  final MemberStatus status;
  final int consistencyPercent;
  final int missedContributions;
  final int contributedCents;
  final bool isMe;

  String get firstName => fullName.split(' ').first;

  factory Member.fromJson(Json j) => Member(
        id: readString(j, 'id'),
        fullName: readString(j, 'fullName'),
        role: readEnum(j, 'role', MemberRole.values, MemberRole.member),
        status: readEnum(j, 'status', MemberStatus.values, MemberStatus.pending),
        consistencyPercent: readInt(j, 'consistencyPercent'),
        missedContributions: readInt(j, 'missedContributions'),
        contributedCents: readInt(j, 'contributedCents'),
        isMe: readBool(j, 'isMe'),
      );
}

class Meeting {
  const Meeting({
    required this.id,
    required this.title,
    required this.startsAt,
    required this.venue,
    required this.hasVideo,
    required this.attending,
  });

  final String id;
  final String title;
  final DateTime startsAt;
  final String venue;
  final bool hasVideo;
  final bool? attending;

  factory Meeting.fromJson(Json j) => Meeting(
        id: readString(j, 'id'),
        title: readString(j, 'title'),
        startsAt: readDate(j, 'startsAt'),
        venue: readString(j, 'venue'),
        hasVideo: readBool(j, 'hasVideo'),
        attending: j['attending'] is bool ? j['attending'] as bool : null,
      );
}

/// A short pointer to an open vote the current user hasn't cast yet.
class VoteTeaser {
  const VoteTeaser({required this.proposalId, required this.title, required this.closesAt, required this.count});

  final String proposalId;
  final String title;
  final DateTime closesAt;
  final int count;

  factory VoteTeaser.fromJson(Json j) => VoteTeaser(
        proposalId: readString(j, 'proposalId'),
        title: readString(j, 'title'),
        closesAt: readDate(j, 'closesAt'),
        count: readInt(j, 'count', 1),
      );
}

class CommunityOverview {
  const CommunityOverview({required this.members, required this.voteTeaser, required this.nextMeeting});

  final List<Member> members;
  final VoteTeaser? voteTeaser;
  final Meeting? nextMeeting;

  factory CommunityOverview.fromJson(Json j) => CommunityOverview(
        members: readList(j, 'members').map(Member.fromJson).toList(),
        voteTeaser: j['voteTeaser'] is Map ? VoteTeaser.fromJson(Json.from(j['voteTeaser'] as Map)) : null,
        nextMeeting: j['nextMeeting'] is Map ? Meeting.fromJson(Json.from(j['nextMeeting'] as Map)) : null,
      );
}

abstract interface class CommunityRepository {
  Future<CommunityOverview> overview(String groupId);

  /// Sends an in-app reminder (and WhatsApp, if the member opted in).
  Future<void> sendReminder(String groupId, String memberId);

  Future<void> offerPaymentPlan(String groupId, String memberId);

  Future<Meeting> rsvp(String groupId, String meetingId, {required bool attending});
}
