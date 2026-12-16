import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiException implements Exception {
  final int statusCode;
  final String message;
  /// The server's JSON error body, when it sent one (e.g. `code`, `attempts_left`).
  final Map<String, dynamic>? body;
  const ApiException(this.statusCode, this.message, [this.body]);
  /// Machine-readable error code from the body, if any.
  String? get code => body?['code'] as String?;
  @override
  String toString() => message;
}

class ApiClient {
  final String baseUrl;
  final String? token;
  final Duration timeout;

  ApiClient({
    required this.baseUrl,
    this.token,
    this.timeout = const Duration(seconds: 10),
  });

  String get _base {
    final url = baseUrl.endsWith('/') ? baseUrl.substring(0, baseUrl.length - 1) : baseUrl;
    return '$url/api/v1';
  }

  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    if (token != null) 'Authorization': 'Bearer $token',
  };

  Future<dynamic> get(String path) async {
    final res = await http
        .get(Uri.parse('$_base$path'), headers: _headers)
        .timeout(timeout);
    return _handle(res);
  }

  Future<dynamic> post(String path, [Object? body]) async {
    final res = await http
        .post(Uri.parse('$_base$path'), headers: _headers,
            body: body != null ? jsonEncode(body) : null)
        .timeout(timeout);
    return _handle(res);
  }

  Future<dynamic> put(String path, Object body) async {
    final res = await http
        .put(Uri.parse('$_base$path'), headers: _headers, body: jsonEncode(body))
        .timeout(timeout);
    return _handle(res);
  }

  Future<dynamic> patch(String path, Object body) async {
    final res = await http
        .patch(Uri.parse('$_base$path'), headers: _headers, body: jsonEncode(body))
        .timeout(timeout);
    return _handle(res);
  }

  Future<dynamic> delete(String path) async {
    final res = await http
        .delete(Uri.parse('$_base$path'), headers: _headers)
        .timeout(timeout);
    return _handle(res);
  }

  dynamic _handle(http.Response res) {
    if (res.statusCode >= 200 && res.statusCode < 300) {
      if (res.body.isEmpty) return null;
      return jsonDecode(res.body);
    }
    String message = 'Request failed (${res.statusCode})';
    Map<String, dynamic>? body;
    try {
      body = Map<String, dynamic>.from(jsonDecode(res.body) as Map);
      message = (body['error'] as String?) ?? message;
    } catch (_) {}
    if (res.statusCode == 401) throw const UnauthorizedException();
    throw ApiException(res.statusCode, message, body);
  }
}

class UnauthorizedException extends ApiException {
  const UnauthorizedException() : super(401, 'Session expired. Please sign in again.');
}

/// Which flavour of ScreenGuard server an address points at.
///
/// Not a version split: cloud and community version on separate axes, so the
/// number tells you nothing. Which endpoints answer is the structural fact.
enum ServerKind { community, cloud }

/// Hosted ScreenGuard Cloud. Fixed, so the cloud path needs no typed address.
const cloudServerUrl = 'https://api.screenguard.cc';

/// Confirms [baseUrl] speaks the ScreenGuard API, and reports which flavour.
///
/// `/version` is asked first: both modern servers answer it (community since
/// v0.10.2, cloud since its first release). `/auth/status` is the fallback for
/// community servers older than that — a shrinking set — and doubles as the
/// classifier, since it is community-only by construction: it reads the public
/// admin table, which multi-tenant cloud does not have and never will.
///
/// Pass [assume] when the flavour is known up front (the cloud button), which
/// also skips the classifying request. Unknown or ambiguous means community —
/// the safe default, since only community can be set up from the app — but a
/// transport failure propagates rather than persisting a guess.
///
/// Each answer must carry its ScreenGuard field (`version`, `setup_needed`), so
/// another service on the port that happens to answer 200 is not taken for a
/// server; that matters most for discovery, which probes hosts nobody typed.
Future<ServerKind> probeScreenGuardServer(
  String baseUrl, {
  ServerKind? assume,
  Duration timeout = const Duration(seconds: 10),
}) async {
  final client = ApiClient(baseUrl: baseUrl, timeout: timeout);
  final dynamic version;
  try {
    version = await client.get('/version');
  } on ApiException {
    _requireField(await client.get('/auth/status'), 'setup_needed');
    return ServerKind.community;
  }
  _requireField(version, 'version');
  if (assume != null) return assume;
  try {
    await client.get('/auth/status');
  } on ApiException catch (e) {
    if (e.statusCode == 404) return ServerKind.cloud;
  }
  return ServerKind.community;
}

void _requireField(dynamic body, String field) {
  if (body is! Map || !body.containsKey(field)) {
    throw const FormatException('Not a ScreenGuard server');
  }
}
