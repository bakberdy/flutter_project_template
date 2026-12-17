import 'dart:async';

import 'package:client_profile/src/common/presentation/models/own_profile_photos.dart';
import 'package:client_profile/src/features/own_profile/presentation/blocs/own_profile/own_profile_bloc.dart';
import 'package:client_profile/src/features/own_profile/presentation/widgets/own_profile_content.dart';
import 'package:client_profile/src/features/own_profile/presentation/widgets/own_profile_load_state.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The signed-in user's own profile (BRQ-02 S1, S2, S3, S7, AC1, AC3):
/// cover, avatar,
/// name, stats, reputation and the private reliability, with loading,
/// offline and error states and Retry. Needs an [OwnProfileBloc] above it.
///
/// It is a plain column, so a screen can place it in any scroll view; pull
/// to refresh is [refresh]. A refresh that fails keeps the profile on
/// screen and tells the failure.
class OwnProfileView extends StatelessWidget with UiFailureHandlerMixin {
  const OwnProfileView({
    this.onSettings,
    this.onEdit,
    this.requestsRow,
    this.photos,
    super.key,
  });

  /// The Settings action on the cover.
  final VoidCallback? onSettings;

  /// The Edit action next to the avatar.
  final VoidCallback? onEdit;

  /// The "My requests" row under the reliability.
  final Widget? requestsRow;

  /// The photo actions (Story 102.4); see [OwnProfilePhotos].
  final OwnProfilePhotos? photos;

  /// Loads the profile again; completes when the request ends.
  static Future<void> refresh(BuildContext context) {
    final bloc = context.read<OwnProfileBloc>()
      ..add(const OwnProfileEvent.retried());
    return bloc.stream.firstWhere(
      (state) => !state.status.isLoading,
      // A bloc closed mid-refresh ends the wait instead of throwing.
      orElse: () => bloc.state,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<OwnProfileBloc, OwnProfileState>(
      listenWhen: (previous, current) =>
          current.profile != null &&
          current.status is ErrorStateStatus &&
          previous.status != current.status,
      listener: (context, state) {
        final status = state.status;
        if (status is ErrorStateStatus) {
          unawaited(handleFailure(status.failure, context));
        }
      },
      builder: (context, state) {
        final profile = state.profile;
        if (profile != null) {
          return OwnProfileContent(
            profile: profile,
            onSettings: onSettings,
            onEdit: onEdit,
            requestsRow: requestsRow,
            photos: photos,
            refreshing: state.status.isLoading,
          );
        }
        return OwnProfileLoadState(
          failure: switch (state.status) {
            ErrorStateStatus(:final failure) => failure,
            LoadingStateStatus() => state.failure,
            _ => null,
          },
          retrying: state.status.isLoading,
          onRetry: () => context.read<OwnProfileBloc>().add(
            const OwnProfileEvent.retried(),
          ),
        );
      },
    );
  }
}
