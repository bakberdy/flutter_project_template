import 'package:auto_route/auto_route.dart';
import 'package:client_home/src/common/config/constants/client_home_navigation_paths.dart';
import 'package:client_home/src/features/home_tab/presentation/screens/home_tab_screen.dart';

part 'client_home_router.gr.dart';

/// Holds the generated route of the Home tab, which the app router places
/// in its tab shell.
@AutoRouterConfig(replaceInRouteName: 'Screen,Route')
class ClientHomeRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => [
    AutoRoute(
      page: HomeTabRoute.page,
      path: ClientHomeNavigationPaths.homeTab,
    ),
  ];
}
