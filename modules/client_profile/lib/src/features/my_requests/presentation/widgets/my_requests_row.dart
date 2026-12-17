import 'package:client_profile/src/common/presentation/extensions/client_profile_context_x.dart';
import 'package:client_profile/src/features/my_requests/presentation/blocs/requests_summary/requests_summary_bloc.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The "My requests" row of the own profile with the counter of active
/// requests (BRQ-02 S8 step 1, AC14). Needs a [RequestsSummaryBloc] above it;
/// without a number (not loaded, or none active) the row shows no counter.
class MyRequestsRow extends StatelessWidget {
  const MyRequestsRow({required this.onTap, super.key});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<RequestsSummaryBloc, RequestsSummaryState>(
        builder: (context, state) {
          final count = state.activeCount;
          return DsListGroup(
            fill: context.dsColors.surfaceContainer,
            rounded: true,
            children: [
              DsSettingsRow(
                title: context.l10n.myRequestsTitle,
                value: count == null || count == 0 ? null : '$count',
                onTap: onTap,
              ),
            ],
          );
        },
      );
}
