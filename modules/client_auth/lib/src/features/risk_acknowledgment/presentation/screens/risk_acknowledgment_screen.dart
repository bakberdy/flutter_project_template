import 'package:auto_route/auto_route.dart';
import 'package:client_auth/src/common/presentation/extensions/client_auth_context_x.dart';
import 'package:client_auth/src/features/risk_acknowledgment/presentation/blocs/risk_acknowledgment/risk_acknowledgment_bloc.dart';
import 'package:client_auth/src/features/risk_acknowledgment/presentation/widgets/risk_acknowledgment_content.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The risk acknowledgment before the first join or publication (BRQ-01 S6,
/// A21, A22, AC15). Pops with true once accepted and with false when the
/// person declines or closes it. Both pop by force: the `PopScope` only
/// turns the system back gesture into a decline.
@RoutePage()
class RiskAcknowledgmentScreen extends StatelessWidget
    implements AutoRouteWrapper {
  const RiskAcknowledgmentScreen({@PathParam() required this.kind, super.key});

  /// The `name` of an [AcknowledgmentKind]; an unknown value falls back to the
  /// participant acknowledgment.
  final String kind;

  AcknowledgmentKind get _kind => AcknowledgmentKind.values.firstWhere(
    (value) => value.name == kind,
    orElse: () => AcknowledgmentKind.participant,
  );

  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider(
    create: (context) =>
        context.di<RiskAcknowledgmentBloc>(param1: _kind)
          ..add(const RiskAcknowledgmentEvent.started()),
    child: this,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // A forced pop: `maybePop` on a route guarded by `PopScope(canPop: false)`
    // only calls `onPopInvokedWithResult` again, which looped forever.
    void decline() => context.router.pop(false);
    return PopScope<bool>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) decline();
      },
      child: BlocConsumer<RiskAcknowledgmentBloc, RiskAcknowledgmentState>(
        listenWhen: (previous, current) =>
            (!previous.accepted && current.accepted) ||
            (previous.submitStatus != current.submitStatus &&
                current.submitStatus is ErrorStateStatus),
        listener: (context, state) {
          if (state.accepted) {
            context.router.pop(true);
          } else {
            DsSnackbar.show(context, message: l10n.riskAckSaveFailed);
          }
        },
        builder: (context, state) => Scaffold(
          appBar: DsAppBar(
            title: switch (_kind) {
              AcknowledgmentKind.participant => l10n.riskAckTitle,
              AcknowledgmentKind.organizer => l10n.riskAckOrganizerTitle,
            },
            onBack: decline,
          ),
          // The actions sit in the bottom bar, so a Snackbar about them
          // floats above them instead of hiding the buttons.
          bottomNavigationBar: state.loadStatus is SuccessStateStatus
              ? SafeArea(
                  child: RiskAcknowledgmentActions(
                    checked: state.checked,
                    submitting: state.submitStatus is LoadingStateStatus,
                    onContinue: () =>
                        context.read<RiskAcknowledgmentBloc>().add(
                          const RiskAcknowledgmentEvent.submitted(),
                        ),
                    onDecline: decline,
                  ),
                )
              : null,
          body: SafeArea(
            bottom: false,
            child: switch (state.loadStatus) {
              SuccessStateStatus() => RiskAcknowledgmentContent(
                kind: _kind,
                documents: state.documents,
                checked: state.checked,
                submitting: state.submitStatus is LoadingStateStatus,
                onCheckChanged: (checked) =>
                    context.read<RiskAcknowledgmentBloc>().add(
                      RiskAcknowledgmentEvent.checkChanged(checked: checked),
                    ),
              ),
              ErrorStateStatus(:final failure) => DsAnswerPage(
                status: failure is NoConnectionFailure
                    ? DsAnswerPageStatus.offline
                    : DsAnswerPageStatus.error,
                illustration: failure is NoConnectionFailure
                    ? StatusIllustration.offline
                    : StatusIllustration.error,
                title: l10n.riskAckLoadErrorTitle,
                description: failure.messageTextOrDefault(context),
                primaryActionLabel: l10n.registrationRetry,
                primaryActionLoading: state.retrying,
                onPrimaryAction: () => context
                    .read<RiskAcknowledgmentBloc>()
                    .add(const RiskAcknowledgmentEvent.retried()),
              ),
              _ => DsAnswerPage(
                status: DsAnswerPageStatus.loading,
                title: l10n.riskAckLoadingTitle,
                description: '',
              ),
            },
          ),
        ),
      ),
    );
  }
}
