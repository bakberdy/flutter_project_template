import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_profile/src/common/presentation/extensions/client_profile_context_x.dart';
import 'package:client_profile/src/common/presentation/helpers/profile_media.dart';
import 'package:client_profile/src/common/presentation/helpers/profile_presentation.dart';
import 'package:client_profile/src/common/presentation/widgets/profile_tags.dart';
import 'package:client_profile/src/features/public_profile/domain/entities/public_profile.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The loaded public profile (BRQ-02 S1, S2, R1, AC1, AC19): the same layout
/// as the own profile (header, stats, interests, languages) without phone,
/// date of birth, age, exact location or reliability. The header has Back and
/// More; tapping the avatar opens it full screen with no action sheet. The
/// viewer's own id has no More: own content is never reported (BRQ-11 A6) and
/// nobody blocks themselves.
class PublicProfileContent extends StatelessWidget {
  const PublicProfileContent({
    required this.profile,
    required this.onBack,
    super.key,
  });

  final PublicProfile profile;
  final VoidCallback onBack;

  /// "More": report or block the person (BRQ-11 S1, S3). Both entries open by
  /// path.
  void _openMenu(BuildContext context) {
    final router = context.router;
    final l10n = context.l10n;
    final items = [
      DsMenuItem(
        label: l10n.publicProfileReport,
        onSelected: () => unawaited(
          router.pushPath(
            ClientSafetyPaths.reportOf(
              kind: ReportTargetKind.user.name,
              targetId: profile.userId,
              subject: profile.displayName,
            ),
          ),
        ),
      ),
      DsMenuItem(
        label: l10n.publicProfileBlock(profile.displayName),
        destructive: true,
        onSelected: () => unawaited(
          router.pushPath(
            ClientSafetyPaths.blockOf(
              userId: profile.userId,
              name: profile.displayName,
              avatarUrl: profile.avatar?.url,
            ),
          ),
        ),
      ),
    ];
    unawaited(DsMenu.show(context, items: items));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isOwnProfile =
        context.read<CurrentUserReader>().userId == profile.userId;
    final reputation = profile.reputation;
    final avatarImage = profile.avatar;
    final avatar = profileImageProvider(
      context,
      avatarImage?.url,
      logicalWidth: 128,
    );
    final cover = profileImageProvider(
      context,
      profile.cover?.url,
      logicalWidth: MediaQuery.sizeOf(context).width,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: DsSpacing.spacing16,
      children: [
        ProfileHeader(
          name: profile.displayName,
          meta: profileMetaText(
            l10n,
            city: profile.city,
            monthsOnPlatform: profile.monthsOnPlatform,
          ),
          commercialLabel: profile.isCommercial
              ? l10n.ownProfileCommercial
              : null,
          avatar: avatar,
          cover: cover,
          coverAlt: profile.cover?.altText,
          onBack: onBack,
          onMore: isOwnProfile ? null : () => _openMenu(context),
          onAvatarTap: avatarImage == null
              ? null
              : () => viewProfileAvatar(
                  context,
                  title: profile.displayName,
                  url: avatarImage.url,
                  alt: avatarImage.altText,
                ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: DsSpacing.spacing16,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: DsSpacing.spacing16,
            children: [
              ProfileStats(
                created: '${profile.eventsCreated}',
                createdLabel: l10n.ownProfileEventsCreated,
                attended: '${profile.eventsAttended}',
                attendedLabel: l10n.ownProfileEventsAttended,
                reputation: reputation == null
                    ? null
                    : profileReputation(
                        l10n,
                        attendanceRatePercent: reputation.attendanceRatePercent,
                        cancellations90d: reputation.cancellations90d,
                        forceMajeureCancellations90d:
                            reputation.forceMajeureCancellations90d,
                        rateLabel: l10n.publicProfileRateLabel,
                      ),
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
