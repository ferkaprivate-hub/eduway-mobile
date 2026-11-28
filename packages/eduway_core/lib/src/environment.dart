/// Which EduWay server an app build talks to, chosen when it is built:
///
///     flutter run                                   test.eduway.uz (the default)
///     flutter run --dart-define=EDUWAY_ENV=local    this computer's API, from the Android emulator
///     flutter build appbundle --dart-define=EDUWAY_ENV=prod   eduway.uz, for the stores
///
/// The default is test, so a build nobody configured can never touch real
/// customers' data.
enum EduwayEnvironment {
  test('https://test.eduway.uz/api'),
  prod('https://eduway.uz/api'),

  /// `10.0.2.2` is the Android emulator's name for the computer running it,
  /// where `pnpm --filter @edu/api dev` listens on :3000.
  local('http://10.0.2.2:3000/api');

  const EduwayEnvironment(this.apiBaseUrl);

  /// Everything the app asks for is under here, as on the website.
  final String apiBaseUrl;

  static EduwayEnvironment get current => switch (const String.fromEnvironment('EDUWAY_ENV')) {
        'prod' => prod,
        'local' => local,
        _ => test,
      };
}
