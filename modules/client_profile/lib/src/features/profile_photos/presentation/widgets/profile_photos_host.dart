import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_profile/src/common/config/constants/client_profile_navigation_paths.dart';
import 'package:client_profile/src/common/presentation/extensions/client_profile_context_x.dart';
import 'package:client_profile/src/features/profile_photos/domain/entities/photo_outcome.dart';
import 'package:client_profile/src/features/profile_photos/domain/failures/photo_too_large_failure.dart';
import 'package:client_profile/src/features/profile_photos/domain/failures/photo_unsupported_format_failure.dart';
import 'package:client_profile/src/features/profile_photos/domain/repositories/profile_photos_repository.dart';
import 'package:client_profile/src/features/profile_photos/presentation/blocs/profile_photos/profile_photos_bloc.dart';
import 'package:client_profile/src/features/profile_photos/presentation/widgets/own_profile_photos.dart';
import 'package:client_profile/src/features/profile_photos/presentation/widgets/photo_action_sheet.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The avatar actions of the own profile: the change button opens the action
/// sheet. The new photo shows at once; the button that started the upload
/// shows its loading state, and results are told in Snackbars ("Photo
/// updated", "Photo removed"). A denied library or camera opens a full-screen
/// state. Creates its own [ProfilePhotosBloc]. It does not know the account
/// page: [hasPhoto] tells whether a photo is shown and [builder] draws the
/// page with the `OwnProfilePhotos` to wire in.
class ProfilePhotosHost extends StatelessWidget {
  const ProfilePhotosHost({
    required this.hasPhoto,
    required this.onChanged,
    required this.builder,
    super.key,
  });

  /// Whether the profile has a photo now.
  final bool Function() hasPhoto;

  /// The photo was changed or removed: the profile loads again.
  final VoidCallback onChanged;

  final Widget Function(BuildContext context, OwnProfilePhotos photos) builder;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) => context.di<ProfilePhotosBloc>(),
    child: _ProfilePhotosHostView(
      hasPhoto: hasPhoto,
      onChanged: onChanged,
      builder: builder,
    ),
  );
}

class _ProfilePhotosHostView extends StatelessWidget
    with UiFailureHandlerMixin {
  const _ProfilePhotosHostView({
    required this.hasPhoto,
    required this.onChanged,
    required this.builder,
  });

  final bool Function() hasPhoto;
  final VoidCallback onChanged;

  final Widget Function(BuildContext context, OwnProfilePhotos photos) builder;

  void _change(BuildContext context, PhotoSource source) =>
      context.read<ProfilePhotosBloc>().add(
        ProfilePhotosEvent.changeRequested(
          source: source,
          editorTitle: context.l10n.photoEditorTitle,
        ),
      );

  Future<void> _onTap(BuildContext context) async {
    final bloc = context.read<ProfilePhotosBloc>();
    // One action at a time.
    if (!bloc.state.changeButton.isEnabled) return;
    final action = await PhotoActionSheet.show(
      context,
      hasPhoto: !bloc.state.hidden && hasPhoto(),
    );
    if (action == null || !context.mounted) return;
    switch (action) {
      case PhotoAction.library:
        _change(context, PhotoSource.library);
      case PhotoAction.camera:
        _change(context, PhotoSource.camera);
      case PhotoAction.remove:
        bloc.add(const ProfilePhotosEvent.removeRequested());
    }
  }

  void _onOutcome(BuildContext context, ProfilePhotosState state) {
    final l10n = context.l10n;
    switch (state.outcome) {
      case PhotoUpdated():
        onChanged();
        DsSnackbar.show(
          context,
          message: l10n.photoUpdated,
          tone: DsSnackbarTone.success,
        );
      case PhotoRemoved():
        onChanged();
        DsSnackbar.show(context, message: l10n.photoRemoved);
      case PhotoAccessDenied():
        unawaited(
          context.router.root.pushPath(
            ClientProfileNavigationPaths.photoAccessDenied,
          ),
        );
      case PhotoFailed(:final failure):
        unawaited(
          handleFailure(
            failure,
            context,
            message: _failureText(context, failure),
          ),
        );
      case PhotoUnchanged():
      case null:
        break;
    }
  }

  /// The reason, named in the Snackbar.
  static String _failureText(BuildContext context, Failure failure) =>
      switch (failure) {
        PhotoTooLargeFailure() => context.l10n.photoErrorTooLarge,
        PhotoUnsupportedFormatFailure() => context.l10n.photoErrorFormat,
        _ => failure.messageTextOrDefault(context),
      };

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProfilePhotosBloc, ProfilePhotosState>(
      listenWhen: (previous, current) =>
          previous.outcomeSerial != current.outcomeSerial,
      listener: _onOutcome,
      builder: (context, state) {
        return builder(
          context,
          OwnProfilePhotos(
            changeButton: state.changeButton,
            uploadProgress: state.progress,
            hideAvatar: state.hidden,
            onChangeTap: () => unawaited(_onTap(context)),
          ),
        );
      },
    );
  }
}
