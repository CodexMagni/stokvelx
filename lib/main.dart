import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app.dart';
import 'core/di/providers.dart';

Future<void> main() async {
  // Real users must never see demo data. A plain check, not an assert:
  // asserts are stripped from release builds.
  if (kReleaseMode && kUseMockApi) {
    throw StateError('Release builds cannot run with USE_MOCK_API=true.');
  }
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('en_ZA');
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: Color(0xFF12121A),
  ));
  runApp(const ProviderScope(child: StokvelXApp()));
}
