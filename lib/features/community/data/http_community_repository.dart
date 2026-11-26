import '../../../core/network/api_client.dart';
import '../domain/community_repository.dart';

class HttpCommunityRepository implements CommunityRepository {
  HttpCommunityRepository(this._api);

  final ApiClient _api;

  @override
  Future<CommunityOverview> overview(String groupId) async =>
      CommunityOverview.fromJson(await _api.get('/groups/$groupId/community'));

  @override
  Future<void> sendReminder(String groupId, String memberId) async {
    await _api.post('/groups/$groupId/members/$memberId/reminders');
  }

  @override
  Future<void> offerPaymentPlan(String groupId, String memberId) async {
    await _api.post('/groups/$groupId/members/$memberId/payment-plans');
  }

  @override
  Future<Meeting> rsvp(String groupId, String meetingId, {required bool attending}) async =>
      Meeting.fromJson(await _api.post('/groups/$groupId/meetings/$meetingId/rsvp', body: {'attending': attending}));
}
