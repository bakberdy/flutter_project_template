import 'package:flutter/widgets.dart';
import 'package:shared/shared.dart';

/// The avatar actions of the own profile, given by the Profile tab: the tap
/// opens the action sheet, or the picker when there is no photo.
class OwnProfilePhotos {
  const OwnProfilePhotos({
    this.upload = ProfileUpload.none,
    this.uploadProgress,
    this.hideAvatar = false,
    this.onAvatarTap,
  });

  final ProfileUpload upload;
  final double? uploadProgress;

  /// The avatar was removed: initials show at once.
  final bool hideAvatar;
  final VoidCallback? onAvatarTap;
}
