import 'package:flutter/foundation.dart';

import 'storage.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'backend.dart';

class AuthModel extends ChangeNotifier {
  static const String _keyIsLoggedIn = 'auth_logged_in';
  bool _isLoggedIn = false;
  String? _email;
  final FlutterSecureStorage _secure = const FlutterSecureStorage();
  final BackendClient _backend = BackendClient();
  static const String _secureTokenKey = 'auth_session_token';

  bool get isLoggedIn => _isLoggedIn;
  String? get email => _email;

  Future<void> load() async {
    _isLoggedIn = await AppStorage.getInt(_keyIsLoggedIn) == 1;
    _email = await AppStorage.getString('auth_email');
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    // Demo validation: accept any non-empty credentials
    if (email.isEmpty || password.isEmpty) return false;
    _isLoggedIn = true;
    _email = email;
    await AppStorage.setInt(_keyIsLoggedIn, 1);
    await AppStorage.setString('auth_email', email);
    // Demo session token generation (do NOT derive from password)
    final token = DateTime.now().millisecondsSinceEpoch.toString();
    await _secure.write(key: _secureTokenKey, value: token);
    // Best-effort backend audit log
    await _backend.logLogin(email: email);
    notifyListeners();
    return true;
  }

  Future<void> logout() async {
    _isLoggedIn = false;
    final prevEmail = _email;
    _email = null;
    await AppStorage.setInt(_keyIsLoggedIn, 0);
    await _secure.delete(key: _secureTokenKey);
    if (prevEmail != null) {
      await _backend.logLogout(email: prevEmail);
    }
    notifyListeners();
  }

  // Simulated signup/reset for demo
  Future<bool> signUp(String email, String password) async => login(email, password);
  Future<void> resetPassword(String email) async {}
}

