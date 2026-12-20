import 'package:client_profile/src/common/presentation/helpers/profile_media.dart';
import 'package:client_profile/src/common/presentation/models/own_profile_photos.dart';
import 'package:client_profile/src/features/own_profile/domain/entities/own_profile.dart';
import 'package:client_profile/src/features/own_profile/presentation/widgets/account_header.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// The loaded own profile: the account header.
class OwnProfileContent extends StatelessWidget {
  const OwnProfileContent({
    required this.profile,
    this.photos = const OwnProfilePhotos(),
    super.key,
  });

  final OwnProfile profile;

  /// What the account page does with the avatar.
  final OwnProfilePhotos photos;

  @override
  Widget build(BuildContext context) {
    return AccountHeader(
      name: profile.displayName,
      avatar: photos.hideAvatar
          ? null
          : profileImageProvider(
              context,
              profile.avatarUrl,
              logicalWidth: DsSize.avatar80,
            ),
      phoneNumber: profile.phoneNumber,
      linkedProvider: profile.linkedProvider,
      changeButton: photos.changeButton,
      uploadProgress: photos.uploadProgress,
      onChangePhoto: photos.onChangeTap,
    );
  }
}
