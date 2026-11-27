import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../features/auth/data/http_auth_repository.dart';
import '../../features/auth/data/mock_auth_repository.dart';
import '../../features/auth/domain/auth_repository.dart';
import '../../features/community/data/http_community_repository.dart';
import '../../features/community/data/mock_community_repository.dart';
import '../../features/community/domain/community_repository.dart';
import '../../features/contribute/data/http_contribution_repository.dart';
import '../../features/contribute/data/mock_contribution_repository.dart';
import '../../features/contribute/domain/contribution_repository.dart';
import '../../features/governance/data/http_governance_repository.dart';
import '../../features/governance/data/mock_governance_repository.dart';
import '../../features/governance/domain/governance_repository.dart';
import '../../features/groups/data/http_group_repository.dart';
import '../../features/groups/data/mock_group_repository.dart';
import '../../features/groups/domain/group_repository.dart';
import '../../features/home/data/http_home_repository.dart';
import '../../features/home/data/mock_home_repository.dart';
import '../../features/home/domain/home_repository.dart';
import '../../features/loans/data/http_loan_repository.dart';
import '../../features/loans/data/mock_loan_repository.dart';
import '../../features/loans/domain/loan_repository.dart';
import '../../features/testnet/data/http_testnet_repository.dart';
import '../../features/testnet/data/mock_testnet_repository.dart';
import '../../features/testnet/domain/testnet_repository.dart';
import '../../features/vault/data/http_vault_repository.dart';
import '../../features/vault/data/mock_vault_repository.dart';
import '../../features/vault/domain/vault_repository.dart';
import '../../shared/data/mock_backend.dart';
import '../network/api_client.dart';
import '../state/session_controller.dart';

/// Build-time switches. The app talks to the real API by default:
///   flutter run --dart-define=API_BASE_URL=https://api.example.co.za/api
/// Demo data (developers and offline UI work only — never release builds):
///   flutter run --dart-define=USE_MOCK_API=true
const bool kUseMockApi = bool.fromEnvironment('USE_MOCK_API', defaultValue: false);
const String kApiBaseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: 'http://10.0.2.2:4000/api');

final secureStorageProvider = Provider<FlutterSecureStorage>((ref) => const FlutterSecureStorage());

final mockBackendProvider = Provider<MockBackend>((ref) => MockBackend.instance);

// Explicit types break the analyzer's inference cycle
// (apiClient -> authRepository -> sessionController -> apiClient). The cycle is
// only lazy at runtime: onUnauthorized reads the session controller on demand.
final Provider<ApiClient> apiClientProvider = Provider<ApiClient>((ref) {
  final storage = ref.watch(secureStorageProvider);
  return ApiClient(
    baseUrl: kApiBaseUrl,
    tokenProvider: () => HttpAuthRepository.readToken(storage),
    // An expired access token is refreshed once before the user is logged out.
    refreshSession: () => HttpAuthRepository.refreshTokens(storage, kApiBaseUrl),
    // Read lazily at call time (not during build) to avoid a provider cycle.
    onUnauthorized: () => ref.read(sessionControllerProvider).markExpired(),
  );
});

final Provider<AuthRepository> authRepositoryProvider = Provider<AuthRepository>((ref) => kUseMockApi
    ? MockAuthRepository(ref.watch(mockBackendProvider))
    : HttpAuthRepository(ref.watch(apiClientProvider), ref.watch(secureStorageProvider)));

final groupRepositoryProvider = Provider<GroupRepository>((ref) =>
    kUseMockApi ? MockGroupRepository(ref.watch(mockBackendProvider)) : HttpGroupRepository(ref.watch(apiClientProvider)));

final homeRepositoryProvider = Provider<HomeRepository>((ref) =>
    kUseMockApi ? MockHomeRepository(ref.watch(mockBackendProvider)) : HttpHomeRepository(ref.watch(apiClientProvider)));

final vaultRepositoryProvider = Provider<VaultRepository>((ref) =>
    kUseMockApi ? MockVaultRepository(ref.watch(mockBackendProvider)) : HttpVaultRepository(ref.watch(apiClientProvider)));

final contributionRepositoryProvider = Provider<ContributionRepository>((ref) => kUseMockApi
    ? MockContributionRepository(ref.watch(mockBackendProvider))
    : HttpContributionRepository(ref.watch(apiClientProvider)));

final loanRepositoryProvider = Provider<LoanRepository>((ref) =>
    kUseMockApi ? MockLoanRepository(ref.watch(mockBackendProvider)) : HttpLoanRepository(ref.watch(apiClientProvider)));

final communityRepositoryProvider = Provider<CommunityRepository>((ref) => kUseMockApi
    ? MockCommunityRepository(ref.watch(mockBackendProvider))
    : HttpCommunityRepository(ref.watch(apiClientProvider)));

final governanceRepositoryProvider = Provider<GovernanceRepository>((ref) => kUseMockApi
    ? MockGovernanceRepository(ref.watch(mockBackendProvider))
    : HttpGovernanceRepository(ref.watch(apiClientProvider)));

final testnetRepositoryProvider = Provider<TestnetRepository>((ref) =>
    kUseMockApi ? MockTestnetRepository(ref.watch(mockBackendProvider)) : HttpTestnetRepository(ref.watch(apiClientProvider)));
