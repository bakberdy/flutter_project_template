import 'package:flutter/widgets.dart';

/// The avatar actions of the own profile, given by the account page: the
/// button that changes the photo and what it shows while a photo uploads.
class OwnProfilePhotos {
  const OwnProfilePhotos({
    this.uploading = false,
    this.uploadProgress,
    this.hideAvatar = false,
    this.onChangeTap,
  });

  /// The photo is uploading: the button shows its loading state.
  final bool uploading;

  /// Share (0..1) of the bytes sent, null before the first byte.
  final double? uploadProgress;

  /// The avatar was removed: initials show at once.
  final bool hideAvatar;

  /// Opens the photo actions; null while an action runs.
  final VoidCallback? onChangeTap;
}
