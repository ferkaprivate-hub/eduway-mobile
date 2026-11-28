import '../api/api_client.dart';
import '../api/api_error.dart';
import 'account.dart';

/// Signing in and out, and the signed-in person's own account.
class AuthApi {
  AuthApi(this._api);

  final ApiClient _api;

  /// The phone as typed (`901234567`, `+998 90 123 45 67`): the API
  /// normalizes it. Answers with the full account, since the sign-in
  /// response itself carries only a slim one.
  Future<Account> signIn(String phone, String password) async {
    await _api.post('/auth/login', {'phone': phone.trim(), 'password': password});
    return me();
  }

  Future<Account> me() async => Account.fromJson(await _api.get('/auth/me') as Map<String, dynamic>);

  /// The session kept on this phone, if it is still good; null when there is
  /// none. Anything else (no connection, a server error) is thrown, so the
  /// app can say so instead of pretending the person was signed out.
  Future<Account?> restore() async {
    try {
      return await me();
    } on ApiError catch (e) {
      if (e.isAuthError) return null;
      rethrow;
    }
  }

  /// The API ends every session when a password changes, this one included,
  /// so the caller signs in again with [newPassword] afterwards.
  Future<void> changePassword(String currentPassword, String newPassword) async {
    await _api.post('/auth/me/password', {'currentPassword': currentPassword, 'newPassword': newPassword});
    await _api.clearSession();
  }

  /// Saved on the account, so the website and every app show it too.
  Future<Account> setLanguage(String language) async =>
      Account.fromJson(await _api.patch('/auth/me', {'language': language}) as Map<String, dynamic>);

  /// Tells the server (which ends this session) and forgets it here, even
  /// when the server cannot be reached.
  Future<void> signOut() async {
    try {
      await _api.post('/auth/logout');
    } on ApiError {
      // Signed out on this phone regardless.
    }
    await _api.clearSession();
  }
}
