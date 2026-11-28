# EduWay mobile apps

Flutter apps for EduWay, talking only to the EduWay API (the `project` folder
beside this one). Four apps are planned: **Teacher** (here now), Student,
Parent and Director.

| Folder | What it is |
|---|---|
| `packages/eduway_core` | Shared by every app: the API client, sign-in, the account model, which server to use. |
| `apps/teacher` | EduWay Teacher (`uz.eduway.teacher`), Android and iPhone. |

One Dart workspace (`pubspec.yaml` here), one lock file. Student, Parent and
Director join as `apps/<name>` and are listed under `workspace:`.

## Setup

- Flutter SDK 3.50 (stable), in `C:\Users\Feruz\dev\flutter`, on the user PATH.
- Android Studio with the Flutter plugin; in its SDK Manager, *Android SDK
  Command-line Tools*. Then accept the licences once: `flutter doctor --android-licenses`.
- iPhone builds need a Mac with Xcode, and an Apple developer account to publish.

```bash
flutter pub get                        # once, anywhere in the workspace
cd apps/teacher
flutter run                            # talks to test.eduway.uz
flutter run --dart-define=EDUWAY_ENV=local   # the API on this computer (:3000), from the emulator
flutter test                           # the app's widget tests
flutter build appbundle --dart-define=EDUWAY_ENV=prod   # for Google Play: eduway.uz
```

`EDUWAY_ENV` picks the server (`packages/eduway_core/lib/src/environment.dart`):
`test` (the default, so an unconfigured build never touches customers' data),
`prod`, or `local`.

```bash
cd packages/eduway_core
flutter test                           # the API client, against a stand-in network
EDUWAY_LIVE_API=http://localhost:3000/api flutter test test/live_api_test.dart
```

The live test needs the local API with its seed (`pnpm --filter @edu/api seed`
in `project`). It creates a teacher and a sign-in through the director, as the
website does, walks the app's sign-in, and deletes the teacher.

## How signing in works

Exactly as on the website, so the API needed no change: the session is the
cookies the API sets (`access_token`, `refresh_token`, `csrf_token`), kept in
the phone's secure storage (`SecureCookieStorage`). App code never sees a
token.

- Every write echoes `csrf_token` as `X-CSRF-Token`.
- The access cookie lasts 15 minutes. The first request to get a 401 starts
  **one** refresh, and every request that 401s meanwhile waits for it and
  retries. A second refresh with the rotated token looks like a stolen token
  being replayed, and the API ends the whole session. This is the same rule
  as `apps/web/src/api/http.ts`.
- A refused refresh signs the person out (`ApiClient.sessionEnded`). No answer
  at all does not: it is a network error, and the app offers *Try again*.
- `Accept-Language` carries the language on screen, so the API's error
  sentences arrive in Uzbek, Russian or English, ready to show.

A teacher's first sign-in uses the one-time password from the website's
Teachers page (`mustChangePassword`). The app asks for their own password
first; the API then ends every session, so the app signs straight back in with
the new one.

## Things that are easy to get wrong

- **Material texts in Uzbek and Russian.** Flutter 3.50 moved Material into
  the `material_ui` package. `flutter gen-l10n` still writes
  `AppLocalizations.localizationsDelegates` with the old `flutter_localizations`
  classes, which `material_ui`'s widgets no longer find, so only English would
  have Material texts. `main.dart` uses
  `[AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates]` from
  `material_ui` instead. Keep it that way in every app.
- **Import `package:material_ui/material_ui.dart`**, not `package:flutter/material.dart`.
- **The app's texts** live in `apps/<app>/lib/l10n/app_{en,uz,ru}.arb`, `en`
  being the template. The Uzbek apostrophe is `‘` (o‘, g‘), as on the website.
- The internet permission is in Android's main manifest, because Flutter
  only adds it to debug builds.
