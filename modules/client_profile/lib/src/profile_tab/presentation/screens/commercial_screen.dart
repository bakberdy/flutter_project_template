import 'package:auto_route/auto_route.dart';
import 'package:client_profile/src/common/presentation/extensions/client_profile_context_x.dart';
import 'package:client_profile/src/features/commercial/presentation/blocs/commercial/commercial_bloc.dart';
import 'package:client_profile/src/features/commercial/presentation/widgets/commercial_status_group.dart';
import 'package:client_profile/src/features/own_profile/presentation/blocs/own_profile/own_profile_bloc.dart';
import 'package:client_profile/src/features/own_profile/presentation/widgets/own_profile_load_state.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// Settings → "Commercial activity" (BRQ-02 S7, R9, R10): the declaration
/// has its own page, so a stray tap on the profile cannot change it. The
/// switch shows what the own profile says, so it waits for the profile.
@RoutePage()
class CommercialScreen extends StatelessWidget implements AutoRouteWrapper {
  const CommercialScreen({super.key});

  @override
  Widget wrappedRoute(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (context) =>
            context.di<OwnProfileBloc>()..add(const OwnProfileEvent.started()),
      ),
      BlocProvider(create: (context) => context.di<CommercialBloc>()),
    ],
    child: this,
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: DsAppBar(title: context.l10n.commercialScreenTitle),
    body: SafeArea(
      child: BlocBuilder<OwnProfileBloc, OwnProfileState>(
        builder: (context, state) {
          final profile = state.profile;
          if (profile == null) {
            return OwnProfileLoadState(
              failure: switch (state.status) {
                ErrorStateStatus(:final failure) => failure,
                LoadingStateStatus() => state.failure,
                _ => null,
              },
              loading: const _CommercialSkeleton(),
              retrying: state.status.isLoading,
              onRetry: () => context.read<OwnProfileBloc>().add(
                const OwnProfileEvent.retried(),
              ),
            );
          }
          return SingleChildScrollView(
            child: DsListView(
              groups: [
                CommercialStatusGroup(
                  isCommercial: profile.isCommercial,
                  setByModerator: profile.isCommercialSetByModerator,
                ),
              ],
            ),
          );
        },
      ),
    ),
  );
}

class _CommercialSkeleton extends StatelessWidget {
  const _CommercialSkeleton();

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: context.l10n.ownProfileLoadingTitle,
    child: const Padding(
      padding: EdgeInsets.all(DsSpacing.spacing16),
      child: DsSkeleton(shimmer: true),
    ),
  );
}
