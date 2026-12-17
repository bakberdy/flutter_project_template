import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_update.freezed.dart';

/// What the app has to say about its own version (BRQ-01 S9).
@freezed
sealed class AppUpdate with _$AppUpdate {
  /// Up to date, or nothing is known: nothing is shown.
  const factory AppUpdate.none() = AppUpdateNone;

  /// A newer version exists: a dismissible banner (S9.2, AC16).
  /// [latestVersion] is the dismissal key (A23); [storeUrl] is null when
  /// the server gave none.
  const factory AppUpdate.optional({
    required String latestVersion,
    required String? storeUrl,
  }) = AppUpdateOptional;

  /// The installed version is below the minimum: a blocking full-screen
  /// state (S9.3, R15, AC17).
  const factory AppUpdate.mandatory({required String? storeUrl}) =
      AppUpdateMandatory;
}
