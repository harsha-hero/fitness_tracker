import 'dart:convert';

import 'package:http/http.dart' as http;

import 'config.dart';

class BackendClient {
  BackendClient({http.Client? httpClient}) : _http = httpClient ?? http.Client();

  final http.Client _http;

  Uri _uri(String path) {
    final base = AppConfig.instance.baseUrl;
    return Uri.parse(base).resolve(path);
  }

  Future<void> logLogin({required String email}) async {
    final payload = {'type': 'login', 'email': email, 'ts': DateTime.now().toIso8601String()};
    await _sendAudit(payload);
  }

  Future<void> logLogout({required String email}) async {
    final payload = {'type': 'logout', 'email': email, 'ts': DateTime.now().toIso8601String()};
    await _sendAudit(payload);
  }

  Future<void> _sendAudit(Map<String, dynamic> payload) async {
    // If Supabase configured, send to Supabase REST
    if (AppConfig.instance.isSupabaseConfigured) {
      final base = AppConfig.instance.supabaseUrl!;
      final key = AppConfig.instance.supabaseAnonKey!;
      // Insert into table 'audit_logs' via PostgREST
      final url = Uri.parse(base).resolve('/rest/v1/audit_logs');
      try {
        await _http.post(
          url,
          headers: {
            'Content-Type': 'application/json',
            'apikey': key,
            'Authorization': 'Bearer $key',
            'Prefer': 'return=minimal',
          },
          body: jsonEncode(payload),
        );
      } catch (_) {}
      return;
    }

    // Fallback: custom backend endpoints
    final path = payload['type'] == 'login' ? '/auth/audit/login' : '/auth/audit/logout';
    final url = _uri(path);
    try {
      await _http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      );
    } catch (_) {
      // best-effort logging; ignore network errors
    }
  }
}


