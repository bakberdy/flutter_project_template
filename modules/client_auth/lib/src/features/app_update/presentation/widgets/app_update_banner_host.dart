import 'package:client_auth/src/common/presentation/extensions/client_auth_context_x.dart';
import 'package:client_auth/src/features/app_update/domain/entities/app_update.dart';
import 'package:client_auth/src/features/app_update/presentation/blocs/app_update/app_update_bloc.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Shows the dismissible "A new version is available" banner above [child]
/// while an optional update exists. The banner takes
/// the top inset of the screen; [child] then loses it, so nothing is
/// padded twice. Without an optional update it is just [child].
class AppUpdateBannerHost extends StatelessWidget {
  const AppUpdateBannerHost({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<AppUpdateBloc, AppUpdateState>(
        buildWhen: (previous, current) =>
            (previous.update is AppUpdateOptional) !=
                (current.update is AppUpdateOptional) ||
            previous.storeFailed != current.storeFailed ||
            previous.updateButton != current.updateButton,
        builder: (context, state) {
          final showBanner = state.update is AppUpdateOptional;
          // The same tree whether the banner shows or not, so the child
          // (the tabs) keeps its state when the banner comes and goes.
          return Column(
            children: [
              if (showBanner)
                SafeArea(
                  bottom: false,
                  child: DsBanner(
                    title: context.l10n.appUpdateBannerTitle,
                    message: state.storeFailed
                        ? context.l10n.appUpdateStoreFailedDescription
                        : null,
                    layout: DsBannerLayout.fullWidth,
                    primaryActionLabel: state.storeFailed
                        ? context.l10n.updateAndMaintenanceRetry
                        : context.l10n.appUpdateAction,
                    primaryActionLoading: state.updateButton.isLoading,
                    onPrimaryAction: () => context.read<AppUpdateBloc>().add(
                      const AppUpdateEvent.openStoreRequested(),
                    ),
                    onClose: () => context.read<AppUpdateBloc>().add(
                      const AppUpdateEvent.dismissed(),
                    ),
                  ),
                )
              else
                const SizedBox.shrink(),
              Expanded(
                child: MediaQuery.removePadding(
                  context: context,
                  removeTop: showBanner,
                  child: child,
                ),
              ),
            ],
          );
        },
      );
}
