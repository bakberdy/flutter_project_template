import 'package:client_auth/src/features/maintenance/domain/entities/maintenance_notice.dart';
import 'package:client_auth/src/features/maintenance/domain/entities/maintenance_window.dart';
import 'package:equatable/equatable.dart';

/// Everything the app shows about planned maintenance.
class MaintenanceStatus extends Equatable {
  const MaintenanceStatus({
    this.notice = const MaintenanceNotice.none(),
    this.blocking = false,
    this.window,
  });

  final MaintenanceNotice notice;

  /// The blocking "under maintenance" state shows; [window] gives the end.
  final bool blocking;

  /// The window last known, for the text of the blocking state.
  final MaintenanceWindow? window;

  @override
  List<Object?> get props => [notice, blocking, window];
}
