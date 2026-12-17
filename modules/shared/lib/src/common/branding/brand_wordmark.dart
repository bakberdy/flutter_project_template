import 'package:brand/brand_config.dart';

/// The wordmark shown in the shell header and footer: the app name from
/// [BrandConfig] in lowercase, the same in every language. The one place the
/// wordmark is derived from the name.
String get brandWordmark => BrandConfig.appName.toLowerCase();
