import 'package:design_system/design_system.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// Pumps [child] as the body (or with [bottom], as the bottom navigation
/// bar of an `extendBody` scaffold) of a light themed app of [size] with
/// English strings, the given [padding] and [viewInsets], [direction] and
/// [textScale].
Future<void> pumpShell(
  WidgetTester tester, {
  Widget? child,
  Widget? bottom,
  Size size = const Size(440, 900),
  EdgeInsets padding = EdgeInsets.zero,
  EdgeInsets viewInsets = EdgeInsets.zero,
  TextDirection direction = TextDirection.ltr,
  double textScale = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: DsTheme.light(),
      locale: const Locale('en'),
      localizationsDelegates: const [
        ...GlobalMaterialLocalizations.delegates,
        DesignSystemLocalizations.delegate,
        SharedLocalizations.delegate,
      ],
      supportedLocales: SharedLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            padding: padding,
            viewPadding: padding,
            viewInsets: viewInsets,
            textScaler: TextScaler.linear(textScale),
          ),
          child: Directionality(
            textDirection: direction,
            child: Scaffold(
              extendBody: true,
              body: child ?? const SizedBox.expand(),
              bottomNavigationBar: bottom,
            ),
          ),
        ),
      ),
    ),
  );
}

/// Presses [key] and pumps.
Future<void> pressKey(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pump();
}

/// Feed · My events · Notifications · Profile (BRQ-01 R18).
List<DsNavigationDestination> mainDestinations({
  DsBadge? eventsBadge,
  DsBadge? notificationsBadge,
}) => [
  const DsNavigationDestination(
    label: 'Лента',
    icon: DsIcons.feedOutline,
    selectedIcon: DsIcons.feedFilled,
  ),
  DsNavigationDestination(
    label: 'Мои встречи',
    icon: DsIcons.plansOutline,
    selectedIcon: DsIcons.plansFilled,
    badge: eventsBadge,
  ),
  DsNavigationDestination(
    label: 'Уведомления',
    icon: DsIcons.bell,
    selectedIcon: DsIcons.bell,
    badge: notificationsBadge,
  ),
  const DsNavigationDestination(
    label: 'Профиль',
    icon: DsIcons.profileOutline,
    selectedIcon: DsIcons.profileFilled,
  ),
];
