import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/join_group_screen.dart';
import '../../features/auth/domain/registration_draft.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/auth/presentation/splash_screen.dart';
import '../../features/auth/presentation/verify_phone_screen.dart';
import '../../features/auth/presentation/welcome_screen.dart';
import '../../features/community/presentation/community_screen.dart';
import '../../features/contribute/presentation/contribute_screen.dart';
import '../../features/governance/presentation/governance_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/loans/presentation/loans_screen.dart';
import '../../features/more/presentation/more_screen.dart';
import '../../features/testnet/presentation/receipt_screen.dart';
import '../../features/vault/presentation/vault_screen.dart';
import '../state/session_controller.dart';
import 'app_shell.dart';

abstract final class Routes {
  static const splash = '/splash';
  static const welcome = '/welcome';
  static const login = '/login';
  static const register = '/register';
  static const verifyPhone = '/verify-phone';
  static const join = '/join';
  static const home = '/home';
  static const vault = '/vault';
  static const community = '/community';
  static const loans = '/loans';
  static const more = '/more';
  static const contribute = '/contribute';
  static String governance(String proposalId) => '/governance/$proposalId';
  static String receipt(String txHash) => '/receipt/$txHash';
}

final _rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');

const _publicRoutes = {Routes.welcome, Routes.login, Routes.join, Routes.register, Routes.verifyPhone};

/// Screens only for people who are not signed in yet.
const _signedOutOnly = {Routes.splash, Routes.welcome, Routes.login, Routes.register, Routes.verifyPhone};

final routerProvider = Provider<GoRouter>((ref) {
  // read, not watch: the router must not be rebuilt on every session change;
  // refreshListenable re-runs the redirect instead.
  final session = ref.read(sessionControllerProvider);

  return GoRouter(
    navigatorKey: _rootKey,
    initialLocation: Routes.splash,
    refreshListenable: session,
    redirect: (context, state) {
      final loc = state.matchedLocation;
      switch (session.phase) {
        case SessionPhase.unknown:
          return loc == Routes.splash ? null : Routes.splash;
        case SessionPhase.signedOut:
          if (loc == Routes.splash) return Routes.welcome;
          // Verify needs a sign-up in progress (the number the code went to).
          if (loc == Routes.verifyPhone && ref.read(registrationDraftProvider)?.awaitingCode != true) return Routes.register;
          // Auth guard: unauthenticated users never reach the shell.
          return _publicRoutes.contains(loc) ? null : Routes.login;
        case SessionPhase.signedIn:
          if (_signedOutOnly.contains(loc)) return Routes.home;
          return null;
      }
    },
    routes: [
      GoRoute(path: Routes.splash, builder: (_, __) => const SplashScreen()),
      GoRoute(path: Routes.welcome, builder: (_, __) => const WelcomeScreen()),
      GoRoute(path: Routes.login, builder: (_, __) => const LoginScreen()),
      GoRoute(path: Routes.register, builder: (_, __) => const RegisterScreen()),
      GoRoute(path: Routes.verifyPhone, builder: (_, __) => const VerifyPhoneScreen()),
      GoRoute(path: Routes.join, parentNavigatorKey: _rootKey, builder: (_, __) => const JoinGroupScreen()),
      GoRoute(path: Routes.contribute, parentNavigatorKey: _rootKey, builder: (_, __) => const ContributeScreen()),
      GoRoute(
        path: '/governance/:proposalId',
        parentNavigatorKey: _rootKey,
        builder: (_, s) => GovernanceScreen(proposalId: s.pathParameters['proposalId']!),
      ),
      GoRoute(
        path: '/receipt/:txHash',
        parentNavigatorKey: _rootKey,
        builder: (_, s) => ReceiptScreen(txHash: s.pathParameters['txHash']!),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [GoRoute(path: Routes.home, builder: (_, __) => const HomeScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: Routes.vault, builder: (_, __) => const VaultScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: Routes.community, builder: (_, __) => const CommunityScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: Routes.loans, builder: (_, __) => const LoansScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: Routes.more, builder: (_, __) => const MoreScreen())]),
        ],
      ),
    ],
  );
});
