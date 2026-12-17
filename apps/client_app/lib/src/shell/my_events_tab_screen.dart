import 'package:auto_route/auto_route.dart';
import 'package:client_plans/client_plans.dart';
import 'package:client_profile/client_profile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The My events tab (BRQ-01 R18): a registration wall for a guest (R17,
/// S11, AC21; Figma context `MyEvents`), otherwise the lists of the plans
/// module (Epic 107).
@RoutePage()
class MyEventsTabScreen extends StatelessWidget {
  const MyEventsTabScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = context.select<UserBloc, String?>(
      (bloc) => bloc.state.user?.id,
    );
    final guest = userId == null;
    return MainTabTickerMode(
      child: guest
          ? const MyEventsGuestWall()
          : MyEventsView(
              ownerId: userId,
              onFindEvent: () =>
                  context.tabsRouter.setActiveIndex(ClientMainTab.feed.index),
            ),
    );
  }
}
