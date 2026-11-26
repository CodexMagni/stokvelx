import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stokvelx/core/di/providers.dart';
import 'package:stokvelx/core/network/api_exception.dart';
import 'package:stokvelx/features/auth/presentation/join_group_screen.dart';
import 'package:stokvelx/features/groups/domain/group_repository.dart';
import 'package:stokvelx/shared/domain/models.dart';

import '../helpers.dart';

class _FakeGroups implements GroupRepository {
  final verified = <String>[];

  @override
  Future<JoinCodePreview> verifyJoinCode(String code) async {
    verified.add(code);
    if (code != '48217') throw const ApiException(ApiErrorKind.validation);
    return JoinCodePreview(
      group: const GroupSummary(
        id: 'g1',
        name: 'Ubuntu Savings Circle',
        category: StokvelCategory.savings,
        area: 'Soweto',
        myRole: MemberRole.member,
        myStatus: MemberStatus.pending,
        contributionCents: 50000,
        frequency: ContributionFrequency.monthly,
        memberCount: 18,
        memberLimit: 25,
      ),
      validUntil: DateTime.now().add(const Duration(hours: 3, minutes: 42, seconds: 30)),
      isOpen: true,
    );
  }

  @override
  Future<List<GroupSummary>> myGroups() async => const [];

  @override
  Future<JoinCode> currentJoinCode(String groupId) => throw UnimplementedError();

  @override
  Future<JoinCode> rotateJoinCode(String groupId) => throw UnimplementedError();
}

void main() {
  testWidgets('verifies automatically after 5 digits and shows the group', (tester) async {
    final repo = _FakeGroups();
    await pumpSx(tester, const JoinGroupScreen(), overrides: [groupRepositoryProvider.overrideWithValue(repo)]);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), '4821');
    await tester.pump();
    expect(repo.verified, isEmpty);

    await tester.enterText(find.byType(TextField), '48217');
    await tester.pumpAndSettle();

    expect(repo.verified, ['48217']);
    expect(find.textContaining('Code verified'), findsOneWidget);
    expect(find.text('Ubuntu Savings Circle'), findsOneWidget);
    expect(find.text('18 / 25'), findsOneWidget);
  });

  testWidgets('only digits are accepted and a wrong code shows a clear error', (tester) async {
    final repo = _FakeGroups();
    await pumpSx(tester, const JoinGroupScreen(), overrides: [groupRepositoryProvider.overrideWithValue(repo)]);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), '12a34x5');
    await tester.pumpAndSettle();

    expect(repo.verified, ['12345']);
    expect(find.textContaining("isn't valid or has expired"), findsOneWidget);
  });
}
