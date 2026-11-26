import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stokvelx/core/di/providers.dart';
import 'package:stokvelx/core/state/group_context.dart';
import 'package:stokvelx/features/contribute/domain/contribution_repository.dart';
import 'package:stokvelx/features/contribute/presentation/contribute_screen.dart';
import 'package:stokvelx/shared/domain/models.dart';

import '../helpers.dart';

const _group = GroupSummary(
  id: 'g1',
  name: 'Test Circle',
  category: StokvelCategory.savings,
  area: 'Soweto',
  myRole: MemberRole.member,
  myStatus: MemberStatus.active,
  contributionCents: 50000,
  frequency: ContributionFrequency.monthly,
  memberCount: 10,
  memberLimit: 20,
);

class _SlowCountingRepo implements ContributionRepository {
  final submissions = <ContributionSubmission>[];
  final _gate = Completer<void>();

  void release() => _gate.complete();

  @override
  Future<PaymentInstructions> instructions(String groupId) async => PaymentInstructions(
        groupName: 'Test Circle',
        frequency: ContributionFrequency.monthly,
        defaultAmountCents: 50000,
        dueDate: DateTime(2026, 11, 30),
        accountName: 'Test Circle',
        bankName: 'Test Bank',
        accountNumber: '123',
        reference: 'SVX-TEST-0001',
      );

  @override
  Future<TransactionRecord> submit(ContributionSubmission s) async {
    submissions.add(s);
    await _gate.future;
    return TransactionRecord(
      id: 'x',
      kind: TransactionKind.contribution,
      title: 'Monthly contribution',
      subtitle: '',
      amountCents: s.amountCents,
      at: DateTime(2026, 11, 26),
      reference: 'SVX-TEST-0001',
      status: TransactionStatus.pendingCheck,
      ledger: Ledger.pendingZar,
    );
  }
}

void main() {
  testWidgets('tapping "I\'ve made the payment" twice sends one submission', (tester) async {
    final repo = _SlowCountingRepo();
    await pumpSx(
      tester,
      const ContributeScreen(),
      overrides: [
        currentGroupProvider.overrideWith((ref) async => _group),
        contributionRepositoryProvider.overrideWithValue(repo),
      ],
    );
    await tester.pumpAndSettle();

    final button = find.text("I've made the payment");
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();

    await tester.tap(button);
    await tester.pump();
    // While the first request is in flight the button shows a spinner and ignores taps.
    await tester.tap(find.byType(CircularProgressIndicator).first, warnIfMissed: false);
    await tester.pump();

    expect(repo.submissions, hasLength(1));
    expect(repo.submissions.single.amountCents, 50000);
    expect(repo.submissions.single.idempotencyKey, isNotEmpty);

    repo.release();
    await tester.pumpAndSettle();
    expect(find.text('Payment recorded as Pending'), findsOneWidget);
  });
}
