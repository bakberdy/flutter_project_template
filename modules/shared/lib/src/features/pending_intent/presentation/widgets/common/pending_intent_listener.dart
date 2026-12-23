import 'dart:async';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/common/domain/entities/pending_intent.dart';
import 'package:shared/src/common/domain/entities/user.dart';
import 'package:shared/src/common/extensions/di_context_x.dart';
import 'package:shared/src/common/localization/shared_localization_context_x.dart';
import 'package:shared/src/common/navigation/client_main_tab.dart';
import 'package:shared/src/features/pending_intent/domain/entities/pending_resolution.dart';
import 'package:shared/src/features/pending_intent/presentation/blocs/pending_intent/pending_intent_bloc.dart';

/// Resumes what a signed-out person was about to do once sign-in or
/// registration has completed and the user is loaded. The session start of
/// the app calls [PendingIntentListenerState.resume] with the loaded user,
/// after the flow has left the navigator.
///
/// - A tab is selected in the shell through [onOpenTab].
/// - An action of one of the [actionTypes] is offered behind the prompt
///   "Continue with ...?" (the label comes from [actionLabel]) and runs
///   through [onRunAction] only on Confirm; Cancel or dismissing drops it. A
///   run that throws shows an error Snackbar. The intent is removed when
///   taken, so nothing runs twice.
/// - Nothing to resume (nothing pending, expired, unknown action type, a user
///   who may not resume) calls [onNothingToResume], so no stale tab request
///   stays behind.
/// - Whether the user may resume anything is decided by the use case behind
///   the Bloc; this widget only runs the UI effects.
/// - A second `resume` while one is running returns at once, so the prompt is
///   never shown twice.
///
/// The widget creates and closes its own [PendingIntentBloc]; it sits below
/// the root navigator ([navigatorKey]) and shows the prompt and the error
/// above it.
class PendingIntentListener extends StatefulWidget {
  const PendingIntentListener({
    required this.navigatorKey,
    required this.actionTypes,
    required this.actionLabel,
    required this.onRunAction,
    required this.onOpenTab,
    required this.onNothingToResume,
    required this.builder,
    super.key,
  });

  /// The root navigator: its context shows the prompt and the Snackbar.
  final GlobalKey<NavigatorState> navigatorKey;

  /// The [PendingAction.type]s the app knows how to run; an action of any
  /// other type is dropped.
  final Set<String> actionTypes;

  /// The localized name of the action of `type` for the prompt "Continue
  /// with <label>?". It must be a bare noun phrase that reads in that
  /// sentence in ru, kk and en (e.g. "saving the item"): no capital letter,
  /// no end punctuation, no verb of its own.
  final String Function(BuildContext context, String type) actionLabel;

  /// Runs the confirmed `action`; a thrown error is reported to the user.
  final Future<void> Function(BuildContext context, PendingAction action)
  onRunAction;

  /// Asks the shell to select `tab`.
  final void Function(ClientMainTab tab) onOpenTab;

  /// Nothing was resumed: drops a tab request that is still waiting for the
  /// shell.
  final VoidCallback onNothingToResume;

  /// Builds what sits below, with the call that resumes the intent.
  final Widget Function(
    BuildContext context,
    Future<void> Function(User user) resume,
  )
  builder;

  @override
  State<PendingIntentListener> createState() => PendingIntentListenerState();
}

class PendingIntentListenerState extends State<PendingIntentListener> {
  late final PendingIntentBloc _bloc = context.di<PendingIntentBloc>();
  bool _running = false;

  @override
  void dispose() {
    unawaited(_bloc.close());
    super.dispose();
  }

  /// The user signed in or registered and is loaded: resumes the pending
  /// intent, if any. Completes when the prompt is answered and the action
  /// has run.
  Future<void> resume(User user) async {
    if (_running) return;
    _running = true;
    try {
      final settled = _bloc.stream.firstWhere(
        (state) => !state.status.isLoading,
      );
      _bloc.add(
        PendingIntentEvent.resumeRequested(
          user: user,
          actionTypes: widget.actionTypes,
        ),
      );
      final state = await settled;
      if (!mounted) return;
      await _apply(state.resolution);
    } finally {
      _running = false;
    }
  }

  Future<void> _apply(PendingResolution? resolution) async {
    switch (resolution) {
      case null || NoPendingResolution():
        widget.onNothingToResume();
      case OpenPendingDestination(:final destination):
        switch (destination) {
          case PendingTabDestination(:final tab):
            widget.onOpenTab(tab);
        }
      case ConfirmPendingAction(:final action):
        await _offer(action);
    }
  }

  Future<void> _offer(PendingAction action) async {
    final overlayContext = widget.navigatorKey.currentContext;
    if (overlayContext == null || !overlayContext.mounted) return;
    final l10n = overlayContext.l10n;
    bool? confirmed;
    try {
      confirmed = await DsAlert.show<bool>(
        overlayContext,
        title: l10n.pendingActionTitle(
          widget.actionLabel(overlayContext, action.type),
        ),
        primaryAction: DsOverlayAction<bool>(
          label: l10n.pendingActionConfirm,
          value: true,
        ),
        secondaryAction: DsOverlayAction<bool>(
          label: l10n.pendingActionCancel,
          value: false,
        ),
      );
    } on Object {
      return;
    }
    if (confirmed != true || !mounted) return;

    final runContext = widget.navigatorKey.currentContext;
    if (runContext == null || !runContext.mounted) return;
    try {
      await widget.onRunAction(runContext, action);
    } on Object {
      final errorContext = widget.navigatorKey.currentContext;
      if (errorContext != null && errorContext.mounted) {
        DsSnackbar.show(
          errorContext,
          message: errorContext.l10n.pendingActionFailed,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, resume);
}
