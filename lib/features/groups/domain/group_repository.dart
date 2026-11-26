import '../../../shared/domain/json.dart';
import '../../../shared/domain/models.dart';

/// What an applicant sees after entering a valid 5-digit code.
class JoinCodePreview {
  const JoinCodePreview({required this.group, required this.validUntil, required this.isOpen});

  final GroupSummary group;
  final DateTime validUntil;
  final bool isOpen;

  factory JoinCodePreview.fromJson(Json j) => JoinCodePreview(
        group: GroupSummary.fromJson(Json.from(j['group'] as Map? ?? const {})),
        validUntil: readDate(j, 'validUntil'),
        isOpen: readBool(j, 'isOpen', true),
      );
}

/// The group's current rotating code. Generated and rotated by the backend only.
class JoinCode {
  const JoinCode({required this.code, required this.issuedAt, required this.expiresAt});

  final String code;
  final DateTime issuedAt;
  final DateTime expiresAt;

  Duration get window => expiresAt.difference(issuedAt);

  factory JoinCode.fromJson(Json j) => JoinCode(
        code: readString(j, 'code'),
        issuedAt: readDate(j, 'issuedAt'),
        expiresAt: readDate(j, 'expiresAt'),
      );
}

abstract interface class GroupRepository {
  Future<List<GroupSummary>> myGroups();

  /// Throws ApiException(validation) when the code is wrong or expired.
  Future<JoinCodePreview> verifyJoinCode(String code);

  Future<JoinCode> currentJoinCode(String groupId);

  /// Administrators only; the backend logs every rotation.
  Future<JoinCode> rotateJoinCode(String groupId);
}
