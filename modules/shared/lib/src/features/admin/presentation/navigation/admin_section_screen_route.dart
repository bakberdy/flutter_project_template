import 'package:auto_route/auto_route.dart';

/// The route of a screen listed in the `SectionNavigation` of its
/// section (Users / Deletions / Staff).
///
/// Every such screen draws the page header with the same navigation, so it
/// replaces its sibling at once, without a page transition: the navigation
/// stays in place and only the rest of the page changes. Screens opened from
/// them (a profile, a case) are ordinary [AutoRoute]s.
class AdminSectionScreenRoute extends CustomRoute<dynamic> {
  AdminSectionScreenRoute({
    required super.page,
    required super.path,
    super.initial,
  }) : super(
         transitionsBuilder: TransitionsBuilders.noTransition,
         duration: Duration.zero,
         reverseDuration: Duration.zero,
       );
}
