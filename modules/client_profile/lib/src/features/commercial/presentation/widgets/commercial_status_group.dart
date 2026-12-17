import 'package:client_profile/src/common/presentation/extensions/client_profile_context_x.dart';
import 'package:client_profile/src/features/commercial/domain/failures/commercial_set_by_moderator_failure.dart';
import 'package:client_profile/src/features/commercial/presentation/blocs/commercial/commercial_bloc.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// "I organize commercially" on the own profile (BRQ-02 S7, R9, R10, AC11):
/// a switch with the explanation of when the label is mandatory. The label
/// is the user's own declaration and never says anything was verified. A
/// label a moderator set cannot be turned off here. Needs a
/// [CommercialBloc] above it.
class CommercialStatusGroup extends StatelessWidget {
  const CommercialStatusGroup({
    required this.isCommercial,
    required this.setByModerator,
    super.key,
  });

  /// The label as the profile shows it.
  final bool isCommercial;

  /// A moderator set the label: the switch is off limits.
  final bool setByModerator;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<CommercialBloc, CommercialState>(
      listenWhen: (previous, current) =>
          previous.failureSerial != current.failureSerial,
      listener: (context, state) {
        final failure = state.failure;
        if (failure == null) return;
        DsSnackbar.show(
          context,
          message: failure is CommercialSetByModeratorFailure
              ? l10n.commercialSetByModerator
              : failure.messageTextOrDefault(context),
          tone: DsSnackbarTone.error,
        );
      },
      builder: (context, state) {
        final saving = state.saving;
        return DsListGroup(
          rounded: true,
          children: [
            DsSettingsRow(
              title: l10n.commercialTitle,
              description: setByModerator
                  ? l10n.commercialSetByModerator
                  : l10n.commercialDescription,
              accessory: DsSettingsAccessory.toggle,
              selected: saving ?? isCommercial,
              loading: saving != null,
              enabled: !setByModerator,
              onSwitchChanged: (value) => context.read<CommercialBloc>().add(
                CommercialEvent.changed(isCommercial: value),
              ),
            ),
          ],
        );
      },
    );
  }
}
