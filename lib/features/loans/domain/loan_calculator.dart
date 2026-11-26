/// Pure loan maths, mirrored by the backend (which is the source of truth).
///
/// Flat charge: the service charge is worked out once on the amount borrowed
/// and spread evenly over the instalments.
/// Reducing balance: each month's charge is [ratePercent] of the balance still
/// owed at the start of that month (principal repaid in equal parts).
library;

enum ChargeMethod { flat, reducingBalance }

class ScheduleRow {
  const ScheduleRow({
    required this.number,
    required this.dueDate,
    required this.instalmentCents,
    required this.principalCents,
    required this.chargeCents,
    required this.balanceAfterCents,
  });

  final int number;
  final DateTime dueDate;
  final int instalmentCents;
  final int principalCents;
  final int chargeCents;

  /// Total still owed (principal + remaining charge) after this payment.
  final int balanceAfterCents;
}

class LoanQuote {
  const LoanQuote({
    required this.principalCents,
    required this.chargeCents,
    required this.totalCents,
    required this.instalmentCents,
    required this.schedule,
  });

  final int principalCents;
  final int chargeCents;
  final int totalCents;

  /// The regular instalment (the first one for reducing-balance loans).
  final int instalmentCents;
  final List<ScheduleRow> schedule;
}

class LoanCalculator {
  const LoanCalculator();

  static const allowedMonths = [1, 2, 3, 6, 12];

  LoanQuote quote({
    required int principalCents,
    required int months,
    required double ratePercent,
    ChargeMethod method = ChargeMethod.flat,
    required DateTime firstDueDate,
  }) {
    if (principalCents <= 0) throw ArgumentError.value(principalCents, 'principalCents', 'must be positive');
    if (months <= 0) throw ArgumentError.value(months, 'months', 'must be positive');
    if (ratePercent < 0) throw ArgumentError.value(ratePercent, 'ratePercent', 'cannot be negative');

    final principalParts = _split(principalCents, months);
    final List<int> instalments;
    final List<int> charges;
    switch (method) {
      case ChargeMethod.flat:
        // Equal instalments of the total; the last one absorbs rounding.
        final total = principalCents + _percentOf(principalCents, ratePercent);
        instalments = _split(total, months);
        charges = [for (var i = 0; i < months; i++) instalments[i] - principalParts[i]];
      case ChargeMethod.reducingBalance:
        charges = _reducingCharges(principalParts, principalCents, ratePercent);
        instalments = [for (var i = 0; i < months; i++) principalParts[i] + charges[i]];
    }
    final totalCharge = charges.fold<int>(0, (a, b) => a + b);
    final total = principalCents + totalCharge;

    final rows = <ScheduleRow>[];
    var owed = total;
    for (var i = 0; i < months; i++) {
      final instalment = instalments[i];
      owed -= instalment;
      rows.add(ScheduleRow(
        number: i + 1,
        dueDate: _addMonths(firstDueDate, i),
        instalmentCents: instalment,
        principalCents: principalParts[i],
        chargeCents: charges[i],
        balanceAfterCents: owed,
      ));
    }
    assert(owed == 0, 'schedule must repay the total exactly');

    return LoanQuote(
      principalCents: principalCents,
      chargeCents: totalCharge,
      totalCents: total,
      instalmentCents: rows.first.instalmentCents,
      schedule: rows,
    );
  }

  /// Splits [cents] into [parts] equal amounts; the last part absorbs rounding.
  static List<int> _split(int cents, int parts) {
    final base = cents ~/ parts;
    return [for (var i = 0; i < parts; i++) i == parts - 1 ? cents - base * (parts - 1) : base];
  }

  static int _percentOf(int cents, double percent) => (cents * percent / 100).round();

  static List<int> _reducingCharges(List<int> principalParts, int principal, double ratePercent) {
    var balance = principal;
    final out = <int>[];
    for (final part in principalParts) {
      out.add(_percentOf(balance, ratePercent));
      balance -= part;
    }
    return out;
  }

  static DateTime _addMonths(DateTime d, int months) {
    final y = d.year + (d.month - 1 + months) ~/ 12;
    final m = (d.month - 1 + months) % 12 + 1;
    final lastDay = DateTime(y, m + 1, 0).day;
    return DateTime(y, m, d.day > lastDay ? lastDay : d.day);
  }
}
