import 'dart:async';

import 'package:client_profile/src/common/presentation/extensions/client_profile_context_x.dart';
import 'package:client_profile/src/features/sessions/presentation/blocs/sessions/sessions_bloc.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The confirmation of a sign-out of devices. Confirm starts the request and
/// the sheet stays open with the loading state on the confirm button, then
/// closes when the request has answered (the failure, if any, is shown by the
/// screen); Dismiss closes it and changes nothing.
abstract final class SessionConfirmSheet {
  static Future<void> show(
    BuildContext context, {
    required String title,
    required String message,
    required String action,
    required SessionsEvent event,
  }) {
    final bloc = context.read<SessionsBloc>();
    return DsBottomSheet.show<void>(
      context,
      useRootNavigator: true,
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: _Content(
          title: title,
          message: message,
          action: action,
          event: event,
        ),
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({
    required this.title,
    required this.message,
    required this.action,
    required this.event,
  });

  final String title;
  final String message;
  final String action;
  final SessionsEvent event;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<SessionsBloc>();
    return BlocConsumer<SessionsBloc, SessionsState>(
      listenWhen: (previous, current) =>
          previous.confirmButton.isLoading && !current.confirmButton.isLoading,
      listener: (context, state) {
        // Close only this sheet, and only while it is the top route.
        if (ModalRoute.of(context)?.isCurrent ?? false) {
          Navigator.of(context).pop();
        }
      },
      builder: (context, state) => DsBottomSheet<void>(
        type: DsBottomSheetType.alert,
        title: title,
        content: message,
        tone: DsOverlayTone.error,
        primaryAction: DsOverlayAction<void>(
          label: action,
          destructive: true,
          closes: false,
          loading: state.confirmButton.isLoading,
          enabled: state.confirmButton.isEnabled,
          onPressed: () => bloc.add(event),
        ),
        secondaryAction: DsOverlayAction<void>(
          label: context.l10n.dismiss,
          enabled: !state.confirmButton.isLoading,
        ),
      ),
    );
  }
}
