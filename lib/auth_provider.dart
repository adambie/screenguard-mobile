import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'api_client.dart';
import 'notifications.dart';

class AuthState {
  final String? serverUrl;

  /// Which flavour the stored server is. Null on installs that connected
  /// before the kind was recorded — treated as community, the safe default.
  final ServerKind? serverKind;
  final String? token;
  final bool isLoading;

  const AuthState({this.serverUrl, this.serverKind, this.token, this.isLoading = false});

  bool get isLoggedIn => token != null;

  /// Cloud has no admin-creation endpoint, so the app can only sign in there.
  bool get isCloud => serverKind == ServerKind.cloud;

  AuthState _copy({
    Object? serverUrl = _s,
    Object? serverKind = _s,
    Object? token = _s,
    bool? isLoading,
  }) =>
      AuthState(
        serverUrl: serverUrl == _s ? this.serverUrl : serverUrl as String?,
        serverKind: serverKind == _s ? this.serverKind : serverKind as ServerKind?,
        token: token == _s ? this.token : token as String?,
        isLoading: isLoading ?? this.isLoading,
      );
}

ServerKind? _kindFromName(String? name) {
  for (final kind in ServerKind.values) {
    if (kind.name == name) return kind;
  }
  return null;
}

const _s = Object();

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(const AuthState(isLoading: true)) {
    _init();
  }

  static const _storage = FlutterSecureStorage();
  bool _relogging = false;

  Future<void> _init() async {
    final prefs = await SharedPreferences.getInstance();
    final serverUrl = prefs.getString('server_url');
    final serverKind = _kindFromName(prefs.getString('server_kind'));
    final token = await _readToken();
    state = AuthState(serverUrl: serverUrl, serverKind: serverKind, token: token);
  }

  /// After a restore from an Android backup the encrypted values can come
  /// back without the Keystore key that opens them, and every read throws.
  /// Treat that as signed out: wipe the unreadable values so the parent
  /// signs in again on the same server instead of hanging on the spinner.
  Future<String?> _readToken() async {
    try {
      return await _storage.read(key: 'auth_token');
    } catch (_) {
      try {
        await _storage.deleteAll();
      } catch (_) {}
      return null;
    }
  }

  Future<void> setServerUrl(String url, ServerKind kind) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('server_url', url);
    await prefs.setString('server_kind', kind.name);
    state = state._copy(serverUrl: url, serverKind: kind, token: null);
  }

  Future<void> clearServerUrl() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('server_url');
    await prefs.remove('server_kind');
    await _storage.deleteAll();
    await stopBackgroundChecks(forgetShown: true);
    state = const AuthState();
  }

  Future<void> login(String username, String password, String token) async {
    await _storage.write(key: 'auth_token', value: token);
    await _storage.write(key: 'auth_username', value: username);
    await _storage.write(key: 'auth_password', value: password);
    state = state._copy(token: token);
  }

  Future<void> relogin() async {
    if (_relogging) return;
    _relogging = true;
    try {
      final token = await storedRelogin(state.serverUrl ?? 'http://localhost:8080');
      if (token == null) {
        await logout();
        return;
      }
      state = state._copy(token: token);
    } finally {
      _relogging = false;
    }
  }

  Future<void> logout() async {
    try {
      await _storage.deleteAll();
    } catch (_) {}
    await stopBackgroundChecks();
    state = AuthState(serverUrl: state.serverUrl, serverKind: state.serverKind);
  }
}

/// Signs in again with the stored username and password and stores the new
/// token; null (and nothing stored) when there are none or they are refused.
/// Also used by the background check, which has no [AuthNotifier].
Future<String?> storedRelogin(String serverUrl) async {
  const storage = FlutterSecureStorage();
  try {
    final username = await storage.read(key: 'auth_username');
    final password = await storage.read(key: 'auth_password');
    if (username == null || password == null) return null;
    final data = await ApiClient(baseUrl: serverUrl)
        .post('/auth/login', {'username': username, 'password': password}) as Map<String, dynamic>;
    final token = data['token'] as String;
    await storage.write(key: 'auth_token', value: token);
    return token;
  } catch (_) {
    return null;
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>(
  (ref) => AuthNotifier(),
);

final apiClientProvider = Provider<ApiClient>((ref) {
  final auth = ref.watch(authProvider);
  return ApiClient(
    baseUrl: auth.serverUrl ?? 'http://localhost:8080',
    token: auth.token,
  );
});
