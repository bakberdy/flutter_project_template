import 'package:client_auth/src/common/presentation/extensions/client_auth_context_x.dart';
import 'package:client_auth/src/features/app_update/presentation/blocs/maintenance/maintenance_bloc.dart';
import 'package:client_auth/src/features/app_update/presentation/helpers/maintenance_time_format.dart';
import 'package:client_auth/src/features/app_update/presentation/illustrations/app_update_illustration.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// While the service is down inside a maintenance window it covers
/// everything the navigator shows with "The app is under maintenance until
/// `end`" and "Try again" (BRQ-01 S9 step 5, R19, AC23). [child] stays
/// mounted beneath, so unsaved forms and drafts keep their values (R13);
/// "Try again" removes the state and the user is on the same screen. The
/// content beneath takes no touch, focus or screen-reader input and Back
/// is consumed here.
///
/// Meant for `MaterialApp.builder`, below the mandatory-update overlay.
class MaintenanceOverlay extends StatefulWidget {
  const MaintenanceOverlay({required this.child, super.key});

  final Widget child;

  @override
  State<MaintenanceOverlay> createState() => _MaintenanceOverlayState();
}

class _MaintenanceOverlayState extends State<MaintenanceOverlay>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Future<bool> didPopRoute() async =>
      context.read<MaintenanceBloc>().state.blocking;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<MaintenanceBloc, MaintenanceState>(
        buildWhen: (previous, current) =>
            previous.blocking != current.blocking ||
            previous.window != current.window ||
            previous.retrying != current.retrying,
        builder: (context, state) {
          final blocking = state.blocking;
          final window = state.window;
          final locale = Localizations.localeOf(context).toLanguageTag();
          return Stack(
            fit: StackFit.expand,
            children: [
              ExcludeFocus(
                excluding: blocking,
                child: ExcludeSemantics(
                  excluding: blocking,
                  child: widget.child,
                ),
              ),
              if (blocking && window != null) ...[
                const ModalBarrier(dismissible: false),
                PopScope(
                  canPop: false,
                  child: DsAnswerPage(
                    status: DsAnswerPageStatus.empty,
                    illustration: AppUpdateIllustration.updateRequired,
                    title: context.l10n.maintenanceBlockingTitle(
                      MaintenanceTimeFormat.dateTime(window.endsAt, locale),
                    ),
                    description: context.l10n.maintenanceBlockingDescription,
                    primaryActionLabel: context.l10n.updateAndMaintenanceRetry,
                    primaryActionLoading: state.retrying,
                    onPrimaryAction: () => context.read<MaintenanceBloc>().add(
                      const MaintenanceEvent.retryRequested(),
                    ),
                  ),
                ),
              ],
            ],
          );
        },
      );
}
