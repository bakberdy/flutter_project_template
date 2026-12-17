import 'package:client_profile/src/common/presentation/extensions/client_profile_context_x.dart';
import 'package:client_profile/src/common/presentation/helpers/profile_media.dart';
import 'package:client_profile/src/common/presentation/helpers/profile_presentation.dart';
import 'package:client_profile/src/common/presentation/models/own_profile_photos.dart';
import 'package:client_profile/src/common/presentation/widgets/profile_tags.dart';
import 'package:client_profile/src/features/own_profile/domain/entities/own_profile.dart';
import 'package:client_profile/src/features/own_profile/presentation/helpers/own_profile_presentation_x.dart';
import 'package:client_profile/src/features/own_profile/presentation/widgets/own_reliability_section.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The loaded own profile: header, the private reliability, "My requests",
/// stats, interests and languages.
class OwnProfileContent extends StatelessWidget {
  const OwnProfileContent({
    required this.profile,
    this.onSettings,
    this.onEdit,
    this.requestsRow,
    this.photos,
    this.refreshing = false,
    super.key,
  });

  final OwnProfile profile;
  final VoidCallback? onSettings;
  final VoidCallback? onEdit;

  /// The "My requests" row (BRQ-02 S8 step 1); the screen supplies it.
  final Widget? requestsRow;

  /// What the Profile tab does with the photos (Story 102.4); without it
  /// the avatar opens full screen and the cover is inert.
  final OwnProfilePhotos? photos;

  /// The profile is reloading: the header leaves room for the refresh
  /// spinner under the cover.
  final bool refreshing;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final reputation = profile.reputation;
    final photos = this.photos;
    final avatarImage = photos?.hideAvatar ?? false ? null : profile.avatar;
    final coverImage = photos?.hideCover ?? false ? null : profile.cover;
    final avatar = profileImageProvider(
      context,
      avatarImage?.url,
      logicalWidth: 128,
    );
    final cover = profileImageProvider(
      context,
      coverImage?.url,
      logicalWidth: MediaQuery.sizeOf(context).width,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: DsSpacing.spacing16,
      children: [
        ProfileHeader(
          view: ProfileView.own,
          refreshing: refreshing,
          name: profile.displayName,
          meta: profile.metaText(l10n),
          commercialLabel: profile.isCommercial
              ? l10n.ownProfileCommercial
              : null,
          avatar: avatar,
          cover: cover,
          coverAlt: coverImage?.altText,
          upload: photos?.upload ?? ProfileUpload.none,
          uploadProgress: photos?.uploadProgress,
          coverActionLabel: photos?.onCoverTap == null
              ? null
              : coverImage == null
              ? l10n.coverAdd
              : l10n.coverChange,
          onCoverTap: photos?.onCoverTap,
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
        ),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: DsSpacing.spacing16,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: DsSpacing.spacing16,
            children: [
              OwnReliabilitySection(reliability: profile.reliability),
              ?requestsRow,
              ProfileStats(
                created: '${profile.eventsCreated}',
                createdLabel: l10n.ownProfileEventsCreated,
                attended: '${profile.eventsAttended}',
                attendedLabel: l10n.ownProfileEventsAttended,
                reputation: reputation?.toPresentation(l10n),
              ),
              ProfileTags(
                title: l10n.ownProfileInterestsTitle,
                tags: profile.interests,
              ),
              ProfileTags(
                title: l10n.ownProfileLanguagesTitle,
                tags: [
                  for (final code in profile.languages) code.languageName(l10n),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
