import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stokvelx/core/theme/app_theme.dart';
import 'package:stokvelx/core/theme/app_typography.dart';
import 'package:stokvelx/l10n/l10n.dart';

/// Pumps [child] inside the app theme and English localisations, with
/// provider overrides. No fonts are fetched in tests.
Future<ProviderContainer> pumpSx(WidgetTester tester, Widget child, {List<Override> overrides = const []}) async {
  AppText.useGoogleFonts = false;
  SharedPreferences.setMockInitialValues({});
  tester.view.physicalSize = const Size(390 * 3, 1400 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  final container = ProviderContainer(overrides: overrides);
  addTearDown(container.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(
    container: container,
    child: MaterialApp(
      theme: AppTheme.dark(),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    ),
  ));
  return container;
}
