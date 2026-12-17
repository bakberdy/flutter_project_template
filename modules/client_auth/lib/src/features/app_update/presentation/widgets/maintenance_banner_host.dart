import 'package:client_auth/src/common/presentation/extensions/client_auth_context_x.dart';
import 'package:client_auth/src/features/app_update/domain/entities/maintenance_notice.dart';
import 'package:client_auth/src/features/app_update/domain/entities/maintenance_window.dart';
import 'package:client_auth/src/features/app_update/presentation/blocs/maintenance/maintenance_bloc.dart';
import 'package:client_auth/src/features/app_update/presentation/helpers/maintenance_time_format.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Shows the dismissible "Planned maintenance `date` `start`–`end`" banner
/// above [child] from 24 h before the window and during it (BRQ-01 S9
/// step 5, R19, AC23); times are Asia/Almaty. The app stays usable. The
/// banner takes the top inset; [child] loses it.
class MaintenanceBannerHost extends StatelessWidget {
  const MaintenanceBannerHost({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<MaintenanceBloc, MaintenanceState>(
        buildWhen: (previous, current) => previous.notice != current.notice,
        builder: (context, state) {
          final notice = state.notice;
          final window = notice is MaintenanceNoticeBanner
              ? notice.window
              : null;
          // The same tree whether the banner shows or not, so the child
          // keeps its state when the banner comes and goes.
          return Column(
            children: [
              if (window != null)
                SafeArea(
                  bottom: false,
                  child: DsBanner(
                    title: _title(context, window),
                    layout: DsBannerLayout.fullWidth,
                    onClose: () => context.read<MaintenanceBloc>().add(
                      const MaintenanceEvent.dismissed(),
                    ),
                  ),
                )
              else
                const SizedBox.shrink(),
              Expanded(
                child: MediaQuery.removePadding(
                  context: context,
                  removeTop: window != null,
                  child: child,
                ),
              ),
            ],
          );
        },
      );

  static String _title(BuildContext context, MaintenanceWindow window) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final l10n = context.l10n;
    if (MaintenanceTimeFormat.sameDay(window.startsAt, window.endsAt)) {
      return l10n.maintenanceBannerTitle(
        MaintenanceTimeFormat.date(window.startsAt, locale),
        MaintenanceTimeFormat.time(window.startsAt, locale),
        MaintenanceTimeFormat.time(window.endsAt, locale),
      );
    }
    return l10n.maintenanceBannerTitleMultiDay(
      MaintenanceTimeFormat.dateTime(window.startsAt, locale),
      MaintenanceTimeFormat.dateTime(window.endsAt, locale),
    );
  }
}
