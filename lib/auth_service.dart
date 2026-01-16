import 'dart:convert';

class AuthService {
  static const String _expectedUsername = 'teste';
  static const String _expectedPassword = '123456';
  static const String _expectedCredential =
      'd7cb8bf6-3e75-4dd0-86d9-329c6531be2e';

  Future<bool> loginManual(String username, String password) async {
    return username == _expectedUsername && password == _expectedPassword;
  }

  Future<bool> loginViaDeeplink({required String jwt}) async {
    if (jwt.isEmpty) {
      return false;
    }

    try {
      final parts = jwt.split('.');
      if (parts.length != 3) {
        return false;
      }

      final payloadBytes = base64Url.decode(base64Url.normalize(parts[1]));
      final payloadString = utf8.decode(payloadBytes);
      final payloadJson = jsonDecode(payloadString);

      if (payloadJson is! Map<String, dynamic>) {
        return false;
      }

      final credential = payloadJson['credencial'];
      final username = payloadJson['username'];
      final password = payloadJson['password'];

      if (credential is! String || username is! String || password is! String) {
        return false;
      }

      if (credential != _expectedCredential) {
        return false;
      }

      return await loginManual(username, password);
    } catch (_) {
      return false;
    }
  }
}
