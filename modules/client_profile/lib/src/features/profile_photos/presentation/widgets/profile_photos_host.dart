import 'dart:async';

import 'package:client_profile/src/common/presentation/extensions/client_profile_context_x.dart';
import 'package:client_profile/src/common/presentation/helpers/profile_media.dart';
import 'package:client_profile/src/common/presentation/models/own_profile_photos.dart';
import 'package:client_profile/src/features/profile_photos/domain/entities/photo_kind.dart';
import 'package:client_profile/src/features/profile_photos/domain/entities/profile_photo.dart';
import 'package:client_profile/src/features/profile_photos/domain/failures/photo_too_large_failure.dart';
import 'package:client_profile/src/features/profile_photos/domain/failures/photo_unsupported_format_failure.dart';
import 'package:client_profile/src/features/profile_photos/presentation/blocs/profile_photos/profile_photos_bloc.dart';
import 'package:client_profile/src/features/profile_photos/presentation/widgets/photo_access_denied_screen.dart';
import 'package:client_profile/src/features/profile_photos/presentation/widgets/photo_action_sheet.dart';
import 'package:client_profile/src/features/profile_photos/presentation/widgets/photo_description_sheet.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The photo actions of the own profile (BRQ-02 S9): a tap on the avatar
/// or the cover opens the action sheet, or the device picker straight away
/// when there is no photo. The new photo shows at once with upload progress;
/// results are told in Snackbars ("Photo updated", "Photo removed" with
/// "Undo"); a denied library opens a full-screen state. Needs a
/// [ProfilePhotosBloc] above it. It does not know the profile screen:
/// [photoOf] tells the photo now shown and [builder] draws the profile with
/// the `OwnProfilePhotos` to wire in.
class ProfilePhotosHost extends StatelessWidget {
  const ProfilePhotosHost({
    required this.photoOf,
    required this.builder,
    super.key,
  });

  /// The photo of `kind` now on the profile; null when there is none.
  final ProfilePhoto? Function(PhotoKind kind) photoOf;

  final Widget Function(BuildContext context, OwnProfilePhotos photos) builder;

  void _change(BuildContext context, PhotoKind kind) =>
      context.read<ProfilePhotosBloc>().add(
        ProfilePhotosEvent.changeRequested(
          kind: kind,
          editorTitle: context.l10n.photoEditorTitle,
        ),
      );

  Future<void> _onTap(BuildContext context, PhotoKind kind) async {
    final bloc = context.read<ProfilePhotosBloc>();
    // One action at a time.
    if (bloc.state.uploading != null) return;
    final photo = bloc.state.hidden.contains(kind) ? null : photoOf(kind);
    if (photo == null) {
      _change(context, kind);
      return;
    }
    final action = await PhotoActionSheet.show(context, kind);
    if (action == null || !context.mounted) return;
    switch (action) {
      case PhotoAction.change:
        _change(context, kind);
      case PhotoAction.describe:
        await _describe(context, kind, photo);
      case PhotoAction.remove:
        bloc.add(
          ProfilePhotosEvent.removeRequested(
            kind: kind,
            mediaId: photo.mediaId,
          ),
        );
    }
  }

  Future<void> _describe(
    BuildContext context,
    PhotoKind kind,
    ProfilePhoto photo,
  ) async {
    final mediaId = photo.mediaId;
    if (mediaId == null) return;
    final l10n = context.l10n;
    await PhotoDescriptionSheet.show(
      context,
      bloc: context.read<ProfilePhotosBloc>(),
      mediaId: mediaId,
      current: photo.altText,
      title: kind == PhotoKind.avatar ? l10n.photoDescribe : l10n.coverDescribe,
    );
  }

  void _onOutcome(BuildContext context, ProfilePhotosState state) {
    final l10n = context.l10n;
    final bloc = context.read<ProfilePhotosBloc>();
    switch (state.outcome) {
      case PhotoUpdated(:final kind):
        // The old photo must not stay on any screen (UX-DR8).
        final old = photoOf(kind);
        if (old != null) {
          profileImageProvider(
            context,
            old.url,
            logicalWidth: 128,
          )?.evict().ignore();
        }
        DsSnackbar.show(
          context,
          message: l10n.photoUpdated,
          tone: DsSnackbarTone.success,
        );
      case PhotoRemoved(:final kind, :final mediaId):
        DsSnackbar.show(
          context,
          message: l10n.photoRemoved,
          actionLabel: mediaId == null ? null : l10n.photoUndo,
          showTimer: true,
          onAction: mediaId == null
              ? null
              : () => bloc.add(
                  ProfilePhotosEvent.undoRequested(
                    kind: kind,
                    mediaId: mediaId,
                  ),
                ),
        );
      case PhotoDescribed():
        DsSnackbar.show(
          context,
          message: l10n.photoDescriptionSaved,
          tone: DsSnackbarTone.success,
        );
      case PhotoAccessDenied():
        Navigator.of(context, rootNavigator: true).push<void>(
          MaterialPageRoute<void>(
            fullscreenDialog: true,
            builder: (_) => PhotoAccessDeniedScreen(
              onOpenSettings: () => bloc.add(
                const ProfilePhotosEvent.settingsRequested(),
              ),
            ),
          ),
        );
      case PhotoFailed(:final failure):
        DsSnackbar.show(
          context,
          message: _failureText(context, failure),
          tone: DsSnackbarTone.error,
        );
      case null:
        break;
    }
  }

  /// The reason, named in the Snackbar (BRQ-02 A14, A19).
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
        final uploading = state.uploading;
        return builder(
          context,
          OwnProfilePhotos(
            upload: switch (uploading) {
              PhotoKind.avatar => ProfileUpload.avatar,
              PhotoKind.cover => ProfileUpload.cover,
              null => ProfileUpload.none,
            },
            uploadProgress: state.progress,
            hideAvatar: state.hidden.contains(PhotoKind.avatar),
            hideCover: state.hidden.contains(PhotoKind.cover),
            onAvatarTap: () => unawaited(_onTap(context, PhotoKind.avatar)),
            onCoverTap: () => unawaited(_onTap(context, PhotoKind.cover)),
          ),
        );
      },
    );
  }
}
