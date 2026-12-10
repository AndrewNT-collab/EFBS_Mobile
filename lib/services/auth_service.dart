import 'dart:async';
import 'dart:convert';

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
  });

  final String uid;
  final String displayName;
  final String role;
  final String discordUsername;
  final String avatarUrl;

  factory EfbsUser.fromJson(Map<String, dynamic> json) => EfbsUser(
    uid: (json['uid'] ?? '').toString(),
    displayName: (json['display_name'] ?? json['name'] ?? 'Operator').toString(),
    role: (json['role'] ?? 'user').toString(),
    discordUsername: (json['discord_username'] ?? '').toString(),
    avatarUrl: (json['avatar_url'] ?? json['discord_avatar'] ?? '').toString(),
  );
}

class EfbsAuthService {
  EfbsAuthService._();
  static final EfbsAuthService instance = EfbsAuthService._();

  static const _storage = FlutterSecureStorage();
  static const _tokenKey = 'efbs_api_token';
  static const _callback = 'efbs://auth/callback';
  final _links = AppLinks();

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
    final callbackUri = Uri.parse(_callback);
    final completer = Completer<Uri>();
    StreamSubscription<Uri>? subscription;
    subscription = _links.uriLinkStream.listen((uri) {
      if (uri.scheme == callbackUri.scheme &&
          uri.host == callbackUri.host &&
          uri.path == callbackUri.path &&
          !completer.isCompleted) {
        completer.complete(uri);
      }
    });

    try {
      final initial = await _links.getInitialLink();
      if (initial != null && initial.scheme == callbackUri.scheme &&
          initial.host == callbackUri.host && initial.path == callbackUri.path) {
        if (!completer.isCompleted) completer.complete(initial);
      }

      final loginUrl = Uri.parse('${ApiConfig.baseUrl.replaceFirst('/api', '')}/auth/discord/mobile');
      if (!await launchUrl(loginUrl, mode: LaunchMode.externalApplication)) {
        throw Exception('Tidak dapat membuka browser untuk Discord OAuth.');
      }

      final callback = await completer.future.timeout(const Duration(minutes: 3));
      final code = callback.queryParameters['code'];
      if (code == null || code.isEmpty) {
        throw Exception(callback.queryParameters['error'] ?? 'Kode login tidak ditemukan.');
      }

      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/auth/exchange'),
        headers: const {'Accept': 'application/json', 'Content-Type': 'application/json'},
        body: jsonEncode({'code': code}),
      ).timeout(const Duration(seconds: 20));

      final data = jsonDecode(utf8.decode(response.bodyBytes));
      if (response.statusCode < 200 || response.statusCode >= 300 || data is! Map<String, dynamic>) {
        throw Exception(data is Map ? (data['message'] ?? 'Login gagal').toString() : 'Login gagal.');
      }
      final token = (data['token'] ?? '').toString();
      final userJson = data['user'];
      if (token.isEmpty || userJson is! Map<String, dynamic>) {
        throw const FormatException('Respons autentikasi tidak lengkap.');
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
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
    ).timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) throw Exception('Sesi tidak berlaku.');
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    final user = decoded is Map<String, dynamic> ? (decoded['user'] ?? decoded) : null;
    if (user is! Map<String, dynamic>) throw const FormatException('Profil tidak valid.');
    return EfbsUser.fromJson(user);
  }

  Future<void> signOut() async {
    final token = await _storage.read(key: _tokenKey);
    if (token != null) {
      try {
        await http.post(Uri.parse('${ApiConfig.baseUrl}/logout'),
          headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'});
      } catch (_) {}
    }
    await _storage.delete(key: _tokenKey);
  }
}
