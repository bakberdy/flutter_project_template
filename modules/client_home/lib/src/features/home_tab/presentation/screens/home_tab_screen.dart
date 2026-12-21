import 'package:auto_route/auto_route.dart';
import 'package:client_home/src/common/presentation/extensions/client_home_context_x.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:shared/shared.dart';

/// The Home tab: the empty starting screen of the app, the place the first
/// feature is shown from.
@RoutePage()
class HomeTabScreen extends StatelessWidget {
  const HomeTabScreen({super.key});

  @override
  Widget build(BuildContext context) => MainTabTickerMode(
    child: SafeArea(
      // Scrolls when large text makes the view taller than the tab.
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: DsStateView(
                title: context.l10n.homeTitle,
                description: context.l10n.homeDescription,
                illustration: StatusIllustration.empty,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
