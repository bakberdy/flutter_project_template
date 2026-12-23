import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_profile/src/common/presentation/extensions/client_profile_context_x.dart';
import 'package:client_profile/src/features/sessions/domain/entities/device_session.dart';
import 'package:client_profile/src/features/sessions/presentation/blocs/sessions/sessions_bloc.dart';
import 'package:client_profile/src/features/sessions/presentation/widgets/session_confirm_sheet.dart';
import 'package:client_profile/src/features/sessions/presentation/widgets/session_list_item.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// Devices and sessions: where the user is signed
/// in, with this device marked; swipe a row to sign that device out, or
/// "Sign out all other devices" (disabled and replaced by the empty state
/// when there are none). Revoking this device signs the user out.
@RoutePage()
class SessionsScreen extends StatelessWidget
    with UiFailureHandlerMixin
    implements AutoRouteWrapper {
  const SessionsScreen({super.key});

  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          context.di<SessionsBloc>()..add(const SessionsEvent.started()),
      child: this,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SessionsBloc, SessionsState>(
      listenWhen: (previous, current) =>
          (previous.transientActionFailure == null &&
              current.transientActionFailure != null) ||
          (!previous.signedOutThisDevice && current.signedOutThisDevice) ||
          (!previous.listStatus.isError &&
              current.listStatus.isError &&
              current.listShown),
      listener: _onChanged,
      builder: (context, state) {
        return Scaffold(
          appBar: DsAppBar(title: context.l10n.sessionsTitle),
          body: state.listShown
              ? _SessionsList(state: state)
              : _LoadState(
                  status: state.listStatus,
                  retryButton: state.retryButton,
                ),
        );
      },
    );
  }

  Future<void> _onChanged(BuildContext context, SessionsState state) async {
    if (state.signedOutThisDevice) {
      // Revoking this device is sign-out; the app closes this page with it.
      context.read<NavigationBloc>().add(const NavigationEvent.loggedOut());
      return;
    }
    final bloc = context.read<SessionsBloc>();
    final failure =
        state.transientActionFailure ??
        switch (state.listStatus) {
          ErrorStateStatus(:final failure) => failure,
          _ => null,
        };
    if (failure == null) return;
    await handleFailure(failure, context);
    bloc.add(const SessionsEvent.transientFailureAcknowledged());
  }
}

class _LoadState extends StatelessWidget {
  const _LoadState({required this.status, required this.retryButton});

  /// The load; anything but an error shows the loading state.
  final StateStatus status;

  /// Retry; while a retry runs the failure stays on screen and Retry loads.
  final ButtonStatus retryButton;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final status = this.status;
    if (status is! ErrorStateStatus) {
      return DsAnswerPage(
        status: DsAnswerPageStatus.loading,
        title: l10n.ownProfileLoadingTitle,
        description: l10n.ownProfileLoadingDescription,
      );
    }
    final failure = status.failure;
    final offline = failure is NoConnectionFailure;
    return DsAnswerPage(
      status: offline ? DsAnswerPageStatus.offline : DsAnswerPageStatus.error,
      illustration: offline
          ? StatusIllustration.offline
          : StatusIllustration.error,
      title: offline ? l10n.sessionsOfflineTitle : l10n.sessionsErrorTitle,
      description: failure.messageTextOrDefault(context),
      primaryActionLabel: l10n.sessionsRetry,
      onPrimaryAction: () =>
          context.read<SessionsBloc>().add(const SessionsEvent.retried()),
      primaryActionLoading: retryButton.isLoading,
    );
  }
}

class _SessionsList extends StatelessWidget {
  const _SessionsList({required this.state});

  final SessionsState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<SessionsBloc>();
    final current = state.sessions.current;
    final others = state.sessions.others;
    return DsRefreshIndicator(
      onRefresh: () async {
        bloc.add(const SessionsEvent.refreshed());
        await bloc.stream.firstWhere((state) => !state.listStatus.isLoading);
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(DsSpacing.spacing16),
        children: [
          if (current.isNotEmpty)
            DsListGroup(
              children: [
                for (final session in current)
                  _SessionRow(
                    session: session,
                    button:
                        state.revokeButtons[session.id] ??
                        ButtonStatus.disabled,
                    onRevoke: _confirmCurrent,
                  ),
              ],
            ),
          const SizedBox(height: DsSpacing.spacing24),
          DsListGroup(
            children: [
              if (others.isEmpty)
                DsSettingsRow(
                  title: l10n.sessionsOthersEmptyTitle,
                  description: l10n.sessionsOthersEmptyDescription,
                  accessory: DsSettingsAccessory.none,
                )
              else
                for (final session in others)
                  _SessionRow(
                    session: session,
                    button:
                        state.revokeButtons[session.id] ??
                        ButtonStatus.disabled,
                    onRevoke: _confirmOther,
                  ),
            ],
          ),
          const SizedBox(height: DsSpacing.spacing24),
          DsListGroup(
            children: [
              DsListAction(
                title: l10n.revokeOthers,
                tone: DsActionTone.destructive,
                onPressed: !state.revokeOthersButton.isEnabled
                    ? null
                    : () => unawaited(_confirmOthers(context)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static Future<void> _confirmOther(BuildContext context, String id) =>
      _confirm(
        context,
        title: context.l10n.revokeSessionDialogTitle,
        message: context.l10n.revokeSessionDialogMessage,
        action: context.l10n.revokeSession,
        event: SessionsEvent.sessionRevokeRequested(id),
      );

  static Future<void> _confirmCurrent(BuildContext context, String id) =>
      _confirm(
        context,
        title: context.l10n.revokeCurrentDialogTitle,
        message: context.l10n.revokeCurrentDialogMessage,
        action: context.l10n.accountSignOut,
        event: SessionsEvent.sessionRevokeRequested(id),
      );

  static Future<void> _confirmOthers(BuildContext context) => _confirm(
    context,
    title: context.l10n.revokeOthersDialogTitle,
    message: context.l10n.revokeOthersDialogMessage,
    action: context.l10n.revokeOthers,
    event: const SessionsEvent.revokeOthersRequested(),
  );

  static Future<void> _confirm(
    BuildContext context, {
    required String title,
    required String message,
    required String action,
    required SessionsEvent event,
  }) => SessionConfirmSheet.show(
    context,
    title: title,
    message: message,
    action: action,
    event: event,
  );
}

/// One device in the list; the revoke action is disabled while one runs.
class _SessionRow extends StatelessWidget implements DsGroupedRow {
  const _SessionRow({
    required this.session,
    required this.button,
    required this.onRevoke,
  });

  final DeviceSession session;
  final ButtonStatus button;
  final Future<void> Function(BuildContext context, String id) onRevoke;

  @override
  bool get hasLeading => false;

  @override
  Widget build(BuildContext context) => SessionListItem(
    key: ValueKey(session.id),
    title: session.title(context),
    subtitle: session.subtitle(context),
    onRevoke: !button.isEnabled
        ? null
        : () => unawaited(onRevoke(context, session.id)),
  );
}

extension on DeviceSession {
  String _platformName(BuildContext context) {
    final l10n = context.l10n;
    return switch (platform) {
      DevicePlatform.ios => l10n.sessionsPlatformIos,
      DevicePlatform.android => l10n.sessionsPlatformAndroid,
      DevicePlatform.other => l10n.sessionsPlatformOther,
    };
  }

  /// The device label, else the platform.
  String title(BuildContext context) {
    final platformName = _platformName(context);
    final label = deviceLabel;
    return label == null || label.trim().isEmpty
        ? platformName
        : context.l10n.sessionsDeviceTitle(label, platformName);
  }

  /// "This device", the app version and the last activity.
  String subtitle(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final lastActive = l10n.sessionsSessionLastActive(
      DateFormat.yMMMd(locale).add_jm().format(lastActiveAt.toLocal()),
    );
    return [
      if (isCurrent) l10n.sessionsThisDevice,
      if (appVersion != null) appVersion,
      lastActive,
    ].join(l10n.sessionsDetailsSeparator);
  }
}
