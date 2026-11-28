import 'package:cookie_jar/cookie_jar.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Where the session cookies live on the phone: the Keychain on iPhone and
/// encrypted storage on Android, rather than the plain files `cookie_jar` uses
/// by default. The refresh cookie keeps someone signed in for 30 days, so it
/// is worth as much as their password for that long.
class SecureCookieStorage implements Storage {
  SecureCookieStorage({this._storage = const FlutterSecureStorage(), this.prefix = 'eduway.cookies.'});

  final FlutterSecureStorage _storage;

  /// Keeps the cookies apart from anything else the app stores.
  final String prefix;

  @override
  Future<void> init(bool persistSession, bool ignoreExpires) async {}

  @override
  Future<String?> read(String key) => _storage.read(key: '$prefix$key');

  @override
  Future<void> write(String key, String value) => _storage.write(key: '$prefix$key', value: value);

  @override
  Future<void> delete(String key) => _storage.delete(key: '$prefix$key');

  @override
  Future<void> deleteAll(List<String> keys) async {
    for (final key in keys) {
      await delete(key);
    }
  }
}

/// The cookie jar an app uses: kept across restarts, in secure storage.
CookieJar secureCookieJar() => PersistCookieJar(storage: SecureCookieStorage());
