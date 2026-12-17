import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_profile/src/common/presentation/extensions/client_profile_context_x.dart';
import 'package:client_profile/src/features/profile_editor/domain/entities/profile_editor_data.dart';
import 'package:client_profile/src/features/profile_editor/domain/failures/catalog_item_invalid_failure.dart';
import 'package:client_profile/src/features/profile_editor/presentation/blocs/profile_editor/profile_editor_bloc.dart';
import 'package:client_profile/src/features/profile_editor/presentation/extensions/profile_editor_failure_text_x.dart';
import 'package:client_profile/src/features/profile_editor/presentation/widgets/profile_editor_form.dart';
import 'package:client_profile/src/features/profile_editor/presentation/widgets/profile_editor_load_state.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The profile editor (BRQ-02 S4.1, R14): name, interests, languages and
/// city; avatar and cover are changed from the own profile only. Saving
/// shows a "Saved" Snackbar and closes with `true`, so the profile reloads;
/// leaving with unsaved changes asks first.
@RoutePage()
class ProfileEditorScreen extends StatelessWidget implements AutoRouteWrapper {
  const ProfileEditorScreen({super.key});

  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider(
    create: (_) => context.di<ProfileEditorBloc>()
      ..add(
        ProfileEditorEvent.started(
          languageCode: Localizations.localeOf(context).languageCode,
        ),
      ),
    child: this,
  );

  Future<bool?> _confirmDiscard(BuildContext context) => DsAlert.show<bool>(
    context,
    title: context.l10n.profileEditDiscardChangesTitle,
    description: context.l10n.profileEditDiscardChangesMessage,
    tone: DsOverlayTone.error,
    primaryAction: DsOverlayAction(
      label: context.l10n.profileEditDiscardChanges,
      value: true,
      destructive: true,
    ),
    secondaryAction: DsOverlayAction(
      label: context.l10n.dismiss,
      value: false,
    ),
  );

  void _onSaveChanged(BuildContext context, ProfileEditorState state) {
    final status = state.saveStatus;
    final l10n = context.l10n;
    switch (status) {
      case SuccessStateStatus():
        DsSnackbar.show(
          context,
          message: l10n.profileEditorSaved,
          tone: DsSnackbarTone.success,
        );
        unawaited(context.router.maybePop(true));
      case ErrorStateStatus(:final failure):
        // A name problem shows under the field, nothing else to say.
        if (failure.displayNameMessage(context) != null) return;
        if (failure is CatalogItemInvalidFailure) {
          DsSnackbar.show(
            context,
            message: l10n.profileEditorCatalogInvalid,
            tone: DsSnackbarTone.error,
          );
          // Choose again from the reloaded catalog.
          context.read<ProfileEditorBloc>().add(
            ProfileEditorEvent.started(
              languageCode: Localizations.localeOf(context).languageCode,
            ),
          );
          return;
        }
        DsSnackbar.show(
          context,
          message: failure.messageTextOrDefault(context),
          tone: DsSnackbarTone.error,
        );
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<ProfileEditorBloc, ProfileEditorState>(
      listenWhen: (previous, current) =>
          previous.saveStatus != current.saveStatus,
      listener: _onSaveChanged,
      builder: (context, state) {
        final data = state.data;
        final draft = state.draft;
        final saving = state.saveStatus.isLoading;
        return PopScope(
          canPop: !state.dirty || saving,
          onPopInvokedWithResult: (didPop, result) async {
            if (didPop) return;
            final discard = await _confirmDiscard(context);
            if ((discard ?? false) && context.mounted) {
              context.router.pop();
            }
          },
          child: Scaffold(
            appBar: DsModalAppBar(
              title: l10n.profileEditTitle,
              cancelLabel: l10n.profileEditorCancel,
              confirmLabel: l10n.profileEditorDone,
              confirmLoading: saving,
              onConfirm: state.dirty && draft != null
                  ? () => context.read<ProfileEditorBloc>().add(
                      const ProfileEditorEvent.saved(),
                    )
                  : null,
            ),
            body: SafeArea(
              child: switch ((data, draft)) {
                (final ProfileEditorData data, final draft?) =>
                  ProfileEditorForm(
                    data: data,
                    draft: draft,
                    saving: saving,
                    nameError: state.saveFailure?.displayNameMessage(context),
                  ),
                _ => ProfileEditorLoadState(
                  failure: switch (state.loadStatus) {
                    ErrorStateStatus(:final failure) => failure,
                    LoadingStateStatus() => state.loadFailure,
                    _ => null,
                  },
                  retrying: state.loadStatus.isLoading,
                  onRetry: () => context.read<ProfileEditorBloc>().add(
                    ProfileEditorEvent.started(
                      languageCode: Localizations.localeOf(
                        context,
                      ).languageCode,
                    ),
                  ),
                ),
              },
            ),
          ),
        );
      },
    );
  }
}
