import '../../../core/network/api_client.dart';
import '../../../shared/domain/models.dart';
import '../domain/group_repository.dart';

class HttpGroupRepository implements GroupRepository {
  HttpGroupRepository(this._api);

  final ApiClient _api;

  @override
  Future<List<GroupSummary>> myGroups() async =>
      (await _api.getList('/groups/mine')).map(GroupSummary.fromJson).toList();

  @override
  Future<JoinCodePreview> verifyJoinCode(String code) async =>
      JoinCodePreview.fromJson(await _api.post('/groups/join-code/verify', body: {'code': code}));

  @override
  Future<JoinCode> currentJoinCode(String groupId) async =>
      JoinCode.fromJson(await _api.get('/groups/$groupId/join-code'));

  @override
  Future<JoinCode> rotateJoinCode(String groupId) async =>
      JoinCode.fromJson(await _api.post('/groups/$groupId/join-code/rotate'));
}
