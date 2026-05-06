# Build Flavors — `prod` and `uat`

Two flavors that differ in the backend they hit, the Android `applicationId`,
the iOS bundle identifier, the displayed app name, and the OAuth deep-link
scheme. Both apps install side-by-side on one device.

| Flavor | Android applicationId        | iOS bundle id           | Display name      | OAuth scheme         |
| ------ | ---------------------------- | ----------------------- | ----------------- | -------------------- |
| `prod` | `com.trustfone.app`          | `com.trustfone.app`     | Trustfone         | `trustfone://`       |
| `uat`  | `com.trustfone.app.uat`      | `com.trustfone.app.uat` | Trustfone UAT     | `trustfone-uat://`   |

---

## Anatomy

```
mobile_app/
├── env.prod.json                # values for SUPABASE_URL, BACKEND_URL, …
├── env.uat.json
├── lib/
│   ├── main.dart                # legacy entry — defaults to prod
│   ├── main_prod.dart           # production entry point
│   ├── main_uat.dart            # uat entry point
│   ├── bootstrap.dart           # shared startup pipeline
│   └── core/flavor.dart         # Flavor enum + FlavorConfig
├── android/app/build.gradle.kts # productFlavors { prod, uat }
├── android/app/src/main/AndroidManifest.xml
│                                # uses @string/app_name + ${authScheme}
└── ios/Flutter/
    ├── Prod.xcconfig            # APP_DISPLAY_NAME, BUNDLE_ID, AUTH_URL_SCHEME
    └── Uat.xcconfig
```

`AppConstants` in `lib/core/constants/app_constants.dart` is unchanged — it
still reads `String.fromEnvironment('SUPABASE_URL')` etc., the values just
come from the per-flavor env file passed via `--dart-define-from-file`.

---

## Run / build commands

### Android

```bash
# Run prod on a device
fvm flutter run --flavor prod \
  -t lib/main_prod.dart \
  --dart-define-from-file=env.prod.json

# Run uat
fvm flutter run --flavor uat \
  -t lib/main_uat.dart \
  --dart-define-from-file=env.uat.json

# Release APKs
fvm flutter build apk --release --flavor prod -t lib/main_prod.dart \
  --dart-define-from-file=env.prod.json
fvm flutter build apk --release --flavor uat  -t lib/main_uat.dart \
  --dart-define-from-file=env.uat.json
```

Outputs land at:

```
build/app/outputs/flutter-apk/app-prod-release.apk
build/app/outputs/flutter-apk/app-uat-release.apk
```

### iOS

```bash
# Run uat on a connected device
fvm flutter run --flavor uat \
  -t lib/main_uat.dart \
  --dart-define-from-file=env.uat.json
```

> iOS requires the one-time Xcode setup below. Without it, `--flavor` will
> fail with "scheme not found".

---

## One-time iOS setup (Xcode)

Flutter's `--flavor` on iOS maps to **Xcode schemes whose names match the
flavor exactly**, with a build configuration named
`Debug-<flavor>` / `Release-<flavor>` / `Profile-<flavor>` for each. The
xcconfig files (`ios/Flutter/Prod.xcconfig` and `Uat.xcconfig`) are in the
repo; you wire them up like this:

1. Open `ios/Runner.xcworkspace` in Xcode.
2. **Project → Runner → Info → Configurations**. For each of `Debug`,
   `Release`, `Profile`, click `+` → **Duplicate** twice and rename the
   copies `Debug-prod`, `Debug-uat`, `Release-prod`, `Release-uat`,
   `Profile-prod`, `Profile-uat`. Delete the original `Debug`/`Release`/
   `Profile` after duplicating (or keep them for legacy default builds).
3. For each `*-prod` configuration, set the **Based on Configuration File**
   for the `Runner` target to `Flutter/Prod.xcconfig` (and keep the existing
   `Flutter/Debug.xcconfig` / `Release.xcconfig` for the `Pods-Runner`
   project rows). Same for `*-uat` → `Flutter/Uat.xcconfig`.
4. **Product → Scheme → Manage Schemes…** → click `+` to add two new
   schemes named exactly **`prod`** and **`uat`** (case matters, must match
   `--flavor`). For each:
   - **Run** → Build configuration: `Debug-<flavor>`
   - **Test** → `Debug-<flavor>`
   - **Profile** → `Profile-<flavor>`
   - **Archive** → `Release-<flavor>`
   - Tick **Shared** so the scheme is committed to git.
5. Done. `flutter run --flavor prod` and `--flavor uat` now work on iOS.

If you'd rather not do this manually, [`flutter_flavorizr`](
https://pub.dev/packages/flutter_flavorizr) can generate the schemes/
configurations from a `pubspec.yaml` block.

---

## Where the flavor shows up at runtime

- `FlavorConfig.current` — `Flavor.prod` or `Flavor.uat` (use `.isUat` /
  `.isProd` for branching).
- `FlavorConfig.current.badge` — empty on prod, `'UAT'` on uat. Useful if
  you want to render an app-bar badge on uat builds so testers can tell
  which app they're in.

```dart
import '../../core/flavor.dart';

if (FlavorConfig.current.isUat) {
  // render UAT-only UI, e.g. a debug menu
}
```

---

## CI

`codemagic.yaml` defines four workflows: `android-prod`, `android-uat`,
`ios-prod`, `ios-uat`. Each runs the matching `flutter build` invocation
above. Trigger them from the Codemagic dashboard or wire them to git
events as needed.

---

## Per-flavor Firebase setup (separate projects)

Each flavor uses its own Firebase project. The plumbing is in place — you
need to (a) create the UAT Firebase project, (b) drop the credentials
into the slots below, (c) regenerate `firebase_options_uat.dart`.

### Layout

```
mobile_app/
├── lib/
│   ├── firebase_options_prod.dart        # ProdFirebaseOptions (current values)
│   └── firebase_options_uat.dart         # UatFirebaseOptions (placeholder)
├── android/app/src/
│   ├── prod/google-services.json         # in place
│   └── uat/google-services.json          # TODO (placeholder file alongside)
└── ios/firebase/
    ├── prod/GoogleService-Info.plist     # in place
    └── uat/GoogleService-Info.plist      # TODO (placeholder file alongside)
```

The Google Services Gradle plugin auto-picks `src/<flavor>/google-services.json`,
so Android needs no further wiring. iOS uses a build-phase script that copies
`ios/firebase/<flavor>/GoogleService-Info.plist` into `ios/Runner/` at build
time (see "Add iOS Firebase copy script" below).

### One-time UAT setup

1. **Firebase Console** → create a new project (e.g. `trustfone-uat`).
2. Add an Android app with package name `com.trustfone.app.uat` →
   download `google-services.json` → save it as
   `android/app/src/uat/google-services.json` (delete the `.TODO` placeholder).
3. Add an iOS app with bundle id `com.trustfone.app.uat` →
   download `GoogleService-Info.plist` → save it as
   `ios/firebase/uat/GoogleService-Info.plist` (delete the `.TODO` placeholder).
4. Regenerate Dart options for UAT:
   ```bash
   cd mobile_app
   fvm dart run flutterfire_cli:flutterfire configure \
     --project=<uat-firebase-project-id> \
     --out=lib/firebase_options_uat.dart \
     --android-package-name=com.trustfone.app.uat \
     --ios-bundle-id=com.trustfone.app.uat \
     --platforms=android,ios
   ```
   When prompted (or after the file is generated), **rename the class**
   from `DefaultFirebaseOptions` to `UatFirebaseOptions` so it can coexist
   with the prod options.
5. Re-run any flavor build to confirm Firebase initializes.

### Add iOS Firebase copy script (one-time, in Xcode)

The script `ios/scripts/copy-google-services.sh` is in the repo. Wire it as
an Xcode Build Phase:

1. Open `ios/Runner.xcworkspace` → select the **Runner** target.
2. **Build Phases** → click `+` → **New Run Script Phase**.
3. Drag the new phase **above** "Compile Sources".
4. Rename it to `Copy Firebase plist for flavor`.
5. Paste this single line:
   ```bash
   "$PROJECT_DIR/scripts/copy-google-services.sh"
   ```
6. Untick **Based on dependency analysis** (we want it to run every build).
7. Add this **Input File**:
   ```
   $(PROJECT_DIR)/firebase/$(FLAVOR_NAME)/GoogleService-Info.plist
   ```
8. And this **Output File**:
   ```
   $(PROJECT_DIR)/Runner/GoogleService-Info.plist
   ```

The script reads `$FLAVOR_NAME` from the active xcconfig (`Prod.xcconfig`
or `Uat.xcconfig`, both already set this) and copies the right plist into
`Runner/GoogleService-Info.plist`. If the source file is missing it fails
loud so you don't ship a UAT build pointing at prod Firebase.

### Side effects of separate projects

- **Push notification server keys**: the API backend (`api_app`) currently
  has one `FIREBASE_*` env var set. To send pushes to UAT users you need a
  second set (UAT project's service account JSON) — easiest is two Railway
  services, one per env, each with its own Firebase service account.
- **Crashlytics / Analytics / Auth users** are now isolated, which is the
  whole point.

---

## Things to double-check before launch

- **Supabase OAuth redirect URLs**: in the Supabase dashboard, add
  `trustfone-uat://auth-callback` to the allowed redirect list so uat
  Google/Facebook sign-in works.
- **Backend URL**: `env.uat.json` currently points at
  `trustfone-uat.up.railway.app` — change once your real UAT backend URL
  is known.
- **`firebase_options_uat.dart`** still throws a `StateError` until you
  re-run `flutterfire configure` for the UAT project (step 4 above).
- **`android/app/src/uat/google-services.json`** and
  **`ios/firebase/uat/GoogleService-Info.plist`** still need the real
  files dropped in — placeholders end with `.TODO`.
