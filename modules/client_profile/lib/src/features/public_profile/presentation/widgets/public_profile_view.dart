import 'package:client_profile/src/features/public_profile/presentation/blocs/public_profile/public_profile_bloc.dart';
import 'package:client_profile/src/features/public_profile/presentation/widgets/public_profile_content.dart';
import 'package:client_profile/src/features/public_profile/presentation/widgets/public_profile_load_state.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Someone else's profile (BRQ-02 S1, S2, A1, A2, AC1, AC2): the profile, or
/// its loading, offline, error, "Profile not available" and "Deleted user"
/// states. Needs a [PublicProfileBloc] above it.
class PublicProfileView extends StatelessWidget {
  const PublicProfileView({required this.onBack, super.key});

  /// Leaves the screen.
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PublicProfileBloc, PublicProfileState>(
      builder: (context, state) {
        final profile = state.profile;
        if (profile != null) {
          return SingleChildScrollView(
            child: PublicProfileContent(profile: profile, onBack: onBack),
          );
        }
        return PublicProfileLoadState(
          failure: switch (state.status) {
            ErrorStateStatus(:final failure) => failure,
            LoadingStateStatus() => state.failure,
            _ => null,
          },
          retrying: state.status.isLoading,
          onRetry: () => context.read<PublicProfileBloc>().add(
            const PublicProfileEvent.retried(),
          ),
          onBack: onBack,
        );
      },
    );
  }
}
