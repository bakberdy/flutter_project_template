import 'package:client_auth/src/features/maintenance/domain/entities/maintenance_window.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'maintenance_notice.freezed.dart';

/// What the app has to say about planned maintenance.
@freezed
sealed class MaintenanceNotice with _$MaintenanceNotice {
  /// Nothing: no window, too early, ended or dismissed.
  const factory MaintenanceNotice.none() = MaintenanceNoticeNone;

  /// A dismissible banner: the window starts within 24 h or runs.
  const factory MaintenanceNotice.banner(MaintenanceWindow window) =
      MaintenanceNoticeBanner;
}
