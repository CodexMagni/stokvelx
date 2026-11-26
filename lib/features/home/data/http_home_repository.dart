import '../../../core/network/api_client.dart';
import '../domain/home_repository.dart';

class HttpHomeRepository implements HomeRepository {
  HttpHomeRepository(this._api);

  final ApiClient _api;

  @override
  Future<HomeDashboard> dashboard(String groupId) async =>
      HomeDashboard.fromJson(await _api.get('/groups/$groupId/dashboard'));

  @override
  Future<PulseItem> toggleReaction(String groupId, String pulseId) async =>
      PulseItem.fromJson(await _api.post('/groups/$groupId/pulse/$pulseId/react'));

  @override
  Future<void> sendEncouragement(String groupId, String pulseId) async {
    await _api.post('/groups/$groupId/pulse/$pulseId/encourage');
  }
}
