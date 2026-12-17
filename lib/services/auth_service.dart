import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import 'api_config.dart';

class AuthService {
  AuthService._();

  static const String _tokenKey = 'efbs_mobile_token';

  static Future<bool> openDiscordLogin() {
    final uri = Uri.parse('${ApiConfig.baseUrl}/auth/discord');
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  static Future<Map<String, dynamic>> exchangeCode(String code) async {
    final response = await http
        .post(
          Uri.parse('${ApiConfig.baseUrl}/auth/exchange'),
          headers: const {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({'code': code}),
        )
        .timeout(const Duration(seconds: 25));

    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = decoded is Map<String, dynamic>
          ? decoded['message']?.toString()
          : null;
      throw Exception(message ?? 'Discord login failed (HTTP ${response.statusCode}).');
    }

    if (decoded is! Map<String, dynamic> ||
        decoded['token'] is! String ||
        (decoded['token'] as String).isEmpty) {
      throw const FormatException('Unexpected login response from server.');
    }

    final token = decoded['token'] as String;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    return decoded;
  }

  static Future<String?> savedToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  static Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  static Future<void> logout(String? token) async {
    if (token != null && token.isNotEmpty) {
      try {
        await http.post(
          Uri.parse('${ApiConfig.baseUrl}/logout'),
          headers: {
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
          },
        ).timeout(const Duration(seconds: 10));
      } catch (_) {
        // Always clear the local token even if the server is unreachable.
      }
    }
    await clearToken();
  }
}
