import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stokvelx/core/formatting/money.dart';
import 'package:stokvelx/core/state/privacy.dart';
import 'package:stokvelx/core/widgets/money_text.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers.dart';

void main() {
  testWidgets('privacy toggle hides every rand amount and persists', (tester) async {
    final container = await pumpSx(
      tester,
      const Scaffold(
        body: Column(children: [MoneyText(18425000), MoneyText(-900000, signed: true), MoneyText(50000, mutedCents: true)]),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('R184,250.00'), findsOneWidget);
    expect(find.text('−R9,000.00'), findsOneWidget);

    await container.read(hideAmountsProvider.notifier).toggle();
    await tester.pump();

    expect(find.text(maskedZar), findsNWidgets(3));
    expect(find.textContaining('184,250'), findsNothing);
    expect((await SharedPreferences.getInstance()).getBool('sx_hide_amounts'), isTrue);

    await container.read(hideAmountsProvider.notifier).toggle();
    await tester.pump();
    expect(find.text('R184,250.00'), findsOneWidget);
  });
}
