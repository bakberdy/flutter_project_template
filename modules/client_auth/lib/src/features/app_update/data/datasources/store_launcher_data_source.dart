import 'package:injectable/injectable.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens a URL in the store app or the browser. `launchUrl` alone answers
/// whether anything could open the URL, so no separate `canLaunchUrl` query
/// (which needs per-platform declarations) is made.
abstract interface class StoreLauncherDataSource {
  /// Whether the URL was opened; throws when the platform fails.
  Future<bool> launch(Uri url);
}

@Singleton(as: StoreLauncherDataSource)
class StoreLauncherDataSourceImpl implements StoreLauncherDataSource {
  const StoreLauncherDataSourceImpl();

  @override
  Future<bool> launch(Uri url) =>
      launchUrl(url, mode: LaunchMode.externalApplication);
}
