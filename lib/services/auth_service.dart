import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:app_links/app_links.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

import 'api_config.dart';

class EfbsUser {
  const EfbsUser({
    required this.uid,
    required this.displayName,
    required this.role,
    this.discordUsername = '',
    this.avatarUrl = '',
    this.customAvatar = false,
  });

  final String uid;
  final String displayName;
  final String role;
  final String discordUsername;
  final String avatarUrl;
  final bool customAvatar;

  static String _resolveImageUrl(dynamic value) {
    final raw = (value ?? '').toString();
    if (raw.isEmpty) return '';

    final uri = Uri.tryParse(raw);
    if (uri == null || !uri.hasAuthority || uri.host != 'endfieldbp.test') {
      return raw;
    }

    // Laravel may return an absolute local URL. Rewrite only its origin to
    // the same public host used by the mobile API, preserving the image path.
    final publicApi = Uri.parse(ApiConfig.baseUrl);
    return uri.replace(
      scheme: publicApi.scheme,
      host: publicApi.host,
      port: publicApi.hasPort ? publicApi.port : null,
    ).toString();
  }

  factory EfbsUser.fromJson(Map<String, dynamic> json) => EfbsUser(
        uid: (json['uid'] ?? '').toString(),
        displayName:
            (json['display_name'] ?? json['name'] ?? 'Operator').toString(),
        role: (json['role'] ?? 'user').toString(),
        discordUsername: (json['discord_username'] ?? '').toString(),
        avatarUrl: _resolveImageUrl(
          json['avatar_url'] ?? json['discord_avatar'],
        ),
        customAvatar: json['custom_avatar'] == true || json['custom_avatar'] == 1,
      );
}

class EfbsAuthService {
  EfbsAuthService._();
  static final EfbsAuthService instance = EfbsAuthService._();

  static const _storage = FlutterSecureStorage();
  static const _tokenKey = 'efbs_api_token';

  // MobileAuthController returns efbs://auth?code=... (no /callback path).
  static final Uri _callbackUri = Uri.parse('efbs://auth');
  final AppLinks _links = AppLinks();

  bool _isCallback(Uri uri) =>
      uri.scheme == _callbackUri.scheme &&
      uri.host == _callbackUri.host &&
      (uri.path.isEmpty || uri.path == '/');

  Future<EfbsUser?> restoreSession() async {
    final token = await _storage.read(key: _tokenKey);
    if (token == null || token.isEmpty) return null;
    try {
      return await _me(token);
    } catch (_) {
      await _storage.delete(key: _tokenKey);
      return null;
    }
  }

  Future<EfbsUser> signInWithDiscord() async {
    final completer = Completer<Uri>();
    final subscription = _links.uriLinkStream.listen((uri) {
      if (_isCallback(uri) && !completer.isCompleted) {
        completer.complete(uri);
      }
    });

    try {
      final initial = await _links.getInitialLink();
      if (initial != null && _isCallback(initial) && !completer.isCompleted) {
        completer.complete(initial);
      }

      // ApiConfig.baseUrl already includes /api.
      final loginUrl = Uri.parse('${ApiConfig.baseUrl}/auth/discord');
      if (!await launchUrl(loginUrl, mode: LaunchMode.externalApplication)) {
        throw Exception('Tidak dapat membuka browser untuk Discord OAuth.');
      }

      final callback =
          await completer.future.timeout(const Duration(minutes: 3));
      final code = callback.queryParameters['code'];
      if (code == null || code.isEmpty) {
        throw Exception(
          callback.queryParameters['error'] ?? 'Kode login tidak ditemukan.',
        );
      }

      final response = await http
          .post(
            Uri.parse('${ApiConfig.baseUrl}/auth/exchange'),
            headers: const {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({'code': code}),
          )
          .timeout(const Duration(seconds: 20));

      final decoded = jsonDecode(utf8.decode(response.bodyBytes));

      if (response.statusCode < 200 || response.statusCode >= 300) {
        final message = decoded is Map
            ? (decoded['message'] ?? decoded['error'] ?? 'Login gagal.')
                .toString()
            : 'Login gagal (HTTP ${response.statusCode}).';
        throw Exception(message);
      }

      if (decoded is! Map<String, dynamic>) {
        throw FormatException(
          'Respons exchange bukan objek JSON (HTTP ${response.statusCode}).',
        );
      }

      // Support both a direct Laravel response {token, user} and an API
      // envelope {data: {token, user}}.
      final payload = decoded['data'] is Map<String, dynamic>
          ? decoded['data'] as Map<String, dynamic>
          : decoded;

      final token = (payload['token'] ??
              payload['access_token'] ??
              payload['plainTextToken'] ??
              '')
          .toString();
      final rawUser = payload['user'] ?? payload['profile'];
      final userJson = rawUser is Map<String, dynamic>
          ? rawUser
          : rawUser is Map
              ? Map<String, dynamic>.from(rawUser)
              : null;

      if (token.isEmpty || userJson == null) {
        // Deliberately report keys and types only; never print the token.
        final keys = payload.keys.join(', ');
        throw FormatException(
          'Respons exchange belum lengkap. HTTP ${response.statusCode}; '
          'keys: [$keys]; token: ${token.isEmpty ? "kosong" : "ada"}; '
          'user: ${userJson == null ? "tidak ada/format salah" : "ada"}.',
        );
      }

      await _storage.write(key: _tokenKey, value: token);
      return EfbsUser.fromJson(userJson);
    } finally {
      await subscription.cancel();
    }
  }

  Future<EfbsUser> _me(String token) async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/me'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    ).timeout(const Duration(seconds: 20));

    if (response.statusCode != 200) {
      throw Exception('Sesi tidak berlaku.');
    }
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    final user = decoded is Map<String, dynamic>
        ? (decoded['user'] ?? decoded)
        : null;
    if (user is! Map<String, dynamic>) {
      throw const FormatException('Profil tidak valid.');
    }
    return EfbsUser.fromJson(user);
  }

  Future<EfbsUser> updateProfile({String? displayName, File? avatarFile}) async {
    final token = await _storage.read(key: _tokenKey);
    if (token == null || token.isEmpty) {
      throw Exception('Silakan login kembali untuk mengubah profil.');
    }

    final request = http.MultipartRequest(
      'POST',
      Uri.parse('${ApiConfig.baseUrl}/me'),
    )
      ..headers['Accept'] = 'application/json'
      ..headers['Authorization'] = 'Bearer $token'
      ..fields['_method'] = 'PUT';

    if (displayName != null) request.fields['display_name'] = displayName;
    if (avatarFile != null) {
      request.files.add(await http.MultipartFile.fromPath('avatar', avatarFile.path));
    }

    final streamed = await request.send().timeout(const Duration(seconds: 45));
    final response = await http.Response.fromStream(streamed);
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = decoded is Map ? (decoded['message'] ?? 'Gagal memperbarui profil.').toString() : 'Gagal memperbarui profil.';
      throw Exception(message);
    }

    final raw = decoded is Map ? (decoded['user'] ?? decoded['data']?['user']) : null;
    if (raw is! Map) throw const FormatException('Respons profil tidak valid.');
    return EfbsUser.fromJson(Map<String, dynamic>.from(raw));
  }

  Future<void> signOut() async {
    final token = await _storage.read(key: _tokenKey);
    if (token != null) {
      try {
        await http.post(
          Uri.parse('${ApiConfig.baseUrl}/logout'),
          headers: {
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
          },
        );
      } catch (_) {
        // The local token is cleared even when the server is unreachable.
      }
    }
    await _storage.delete(key: _tokenKey);
  }
}
