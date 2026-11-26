import 'package:flutter_test/flutter_test.dart';
import 'package:stokvelx/features/loans/domain/loan_calculator.dart';

void main() {
  const calc = LoanCalculator();
  final first = DateTime(2026, 12, 31);

  test('flat 5% on R5,000 over 3 months matches the design', () {
    final q = calc.quote(principalCents: 500000, months: 3, ratePercent: 5, firstDueDate: first);
    expect(q.principalCents, 500000);
    expect(q.chargeCents, 25000); // R250.00
    expect(q.totalCents, 525000); // R5,250.00
    expect(q.instalmentCents, 175000); // R1,750.00
    expect(q.schedule.map((r) => r.balanceAfterCents), [350000, 175000, 0]);
  });

  test('schedule always repays the total exactly, for every period and amount', () {
    for (final months in LoanCalculator.allowedMonths) {
      for (var amount = 50000; amount <= 2000000; amount += 50000) {
        for (final rate in [0.0, 2.5, 5.0, 7.5, 12.0]) {
          for (final method in ChargeMethod.values) {
            final q = calc.quote(principalCents: amount, months: months, ratePercent: rate, method: method, firstDueDate: first);
            final paid = q.schedule.fold<int>(0, (a, r) => a + r.instalmentCents);
            expect(paid, q.totalCents, reason: '$amount over $months at $rate% ($method)');
            expect(q.schedule.last.balanceAfterCents, 0);
            expect(q.schedule.length, months);
            expect(q.schedule.fold<int>(0, (a, r) => a + r.principalCents), amount);
          }
        }
      }
    }
  });

  test('last instalment absorbs rounding', () {
    final q = calc.quote(principalCents: 100000, months: 3, ratePercent: 5, firstDueDate: first);
    // R1,050.00 / 3 = R350.00 exactly; use an amount that does not divide.
    final r = calc.quote(principalCents: 100001, months: 3, ratePercent: 0, firstDueDate: first);
    expect(q.totalCents, 105000);
    expect(r.schedule.map((s) => s.instalmentCents), [33333, 33333, 33335]);
  });

  test('reducing balance charges each month on what is still owed', () {
    final flat = calc.quote(principalCents: 600000, months: 6, ratePercent: 5, firstDueDate: first);
    final reducing = calc.quote(principalCents: 600000, months: 6, ratePercent: 5, method: ChargeMethod.reducingBalance, firstDueDate: first);
    expect(flat.chargeCents, 30000);
    // 5% of 6000, 5000, 4000, 3000, 2000, 1000 rand = 1050 rand
    expect(reducing.chargeCents, 105000);
    expect(reducing.schedule.first.chargeCents, greaterThan(reducing.schedule.last.chargeCents));
  });

  test('due dates step monthly and clamp to month end', () {
    final q = calc.quote(principalCents: 50000, months: 3, ratePercent: 5, firstDueDate: DateTime(2027, 1, 31));
    expect(q.schedule.map((r) => r.dueDate), [DateTime(2027, 1, 31), DateTime(2027, 2, 28), DateTime(2027, 3, 31)]);
  });

  test('rejects invalid input', () {
    expect(() => calc.quote(principalCents: 0, months: 3, ratePercent: 5, firstDueDate: first), throwsArgumentError);
    expect(() => calc.quote(principalCents: 100, months: 0, ratePercent: 5, firstDueDate: first), throwsArgumentError);
    expect(() => calc.quote(principalCents: 100, months: 1, ratePercent: -1, firstDueDate: first), throwsArgumentError);
  });
}
