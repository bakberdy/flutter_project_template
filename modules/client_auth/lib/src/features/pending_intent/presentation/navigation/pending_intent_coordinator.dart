import 'dart:async';

import 'package:client_auth/src/common/presentation/extensions/client_auth_context_x.dart';
import 'package:client_auth/src/features/pending_intent/domain/entities/pending_resolution.dart';
import 'package:client_auth/src/features/pending_intent/domain/usecases/clear_pending_intent_use_case.dart';
import 'package:client_auth/src/features/pending_intent/domain/usecases/resolve_pending_intent_use_case.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// Resumes what a guest was about to do once sign-in or registration has
/// completed and the user is loaded (BRQ-01 S2, S11, R4, A5, A26, AC4;
/// Story 101.7, D4, D6). The session start of the app calls [resume] with
/// the loaded user, after the flow has left the navigator.
///
/// - A tab is selected in the shell through [selectTab]; a profile or a
///   request opens through [openPath].
/// - An action with a registered handler is offered behind a prompt and
///   runs only on Confirm; Cancel or dismissing drops it. A handler that
///   throws shows an error Snackbar. The intent is removed when taken, so
///   nothing runs twice.
/// - Whether the user may resume anything is decided by
///   [ResolvePendingIntentUseCase]; this class only runs the UI effects.
/// - A second call while one is running returns at once, so the prompt is
///   never shown twice.
class PendingIntentCoordinator {
  /// The use cases and the log are the module's own; they are read from the
  /// container unless a caller passes them.
  PendingIntentCoordinator({
    required this.handlers,
    required this.openPath,
    required this.selectTab,
    required this.dropTab,
    required this.context,
    ResolvePendingIntentUseCase? resolveUseCase,
    ClearPendingIntentUseCase? clearUseCase,
    Talker? talker,
  }) : _resolveUseCase = resolveUseCase ?? sl<ResolvePendingIntentUseCase>(),
       _clearUseCase = clearUseCase ?? sl<ClearPendingIntentUseCase>(),
       _talker = talker ?? sl<Talker>();

  bool _running = false;

  final PendingActionRegistry handlers;
  final void Function(String path) openPath;

  /// Asks the shell to select a tab.
  final void Function(ClientMainTab tab) selectTab;

  /// Drops a tab request that is still waiting for the shell.
  final void Function() dropTab;

  /// The context of the root navigator, or null before it exists.
  final BuildContext? Function() context;

  final ResolvePendingIntentUseCase _resolveUseCase;
  final ClearPendingIntentUseCase _clearUseCase;
  final Talker _talker;

  /// The user signed in or registered and is loaded: resumes the pending
  /// intent, if any.
  Future<void> resume(User user) async {
    if (_running) return;
    _running = true;
    try {
      await _resume(user);
    } finally {
      _running = false;
    }
  }

  Future<void> _resume(User user) async {
    final result = await _resolveUseCase(
      ResolvePendingIntentParams(user: user, handlers: handlers),
    );
    final resolution = result.fold((_) => null, (resolution) => resolution);
    switch (resolution) {
      case null || NoPendingResolution():
        // Nothing to resume: no stale tab request stays behind.
        dropTab();
      case OpenPendingDestination(:final destination):
        _open(destination);
      case ConfirmPendingAction(:final action):
        await _offer(action);
    }
  }

  /// Forgets the pending intent (sign-out, another account signing in).
  Future<void> clear() async {
    dropTab();
    await _clearUseCase(const NoParams());
  }

  void _open(PendingDestination destination) {
    switch (destination) {
      case PendingRequestDestination(:final requestId):
        _openPath(ClientProfilePaths.requestDetailOf(requestId));
      case PendingTabDestination(:final tab):
        selectTab(tab);
      case PendingProfileDestination(:final userId):
        _openPath(ClientProfilePaths.publicProfileOf(userId));
    }
  }

  /// Without an opener the shell stays where it is; a failing opener is
  /// logged and the shell stays too.
  void _openPath(String path) {
    try {
      openPath(path);
    } on Object catch (error, stackTrace) {
      _talker.error('Pending route failed', error, stackTrace);
    }
  }

  Future<void> _offer(PendingAction action) async {
    final handler = handlers.handlerFor(action.type);
    final overlayContext = context();
    if (handler == null || overlayContext == null || !overlayContext.mounted) {
      return;
    }
    final l10n = overlayContext.l10n;
    bool? confirmed;
    try {
      confirmed = await DsAlert.show<bool>(
        overlayContext,
        title: l10n.pendingActionTitle(handler.label(overlayContext)),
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
    if (confirmed != true) return;

    final runContext = context();
    if (runContext == null || !runContext.mounted) return;
    try {
      await handler.run(runContext, action);
    } on Object {
      final errorContext = context();
      if (errorContext != null && errorContext.mounted) {
        DsSnackbar.show(
          errorContext,
          message: errorContext.l10n.pendingActionFailed,
        );
      }
    }
  }
}
