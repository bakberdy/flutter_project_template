/// Brand values passed at build time with `--dart-define-from-file`.
///
/// One file per flavor holds them: `config/brand/brand.<flavor>.json`. A run
/// or test started without the file sees empty strings, so every entry point
/// that builds, runs or tests passes it (see `config/brand/README.md`).
///
/// Every key starts with `BRAND_`, so it cannot collide with an `Env` key;
/// `tool/generation/apply_config.dart` fails when the two share a name.
///
/// Native files cannot read defines. The same values reach them through
/// `make config`, which writes them from the brand files.
abstract final class BrandConfig {
  /// The name under the app icon of the client app.
  static const appName = String.fromEnvironment('BRAND_APP_NAME');

  /// The name of the staff web admin.
  static const adminAppName = String.fromEnvironment('BRAND_ADMIN_APP_NAME');

  /// The reverse-domain prefix of the app's identifiers, for example
  /// `com.example`.
  static const organization = String.fromEnvironment('BRAND_ORGANIZATION');

  /// The iOS bundle id and the Android application id.
  static const bundleId = String.fromEnvironment('BRAND_BUNDLE_ID');

  /// The Apple developer team id used for signing.
  static const iosTeamId = String.fromEnvironment('BRAND_IOS_TEAM_ID');

  /// Repository-relative path of the app icon source.
  static const logoIcon = String.fromEnvironment('BRAND_LOGO_ICON');

  /// Repository-relative path of the icon without its tile background.
  static const logoIconForeground = String.fromEnvironment(
    'BRAND_LOGO_ICON_FOREGROUND',
  );

  /// Repository-relative path of the single-color icon.
  static const logoIconMonochrome = String.fromEnvironment(
    'BRAND_LOGO_ICON_MONOCHROME',
  );

  /// Repository-relative path of the 192 px maskable web icon of the admin.
  static const adminIconMaskable192 = String.fromEnvironment(
    'BRAND_ADMIN_ICON_MASKABLE_192',
  );

  /// Repository-relative path of the 512 px maskable web icon of the admin.
  static const adminIconMaskable512 = String.fromEnvironment(
    'BRAND_ADMIN_ICON_MASKABLE_512',
  );

  /// The public web address of the product, without a trailing slash.
  static const webUrl = String.fromEnvironment('BRAND_WEB_URL');

  /// The address guests write to with a complaint about the app (BRQ-11 A1),
  /// shown in the complaint form.
  static const complaintEmail = String.fromEnvironment(
    'BRAND_COMPLAINT_EMAIL',
  );

  static const _deepLinkHosts = String.fromEnvironment(
    'BRAND_DEEP_LINK_HOSTS',
  );

  /// The hosts the app is verified for (iOS associated domains, Android app
  /// links).
  static Set<String> get deepLinkHosts => {
    for (final host in _deepLinkHosts.split(','))
      if (host.trim().isNotEmpty) host.trim(),
  };
}
