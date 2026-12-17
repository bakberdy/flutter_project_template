import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_profile/src/common/presentation/extensions/client_profile_context_x.dart';
import 'package:client_profile/src/common/presentation/helpers/profile_presentation.dart';
import 'package:client_profile/src/features/own_profile/domain/entities/own_appeal_status.dart';
import 'package:client_profile/src/features/own_profile/domain/entities/own_reliability.dart';
import 'package:client_profile/src/features/own_profile/domain/entities/own_reliability_restriction.dart';
import 'package:client_profile/src/features/own_profile/presentation/helpers/own_profile_presentation_x.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The user's own reliability (BRQ-02 S3, R1, R4, AC1): a dash and a note until
/// there is a value, the restriction with its reason, date and the Appeal
/// action, or the status of an appeal already made. It lives in this
/// feature on purpose: reliability is shown only on the own profile, so no
/// other screen can reuse it by accident.
class OwnReliabilitySection extends StatelessWidget {
  const OwnReliabilitySection({required this.reliability, super.key});

  final OwnReliability reliability;

  void _appeal(BuildContext context, String decisionId) {
    unawaited(
      context.router.pushPath(
        ClientSafetyPaths.appealOf(
          decisionId,
          subject: AppealSubject.automatedDecision.name,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final percent = reliability.percent;
    final restriction = reliability.restriction;
    final appealStatus = restriction?.appealStatus;
    return ReliabilityCard(
      state: restriction == null
          ? ReliabilityState.normal
          : ReliabilityState.restricted,
      title: l10n.ownReliabilityTitle,
      value: percent == null
          ? l10n.ownProfileValueUnavailable
          : l10n.ownProfilePercent(displayPercent(percent)),
      meterValue: percent == null ? null : ownReliabilityMeterValue(percent),
      description: restriction == null
          ? (percent == null
                ? l10n.ownReliabilityPending
                : l10n.ownReliabilityBasedOn(reliability.confirmationsCounted))
          : _restrictedDescription(context, restriction),
      actionLabel: restriction != null && appealStatus == null
          ? l10n.ownReliabilityAppeal
          : null,
      onAction: restriction == null
          ? null
          : () => _appeal(context, restriction.decisionId),
    );
  }

  static String _restrictedDescription(
    BuildContext context,
    OwnReliabilityRestriction restriction,
  ) {
    final l10n = context.l10n;
    return <String?>[
      if (restriction.reason.trim().isNotEmpty) restriction.reason.trim(),
      l10n.ownReliabilityRestrictedSince(restriction.since.toLocal()),
      switch (restriction.appealStatus) {
        null => null,
        OwnAppealStatus.underReview => l10n.ownReliabilityAppealUnderReview,
        OwnAppealStatus.upheld => l10n.ownReliabilityAppealUpheld,
        OwnAppealStatus.rejected => l10n.ownReliabilityAppealRejected,
      },
    ].nonNulls.join('\n');
  }
}
