import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_profile/src/common/presentation/extensions/client_profile_context_x.dart';
import 'package:client_profile/src/features/profile_photos/presentation/blocs/photo_access/photo_access_bloc.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The full-screen state shown when access to the photo library or the camera
/// is denied: why access is needed, "Open settings", and a way back. The
/// profile is unchanged.
@RoutePage()
class PhotoAccessDeniedScreen extends StatelessWidget
    with UiFailureHandlerMixin
    implements AutoRouteWrapper {
  const PhotoAccessDeniedScreen({super.key});

  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider(
    create: (context) => context.di<PhotoAccessBloc>(),
    child: this,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<PhotoAccessBloc, PhotoAccessState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.status case ErrorStateStatus(:final failure)) {
          unawaited(
            handleFailure(
              failure,
              context,
              message: context.l10n.photoAccessSettingsNotOpened,
            ),
          );
        }
      },
      builder: (context, state) => Scaffold(
        appBar: DsAppBar(title: l10n.photoAccessTitle),
        body: SafeArea(
          child: DsAnswerPage(
            status: DsAnswerPageStatus.empty,
            illustration: StatusIllustration.empty,
            title: l10n.photoAccessTitle,
            description: l10n.photoAccessDescription,
            primaryActionLabel: l10n.photoAccessOpenSettings,
            primaryActionLoading: state.settingsButton.isLoading,
            onPrimaryAction: () => context.read<PhotoAccessBloc>().add(
              const PhotoAccessEvent.settingsPressed(),
            ),
            secondaryActionLabel: l10n.dismiss,
            onSecondaryAction: () => unawaited(context.router.maybePop()),
          ),
        ),
      ),
    );
  }
}
