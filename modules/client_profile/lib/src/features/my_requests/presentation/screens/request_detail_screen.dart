import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_profile/src/common/presentation/extensions/client_profile_context_x.dart';
import 'package:client_profile/src/features/my_requests/domain/entities/request_action_kind.dart';
import 'package:client_profile/src/features/my_requests/domain/entities/request_action_refs.dart';
import 'package:client_profile/src/features/my_requests/domain/entities/request_detail.dart';
import 'package:client_profile/src/features/my_requests/domain/failures/request_not_found_failure.dart';
import 'package:client_profile/src/features/my_requests/presentation/blocs/request_action/request_action_bloc.dart';
import 'package:client_profile/src/features/my_requests/presentation/blocs/request_detail/request_detail_bloc.dart';
import 'package:client_profile/src/features/my_requests/presentation/helpers/request_labels.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// One request (BRQ-02 S8 step 4, A18, R13): a status timeline with dates,
/// the reply or reason, and the actions its state allows. The actions come
/// from the server and the buttons are the ones this client knows: Cancel
/// request and Download send something ([RequestActionBloc]); Open reply and
/// Appeal open a page. An action kind the client does not know is not shown.
/// A request that no longer exists opens the list.
@RoutePage()
class RequestDetailScreen extends StatelessWidget implements AutoRouteWrapper {
  const RequestDetailScreen({@PathParam() required this.requestId, super.key});

  final String requestId;

  @override
  Widget wrappedRoute(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (context) =>
            context.di<RequestDetailBloc>(param1: requestId)
              ..add(const RequestDetailEvent.started()),
      ),
      BlocProvider(create: (context) => context.di<RequestActionBloc>()),
    ],
    child: this,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocListener<RequestActionBloc, RequestActionState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        final status = state.status;
        if (status is ErrorStateStatus) {
          DsSnackbar.show(
            context,
            message: l10n.requestDetailActionFailed,
            tone: DsSnackbarTone.error,
          );
        } else if (status is SuccessStateStatus && state.requestChanged) {
          context.read<RequestDetailBloc>().add(
            const RequestDetailEvent.started(),
          );
        }
      },
      child: BlocConsumer<RequestDetailBloc, RequestDetailState>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: (context, state) {
          final status = state.status;
          if (status is ErrorStateStatus &&
              status.failure is RequestNotFoundFailure) {
            DsSnackbar.show(
              context,
              message: l10n.requestDetailNotFound,
              tone: DsSnackbarTone.error,
            );
            // The request is gone: the list opens in its place.
            final router = context.router;
            unawaited(router.maybePop());
            unawaited(router.pushPath(ClientProfilePaths.myRequests));
          }
        },
        builder: (context, state) {
          final detail = state.detail;
          return Scaffold(
            appBar: DsAppBar(title: l10n.requestDetailTitle),
            body: SafeArea(
              child: detail == null
                  ? _LoadState(
                      failure: switch (state.status) {
                        ErrorStateStatus(:final failure) => failure,
                        LoadingStateStatus() => state.failure,
                        _ => null,
                      },
                      retrying: state.status.isLoading,
                    )
                  : _Detail(detail: detail),
            ),
          );
        },
      ),
    );
  }
}

class _LoadState extends StatelessWidget {
  const _LoadState({this.failure, this.retrying = false});

  final Failure? failure;

  /// A retry runs: the failure stays on screen and Retry shows its loading
  /// state.
  final bool retrying;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final failure = this.failure;
    if (failure == null || failure is RequestNotFoundFailure) {
      return DsAnswerPage(
        status: DsAnswerPageStatus.loading,
        title: l10n.requestsLoadingTitle,
        description: l10n.ownProfileLoadingDescription,
      );
    }
    final offline = failure is NoConnectionFailure;
    return DsAnswerPage(
      status: offline ? DsAnswerPageStatus.offline : DsAnswerPageStatus.error,
      illustration: offline
          ? StatusIllustration.offline
          : StatusIllustration.error,
      title: offline ? l10n.requestsOfflineTitle : l10n.requestsErrorTitle,
      description: failure.messageTextOrDefault(context),
      primaryActionLabel: l10n.sessionsRetry,
      onPrimaryAction: () => context.read<RequestDetailBloc>().add(
        const RequestDetailEvent.started(),
      ),
      primaryActionLoading: retrying,
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail({required this.detail});

  final RequestDetail detail;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.dsText;
    final scheme = context.dsColors;
    final locale = Localizations.localeOf(context).toLanguageTag();
    String when(DateTime value) =>
        DateFormat.yMMMd(locale).add_jm().format(value.toLocal());
    final reply = switch (detail.replyOutcome) {
      'action_taken' => l10n.requestDetailReplyActionTaken,
      'no_violation_found' => l10n.requestDetailReplyNoViolation,
      _ => null,
    };
    final deadline = detail.deadlineAt;
    return ListView(
      padding: const EdgeInsets.all(DsSpacing.spacing16),
      children: [
        Text(
          l10n.requestTypeLabel(detail.type),
          style: text.headlineSmall?.copyWith(color: scheme.onSurface),
        ),
        const SizedBox(height: DsSpacing.spacing4),
        Text(
          detail.subjectLabel,
          style: text.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: DsSpacing.spacing4),
        if (l10n.requestReportSummary(
              detail.targetType,
              detail.categoryLabel,
            )
            case final about?)
          Text(
            about,
            style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
        const SizedBox(height: DsSpacing.spacing4),
        Text(
          l10n.requestStatusLabel(detail.statusDetail),
          style: text.titleMedium?.copyWith(color: scheme.primary),
        ),
        if (deadline != null && detail.status == 'under_review')
          Padding(
            padding: const EdgeInsets.only(top: DsSpacing.spacing4),
            child: Text(
              l10n.requestDetailDeadline(when(deadline)),
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
        const SizedBox(height: DsSpacing.spacing24),
        Text(
          l10n.requestDetailTimeline,
          style: text.titleMedium?.copyWith(color: scheme.onSurface),
        ),
        const SizedBox(height: DsSpacing.spacing8),
        for (final entry in detail.timeline)
          Padding(
            padding: const EdgeInsets.only(bottom: DsSpacing.spacing12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.requestStatusLabel(entry.statusDetail),
                  style: text.bodyLarge?.copyWith(color: scheme.onSurface),
                ),
                Text(
                  when(entry.occurredAt),
                  style: text.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                if (entry.note case final note?)
                  Text(
                    note,
                    style: text.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
        if (detail.reason case final reason?) ...[
          const SizedBox(height: DsSpacing.spacing12),
          Text(
            l10n.requestDetailReason,
            style: text.titleMedium?.copyWith(color: scheme.onSurface),
          ),
          Text(
            reason,
            style: text.bodyLarge?.copyWith(color: scheme.onSurface),
          ),
        ],
        if (reply != null) ...[
          const SizedBox(height: DsSpacing.spacing12),
          Text(
            reply,
            style: text.bodyLarge?.copyWith(color: scheme.onSurface),
          ),
        ],
        for (final action in detail.actions)
          if (action.known case final kind?)
            _ActionButton(
              kind: kind,
              refs: detail.refs,
              availableUntil: action.availableUntil,
            ),
      ],
    );
  }
}

class _ActionButton extends StatefulWidget {
  const _ActionButton({
    required this.kind,
    required this.refs,
    this.availableUntil,
  });

  final RequestActionKind kind;
  final RequestActionRefs refs;
  final DateTime? availableUntil;

  @override
  State<_ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<_ActionButton> {
  /// The appeal page is open: a second tap on Appeal is ignored.
  bool _appealOpen = false;

  /// Cancel request and Download go to the bloc; Open reply and Appeal open a
  /// page. An action whose id the request does not hold does nothing.
  void _onPressed(BuildContext context) {
    final refs = widget.refs;
    final actions = context.read<RequestActionBloc>();
    switch (widget.kind) {
      case RequestActionKind.cancelJoinRequest:
        if (refs.eventId case final eventId?) {
          actions.add(RequestActionEvent.cancelRequested(eventId));
        }
      case RequestActionKind.downloadExport:
        if (refs.exportId case final exportId?) {
          actions.add(RequestActionEvent.downloadRequested(exportId));
        }
      case RequestActionKind.openReply:
        if (refs.caseId case final caseId?) {
          unawaited(_openReply(context, caseId));
        }
      case RequestActionKind.appeal:
        unawaited(_appeal(context));
    }
  }

  /// Opens the case of the report. The appeal can be filed from there, two
  /// screens above this one, so the request reloads whenever the case closes.
  Future<void> _openReply(BuildContext context, String caseId) async {
    final detail = context.read<RequestDetailBloc>();
    final router = context.router;
    await router.pushPath<Object?>(ClientSafetyPaths.reportCaseOf(caseId));
    if (!detail.isClosed) detail.add(const RequestDetailEvent.started());
  }

  /// A report row appeals the reply of its case, a decision row (no case id)
  /// appeals the decision. The request reloads when the page returns true.
  Future<void> _appeal(BuildContext context) async {
    final refs = widget.refs;
    final caseId = refs.caseId;
    final decisionId = refs.decisionId;
    final path = caseId != null
        ? ClientSafetyPaths.appealOf(
            caseId,
            subject: AppealSubject.caseReply.name,
          )
        : decisionId != null
        ? ClientSafetyPaths.appealOf(decisionId)
        : null;
    if (path == null || _appealOpen) return;
    final detail = context.read<RequestDetailBloc>();
    final router = context.router;
    _appealOpen = true;
    final filed = await router.pushPath<bool>(path);
    _appealOpen = false;
    if ((filed ?? false) && !detail.isClosed) {
      detail.add(const RequestDetailEvent.started());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final until = widget.availableUntil;
    final running = context.select(
      (RequestActionBloc bloc) => bloc.state.running == widget.kind,
    );
    return Padding(
      padding: const EdgeInsets.only(top: DsSpacing.spacing24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: DsSpacing.spacing8,
        children: [
          DsButton(
            label: l10n.requestActionLabel(widget.kind),
            loading: running,
            onPressed: running ? null : () => _onPressed(context),
          ),
          if (until != null)
            Text(
              l10n.requestDetailActionUntil(
                DateFormat.yMMMd(locale).format(until.toLocal()),
              ),
              textAlign: TextAlign.center,
              style: context.dsText.bodySmall?.copyWith(
                color: context.dsColors.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}
