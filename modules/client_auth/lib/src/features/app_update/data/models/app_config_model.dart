import 'package:equatable/equatable.dart';

/// How strongly the server asks for a newer version of the app.
enum UpdatePolicy { none, optional, required }

/// What the server says about the app: the version gate and the planned
/// maintenance.
class AppConfigModel extends Equatable {
  const AppConfigModel({this.versionGate, this.maintenance});

  /// Null when the server has no opinion about the version.
  final VersionGateModel? versionGate;

  /// Null when no maintenance is planned.
  final MaintenanceModel? maintenance;

  @override
  List<Object?> get props => [versionGate, maintenance];
}

class VersionGateModel extends Equatable {
  const VersionGateModel({
    required this.update,
    required this.latestVersion,
    required this.storeUrl,
  });

  final UpdatePolicy update;

  /// The newest version, for example `1.4.0`.
  final String latestVersion;

  /// Where the new version is installed from; null when the server gives
  /// no link.
  final String? storeUrl;

  @override
  List<Object?> get props => [update, latestVersion, storeUrl];
}

class MaintenanceModel extends Equatable {
  const MaintenanceModel({required this.startsAt, required this.endsAt});

  final DateTime startsAt;
  final DateTime endsAt;

  @override
  List<Object?> get props => [startsAt, endsAt];
}
