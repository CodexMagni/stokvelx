import '../../../shared/data/mock_backend.dart';
import '../domain/community_repository.dart';

class MockCommunityRepository implements CommunityRepository {
  MockCommunityRepository(this._db);

  final MockBackend _db;

  @override
  Future<CommunityOverview> overview(String groupId) async {
    await _db.delay();
    _db.group(groupId);
    final p = _db.proposal;
    return CommunityOverview(
      members: _db.members,
      voteTeaser: p.myVote == null ? VoteTeaser(proposalId: p.id, title: 'December grocery payout', closesAt: p.closesAt, count: 1) : null,
      nextMeeting: _db.meeting,
    );
  }

  @override
  Future<void> sendReminder(String groupId, String memberId) async {
    await _db.delay();
    final g = _db.group(groupId);
    if (!g.canManageMembers) _db.requireAdmin(g);
  }

  @override
  Future<void> offerPaymentPlan(String groupId, String memberId) async {
    await _db.delay();
    final g = _db.group(groupId);
    if (!g.canManageMembers) _db.requireAdmin(g);
  }

  @override
  Future<Meeting> rsvp(String groupId, String meetingId, {required bool attending}) async {
    await _db.delay();
    final m = _db.meeting;
    _db.meeting = Meeting(id: m.id, title: m.title, startsAt: m.startsAt, venue: m.venue, hasVideo: m.hasVideo, attending: attending);
    return _db.meeting;
  }
}
