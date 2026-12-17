import 'package:equatable/equatable.dart';

/// The server's verdict on the installed version, as `update` of the
/// `version_gate` of `app_configs_get_config`.
enum AppUpdateKind { none, optional, mandatory }

/// The version gate of the app config. The client trusts [kind] and uses
/// [latestVersion] only as the dismissal key.
final class AppVersionGate extends Equatable {
  const AppVersionGate({
    required this.kind,
    required this.latestVersion,
    required this.storeUrl,
  });

  final AppUpdateKind kind;
  final String latestVersion;
  final String? storeUrl;

  @override
  List<Object?> get props => [kind, latestVersion, storeUrl];
}
