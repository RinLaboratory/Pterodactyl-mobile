import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/services/auth_session_service.dart';
import '../../features/auth/services/cloudflare_access_service.dart';
import '../../features/credentials/credential_manager.dart';
import '../../features/credentials/models/credential_models.dart';
import '../../features/dashboard/dashboard_service.dart';
import '../http/secure_cookie_store.dart';
import '../storage/secure_json_store.dart';

final secureStorageProvider = Provider<FlutterSecureStorage>((ref) {
  return const FlutterSecureStorage();
});

final secureJsonStoreProvider = Provider<SecureJsonStore>((ref) {
  return SecureJsonStore(ref.watch(secureStorageProvider));
});

final secureCookieStoreProvider = Provider<SecureCookieStore>((ref) {
  return SecureCookieStore(ref.watch(secureJsonStoreProvider));
});

final credentialManagerProvider = Provider<CredentialManager>((ref) {
  return CredentialManager(ref.watch(secureJsonStoreProvider));
});

final cloudflareAccessServiceProvider = Provider<CloudflareAccessService>((
  ref,
) {
  return CloudflareAccessService(
    cookieStore: ref.watch(secureCookieStoreProvider),
  );
});

final authSessionServiceProvider = Provider<AuthSessionService>((ref) {
  return AuthSessionService(
    credentialManager: ref.watch(credentialManagerProvider),
    cookieStore: ref.watch(secureCookieStoreProvider),
    cloudflareAccess: ref.watch(cloudflareAccessServiceProvider),
  );
});

final dashboardServiceProvider = Provider<DashboardService>((ref) {
  return DashboardService(ref.watch(secureCookieStoreProvider));
});

final activeAccountProvider = FutureProvider<ActiveAccount?>((ref) {
  return ref.watch(credentialManagerProvider).activeAccount();
});
