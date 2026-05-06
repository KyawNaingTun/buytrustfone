import 'bootstrap.dart';
import 'core/flavor.dart';

/// Default entry point. Prefer `lib/main_prod.dart` / `lib/main_uat.dart` so
/// the build command's `--flavor` and `-t` line up. This file falls back to
/// the prod flavor so a bare `flutter run` keeps working.
Future<void> main() => bootstrap(Flavor.prod);
