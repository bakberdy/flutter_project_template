import 'package:client_auth/src/features/app_update/domain/entities/maintenance_window.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'maintenance_notice.freezed.dart';

/// What the app has to say about planned maintenance (BRQ-01 S9 step 5).
@freezed
sealed class MaintenanceNotice with _$MaintenanceNotice {
  /// Nothing: no window, too early, ended or dismissed.
  const factory MaintenanceNotice.none() = MaintenanceNoticeNone;

  /// A dismissible banner: the window starts within 24 h or runs (R19).
  const factory MaintenanceNotice.banner(MaintenanceWindow window) =
      MaintenanceNoticeBanner;
}
