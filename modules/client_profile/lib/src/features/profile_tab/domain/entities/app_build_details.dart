import 'package:core/core.dart';

/// The app's build, and whether the Profile tab shows its details.
class AppBuildDetails {
  const AppBuildDetails({required this.appInfo, required this.visible});

  final AppInfo appInfo;

  /// True in debug builds and in the development flavor.
  final bool visible;
}
