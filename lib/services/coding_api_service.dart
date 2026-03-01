import 'dart:convert';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/coding_profile_model.dart';

class CodingApiService {
  // Render free tier can take 30-60s to cold-start → use 65s timeout
  static const Duration _timeout = Duration(seconds: 65);

  // Deployed Render backend (used on real devices)
  static const String _deployedUrl = 'https://coding-proxy.onrender.com';

  String get _baseUrl {
    // 1. --dart-define=API_BASE_URL=... overrides everything
    const env = String.fromEnvironment('API_BASE_URL', defaultValue: '');
    if (env.isNotEmpty) {
      return env.endsWith('/') ? env.substring(0, env.length - 1) : env;
    }

    // 2. Web → localhost (dev only)
    if (kIsWeb) return 'http://localhost:3000';

    // 3. Android emulator in DEBUG → 10.0.2.2
    try {
      if (Platform.isAndroid && kDebugMode) return 'http://10.0.2.2:3000';
    } catch (_) {}

    // 4. Real device (release APK) → deployed Render
    return _deployedUrl;
  }

  String get _apiBase => '$_baseUrl/api';

  /// Ping the server to wake Render from sleep before the real request.
  Future<void> _wakeUp() async {
    try {
      await http.get(Uri.parse('$_baseUrl/health')).timeout(const Duration(seconds: 60));
    } catch (_) {
      // Ignore wake-up errors — the real request will still try
    }
  }

  /// Fetch stats with: wake-up ping + 65s timeout + 1 retry on failure.
  Future<Map<String, dynamic>> fetchProfileStats(
    CodingPlatform platform,
    String username,
  ) async {
    final trimmed = username.trim();
    if (trimmed.isEmpty) {
      return {'platform': platform.name, 'username': username, 'error': 'Username is empty'};
    }

    final uri = Uri.parse('$_apiBase/${platform.name}/${Uri.encodeComponent(trimmed)}');
    debugPrint('🌐 Fetching: $uri');

    // Try up to 2 times (handles Render cold start timing out once)
    for (int attempt = 1; attempt <= 2; attempt++) {
      try {
        // On the first attempt, ping /health first to wake Render
        if (attempt == 1 && !kIsWeb) {
          await _wakeUp();
        }

        final response = await http.get(uri).timeout(_timeout);
        debugPrint('✅ ${platform.name} HTTP ${response.statusCode}');

        Map<String, dynamic> data;
        try {
          data = jsonDecode(response.body) as Map<String, dynamic>;
        } catch (_) {
          return {
            'platform': platform.name,
            'username': trimmed,
            'error': 'Invalid response from server (HTTP ${response.statusCode})',
          };
        }

        if (response.statusCode == 200) return data;

        return {
          ...data,
          'platform': data['platform'] ?? platform.name,
          'username': data['username'] ?? trimmed,
          'error': data['error'] ?? 'HTTP ${response.statusCode}',
        };
      } catch (e) {
        debugPrint('❌ ${platform.name} attempt $attempt failed: $e');
        if (attempt == 2) {
          return {
            'platform': platform.name,
            'username': trimmed,
            'error': 'Connection failed after $attempt attempts. Is your internet on?',
          };
        }
        // Wait 3s before retry
        await Future.delayed(const Duration(seconds: 3));
      }
    }

    return {'platform': platform.name, 'username': trimmed, 'error': 'Unexpected error'};
  }

  Future<Map<String, dynamic>> fetchLeetCodeStats(String username) =>
      fetchProfileStats(CodingPlatform.leetcode, username);

  Future<Map<String, dynamic>> fetchCodeforcesStats(String username) =>
      fetchProfileStats(CodingPlatform.codeforces, username);

  Future<Map<String, dynamic>> fetchCodeChefStats(String username) =>
      fetchProfileStats(CodingPlatform.codechef, username);

  Future<Map<String, dynamic>> fetchSkillRackStats(String username) =>
      fetchProfileStats(CodingPlatform.skillrack, username);
}
