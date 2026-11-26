import '../../../core/network/api_exception.dart';
import '../../../shared/data/mock_backend.dart';
import '../../../shared/domain/models.dart';
import '../domain/group_repository.dart';

class MockGroupRepository implements GroupRepository {
  MockGroupRepository(this._db);

  final MockBackend _db;

  @override
  Future<List<GroupSummary>> myGroups() async {
    await _db.delay();
    return _db.groups;
  }

  @override
  Future<JoinCodePreview> verifyJoinCode(String code) async {
    await _db.delay();
    if (code != _db.joinCode || DateTime.now().isAfter(_db.joinCodeExpiresAt)) {
      throw const ApiException(ApiErrorKind.validation);
    }
    return JoinCodePreview(group: _db.groups.first, validUntil: _db.joinCodeExpiresAt, isOpen: true);
  }

  @override
  Future<JoinCode> currentJoinCode(String groupId) async {
    await _db.delay();
    if (DateTime.now().isAfter(_db.joinCodeExpiresAt)) _db.rotateJoinCode();
    return JoinCode(code: _db.joinCode, issuedAt: _db.joinCodeIssuedAt, expiresAt: _db.joinCodeExpiresAt);
  }

  @override
  Future<JoinCode> rotateJoinCode(String groupId) async {
    await _db.delay();
    _db.requireAdmin(_db.group(groupId));
    _db.rotateJoinCode();
    return JoinCode(code: _db.joinCode, issuedAt: _db.joinCodeIssuedAt, expiresAt: _db.joinCodeExpiresAt);
  }
}
