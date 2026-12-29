import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'api_client.dart';
import 'auth_provider.dart';
import 'models.dart';

final dashboardProvider =
    FutureProvider.autoDispose<(List<ProfileSummary>, int)>((ref) async {
  final client = ref.watch(apiClientProvider);
  final data = await client.get('/dashboard') as Map<String, dynamic>;
  final profiles = ((data['profiles'] as List?) ?? [])
      .map((p) => ProfileSummary.fromJson(p as Map<String, dynamic>))
      .toList();
  final pending = (data['pending_agents'] as int?) ?? 0;
  return (profiles, pending);
});

final profileDetailProvider =
    FutureProvider.autoDispose.family<Profile, String>((ref, id) async {
  final client = ref.watch(apiClientProvider);
  final data = await client.get('/profiles/$id') as Map<String, dynamic>;
  return Profile.fromJson(data);
});

final profileStatusProvider =
    FutureProvider.autoDispose.family<ProfileStatus, String>((ref, id) async {
  final client = ref.watch(apiClientProvider);
  final data =
      await client.get('/profiles/$id/status') as Map<String, dynamic>;
  return ProfileStatus.fromJson(data);
});

final profilesListProvider =
    FutureProvider.autoDispose<List<ProfileSummary>>((ref) async {
  final client = ref.watch(apiClientProvider);
  final data = await client.get('/profiles') as Map<String, dynamic>;
  return ((data['profiles'] as List?) ?? [])
      .map((p) => ProfileSummary.fromJson(p as Map<String, dynamic>))
      .toList();
});

final agentsProvider =
    FutureProvider.autoDispose<List<Agent>>((ref) async {
  final client = ref.watch(apiClientProvider);
  final data = await client.get('/agents') as Map<String, dynamic>;
  return ((data['agents'] as List?) ?? [])
      .map((a) => Agent.fromJson(a as Map<String, dynamic>))
      .toList();
});

final agentDetailProvider =
    FutureProvider.autoDispose.family<Agent, String>((ref, id) async {
  final client = ref.watch(apiClientProvider);
  final data = await client.get('/agents/$id') as Map<String, dynamic>;
  return Agent.fromJson(data);
});

final agentUsersProvider =
    FutureProvider.autoDispose.family<List<AgentUser>, String>((ref, id) async {
  final client = ref.watch(apiClientProvider);
  final data =
      await client.get('/agents/$id/users') as Map<String, dynamic>;
  return ((data['users'] as List?) ?? [])
      .map((u) => AgentUser.fromJson(u as Map<String, dynamic>))
      .toList();
});

final blockedDomainsProvider =
    FutureProvider.autoDispose.family<List<BlockedDomain>, String>((ref, profileId) async {
  final client = ref.watch(apiClientProvider);
  final data =
      await client.get('/profiles/$profileId/blocked-domains') as Map<String, dynamic>;
  return ((data['blocked_domains'] as List?) ?? [])
      .map((d) => BlockedDomain.fromJson(d as Map<String, dynamic>))
      .toList();
});

/// Servers before the apps feature (#27) answer 404: the app then hides apps.
Future<Map<String, dynamic>?> _getOrNull(ApiClient client, String path) async {
  try {
    return await client.get(path) as Map<String, dynamic>;
  } on ApiException catch (e) {
    if (e.statusCode == 404) return null;
    rethrow;
  }
}

final appsBoardProvider =
    FutureProvider.autoDispose.family<AppsBoard?, String>((ref, profileId) async {
  final data =
      await _getOrNull(ref.watch(apiClientProvider), '/profiles/$profileId/apps');
  return data == null ? null : AppsBoard.fromJson(data);
});

final appApprovalsProvider =
    FutureProvider.autoDispose.family<AppApprovals?, String>((ref, profileId) async {
  final data = await _getOrNull(
      ref.watch(apiClientProvider), '/profiles/$profileId/app-approvals');
  return data == null ? null : AppApprovals.fromJson(data);
});

final appRequestsProvider = FutureProvider.autoDispose<List<AppRequest>>(
    (ref) => fetchAppRequests(ref.watch(apiClientProvider)));

/// Parsed `GET /time-requests`; servers without them (ScreenGuard Cloud, and
/// community before #23) answer 404, which reads as none.
Future<List<TimeRequest>> fetchTimeRequests(ApiClient client) async {
  final data = await _getOrNull(client, '/time-requests');
  return ((data?['requests'] as List?) ?? const [])
      .map((r) => TimeRequest.fromJson(r as Map<String, dynamic>))
      .toList();
}

/// Parsed `GET /app-requests` (none on servers without apps).
Future<List<AppRequest>> fetchAppRequests(ApiClient client) async {
  final data = await _getOrNull(client, '/app-requests');
  return ((data?['requests'] as List?) ?? const [])
      .map((r) => AppRequest.fromJson(r as Map<String, dynamic>))
      .toList();
}

final timeRequestsProvider = FutureProvider.autoDispose<List<TimeRequest>>(
    (ref) => fetchTimeRequests(ref.watch(apiClientProvider)));
