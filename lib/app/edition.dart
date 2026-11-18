/// Which edition this build is (docs/product-overview.md, "Two editions").
///
/// - **Shared** (public marketplace): one app for many churches across
///   denominations. Members pick their denomination and church.
/// - **Dedicated** (branded domain): one denomination's own app, e.g. KLPT.
///   The denomination is fixed by the build, so members never choose it.
///
/// Set by the developer at build time, never by end users:
///
///     flutter build apk --dart-define=EDITION=dedicated --dart-define=DOMAIN_ID=klpt
///
/// Branding (name, colours, logo) for a dedicated build comes from the
/// domain's `domain_themes` row; see docs/architecture.md "White-label".
enum EditionType { shared, dedicated }

class AppEdition {
  const AppEdition._(this.type, this.domainId);

  final EditionType type;

  /// The denomination a dedicated build belongs to. Null for shared.
  final String? domainId;

  bool get isDedicated => type == EditionType.dedicated && domainId != null;

  static const _fromBuild = AppEdition._(
    String.fromEnvironment('EDITION') == 'dedicated'
        ? EditionType.dedicated
        : EditionType.shared,
    String.fromEnvironment('DOMAIN_ID') == ''
        ? null
        : String.fromEnvironment('DOMAIN_ID'),
  );

  static AppEdition _current = _fromBuild;

  /// The edition this app runs as.
  static AppEdition get current => _current;

  /// Design previews only: switch edition without rebuilding.
  static void overrideForPreview(EditionType type, {String? domainId}) {
    _current = AppEdition._(type, domainId);
  }
}
