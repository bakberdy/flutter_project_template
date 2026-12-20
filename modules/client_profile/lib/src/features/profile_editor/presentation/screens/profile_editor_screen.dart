import 'package:auto_route/auto_route.dart';
import 'package:client_profile/src/common/presentation/extensions/client_profile_context_x.dart';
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

/// The profile editor: the name; the avatar is changed from the own profile
/// only. Saving
/// shows a "Saved" Snackbar and closes with `true`, so the profile reloads;
/// leaving with unsaved changes asks first.
@RoutePage()
class ProfileEditorScreen extends StatelessWidget implements AutoRouteWrapper {
  const ProfileEditorScreen({super.key});

  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider(
    create: (_) =>
        context.di<ProfileEditorBloc>()
          ..add(const ProfileEditorEvent.started()),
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

  /// The save ended: it went through or failed.
  void _onSaveEnded(BuildContext context, ProfileEditorState state) {
    final status = state.status;
    final l10n = context.l10n;
    switch (status) {
      case SuccessStateStatus():
        DsSnackbar.show(
          context,
          message: l10n.profileEditorSaved,
          tone: DsSnackbarTone.success,
        );
        // A plain pop: this frame's `PopScope` still holds the dirty state
        // the save just cleared, and would ask to discard the saved name.
        context.router.pop(true);
      case ErrorStateStatus(:final failure):
        // A name problem shows under the field, nothing else to say.
        if (failure.displayNameMessage(context) != null) return;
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
          previous.saveButton.isLoading && !current.saveButton.isLoading,
      listener: _onSaveEnded,
      builder: (context, state) {
        final draft = state.draft;
        final saving = state.saveButton.isLoading;
        final save = state.saveButton.isEnabled
            ? () => context.read<ProfileEditorBloc>().add(
                const ProfileEditorEvent.saved(),
              )
            : null;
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
              onConfirm: save,
            ),
            body: SafeArea(
              child: draft == null
                  ? ProfileEditorLoadState(
                      failure: switch (state.status) {
                        ErrorStateStatus(:final failure) => failure,
                        _ => null,
                      },
                      retrying: state.retryButton.isLoading,
                      onRetry: () => context.read<ProfileEditorBloc>().add(
                        const ProfileEditorEvent.retried(),
                      ),
                    )
                  : ProfileEditorForm(
                      draft: draft,
                      saving: saving,
                      nameError: switch (state.status) {
                        ErrorStateStatus(:final failure) =>
                          failure.displayNameMessage(context),
                        _ => null,
                      },
                      onSubmit: saving ? null : save,
                    ),
            ),
          ),
        );
      },
    );
  }
}
