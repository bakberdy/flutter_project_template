import 'package:client_profile/src/common/presentation/extensions/client_profile_context_x.dart';
import 'package:client_profile/src/common/presentation/helpers/profile_media.dart';
import 'package:client_profile/src/common/presentation/models/own_profile_photos.dart';
import 'package:client_profile/src/features/own_profile/domain/entities/own_profile.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The loaded own profile: the header with the avatar and the name.
class OwnProfileContent extends StatelessWidget {
  const OwnProfileContent({
    required this.profile,
    this.onSettings,
    this.onEdit,
    this.photos,
    this.refreshing = false,
    super.key,
  });

  final OwnProfile profile;
  final VoidCallback? onSettings;
  final VoidCallback? onEdit;

  /// What the Profile tab does with the avatar; without it the avatar opens
  /// full screen.
  final OwnProfilePhotos? photos;

  /// The profile is reloading: the header leaves room for the refresh
  /// spinner.
  final bool refreshing;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final photos = this.photos;
    final avatarImage = photos?.hideAvatar ?? false ? null : profile.avatar;
    return ProfileHeader(
      view: ProfileView.own,
      refreshing: refreshing,
      name: profile.displayName,
      avatar: profileImageProvider(
        context,
        avatarImage?.url,
        logicalWidth: 128,
      ),
      upload: photos?.upload ?? ProfileUpload.none,
      uploadProgress: photos?.uploadProgress,
      editLabel: onEdit == null ? null : l10n.ownProfileEdit,
      onEdit: onEdit,
      onSettings: onSettings,
      onAvatarTap:
          photos?.onAvatarTap ??
          (avatarImage == null
              ? null
              : () => viewProfileAvatar(
                  context,
                  title: profile.displayName,
                  url: avatarImage.url,
                  alt: avatarImage.altText,
                )),
    );
  }
}
