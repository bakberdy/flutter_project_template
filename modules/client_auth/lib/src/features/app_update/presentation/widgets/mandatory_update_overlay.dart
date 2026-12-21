import 'package:client_auth/src/common/presentation/extensions/client_auth_context_x.dart';
import 'package:client_auth/src/common/presentation/illustrations/app_update_illustration.dart';
import 'package:client_auth/src/features/app_update/domain/entities/app_update.dart';
import 'package:client_auth/src/features/app_update/presentation/blocs/app_update/app_update_bloc.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Wraps the navigator of the app. Below the minimum supported version
/// it covers everything the navigator shows (routes, dialogs and sheets) with
/// the blocking full-screen state: only "Update", no Back. The content
/// beneath takes no touch, focus or screen-reader input, and Back is
/// consumed here (a binding observer registered before the router's own, so
/// it also beats nested routers).
/// When the store cannot be opened the action reads "Try again".
///
/// Meant for `MaterialApp.builder`, above the navigator; [child] stays
/// mounted whether the state shows or not.
class MandatoryUpdateOverlay extends StatefulWidget {
  const MandatoryUpdateOverlay({required this.child, super.key});

  final Widget child;

  @override
  State<MandatoryUpdateOverlay> createState() => _MandatoryUpdateOverlayState();
}

class _MandatoryUpdateOverlayState extends State<MandatoryUpdateOverlay>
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

  /// Back does nothing while blocking: it must not pop what is beneath.
  @override
  Future<bool> didPopRoute() async =>
      context.read<AppUpdateBloc>().state.update is AppUpdateMandatory;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<AppUpdateBloc, AppUpdateState>(
        buildWhen: (previous, current) =>
            (previous.update is AppUpdateMandatory) !=
                (current.update is AppUpdateMandatory) ||
            previous.storeFailed != current.storeFailed ||
            previous.updateButton != current.updateButton,
        builder: (context, state) {
          final blocking = state.update is AppUpdateMandatory;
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
              if (blocking) ...[
                const ModalBarrier(dismissible: false),
                PopScope(
                  canPop: false,
                  child: DsAnswerPage(
                    status: DsAnswerPageStatus.empty,
                    illustration: AppUpdateIllustration.updateRequired,
                    title: context.l10n.appUpdateRequiredTitle,
                    description: state.storeFailed
                        ? context.l10n.appUpdateStoreFailedDescription
                        : context.l10n.appUpdateRequiredDescription,
                    primaryActionLabel: state.storeFailed
                        ? context.l10n.updateAndMaintenanceRetry
                        : context.l10n.appUpdateAction,
                    primaryActionLoading: state.updateButton.isLoading,
                    onPrimaryAction: () => context.read<AppUpdateBloc>().add(
                      const AppUpdateEvent.openStoreRequested(),
                    ),
                  ),
                ),
              ],
            ],
          );
        },
      );
}
