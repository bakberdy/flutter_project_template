import 'package:client_profile/src/common/presentation/extensions/client_profile_context_x.dart';
import 'package:client_profile/src/features/delete_account/presentation/blocs/delete_account/delete_account_bloc.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The confirmation of the account deletion (irreversible, BRQ-02 S5, AC8).
/// Confirm sends the request and the sheet stays open with the loading state
/// on the confirm button; it closes when the request has answered (a failure
/// is shown by the screen, a success hands the deletion to the shell).
/// Dismiss closes it and changes nothing.
abstract final class DeleteAccountConfirmSheet {
  static Future<void> show(BuildContext context) {
    final bloc = context.read<DeleteAccountBloc>();
    return DsBottomSheet.show<void>(
      context,
      useRootNavigator: true,
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: const _Content(),
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<DeleteAccountBloc>();
    return BlocConsumer<DeleteAccountBloc, DeleteAccountState>(
      listenWhen: (previous, current) =>
          previous.requestStatus.isLoading && !current.requestStatus.isLoading,
      listener: (context, state) {
        // Close only this sheet, and only while it is the top route.
        if (ModalRoute.of(context)?.isCurrent ?? false) {
          Navigator.of(context).pop();
        }
      },
      builder: (context, state) {
        final busy = state.requestStatus.isLoading;
        return DsBottomSheet<void>(
          type: DsBottomSheetType.alert,
          title: l10n.deleteAccountDialogTitle,
          content: l10n.deleteAccountDialogMessage,
          tone: DsOverlayTone.error,
          primaryAction: DsOverlayAction<void>(
            label: l10n.deleteAccountConfirm,
            destructive: true,
            closes: false,
            loading: busy,
            enabled: !busy,
            onPressed: () => bloc.add(const DeleteAccountEvent.confirmed()),
          ),
          secondaryAction: DsOverlayAction<void>(
            label: l10n.dismiss,
            enabled: !busy,
          ),
        );
      },
    );
  }
}
