/// Build flavor — picked at compile time by which entry point you launch
/// (`lib/main_prod.dart` vs `lib/main_uat.dart`). Native side picks its own
/// flavor in parallel via Gradle `productFlavors` / Xcode configurations.
enum Flavor {
  prod,
  uat;

  bool get isProd => this == Flavor.prod;
  bool get isUat => this == Flavor.uat;

  /// Short tag rendered in dev-only UI (e.g. an app-bar badge for UAT). Empty
  /// for prod so we don't pollute the production app.
  String get badge => switch (this) {
        Flavor.prod => '',
        Flavor.uat => 'UAT',
      };
}

class FlavorConfig {
  const FlavorConfig._(this.flavor);

  final Flavor flavor;

  static FlavorConfig? _instance;

  /// Set once from `lib/main_<flavor>.dart` before `runApp`.
  static void initialize(Flavor flavor) {
    _instance = FlavorConfig._(flavor);
  }

  /// Resolved flavor. Defaults to [Flavor.prod] if no entry point initialized
  /// it (e.g. unit tests that bypass `main_prod.dart`).
  static Flavor get current => _instance?.flavor ?? Flavor.prod;
}
