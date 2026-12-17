import 'dart:ui' show SemanticsRole;

import 'package:design_system/design_system.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';
import 'package:shared/ui_desktop.dart';

import '../../../../../../../design_system/test/support/package_assets.dart';
import '../../../../../support/shell_harness.dart';

void main() {
  usePackageAssets();

  final header = find.byType(DesktopHeader);
  final theme = DsTheme.light();

  List<DsNavigationDestination> destinations({
    bool guest = false,
    DsBadge? badge,
    bool disableProfile = false,
  }) => [
    const DsNavigationDestination(
      label: 'Лента',
      icon: DsIcons.feedOutline,
      selectedIcon: DsIcons.feedFilled,
    ),
    const DsNavigationDestination(
      label: 'Мои встречи',
      icon: DsIcons.plansOutline,
      selectedIcon: DsIcons.plansFilled,
    ),
    DsNavigationDestination(
      label: 'Уведомления',
      icon: DsIcons.bell,
      selectedIcon: DsIcons.bell,
      badge: badge,
    ),
    if (!guest)
      DsNavigationDestination(
        label: 'Профиль',
        icon: DsIcons.profileOutline,
        selectedIcon: DsIcons.profileFilled,
        enabled: !disableProfile,
      ),
  ];

  final chosen = <String>[];

  List<DsMenuItem> languages() => [
    for (final language in ['Русский', 'Қазақша', 'English'])
      DsMenuItem(
        label: language,
        selected: language == 'Русский',
        onSelected: () => chosen.add(language),
      ),
  ];

  Future<void> pumpHeader(
    WidgetTester tester,
    DesktopHeader child, {
    Size size = const Size(1280, 900),
    double textScale = 1,
  }) => pumpShell(
    tester,
    size: size,
    textScale: textScale,
    child: Align(alignment: Alignment.topCenter, child: child),
  );

  DesktopHeader signedIn({
    int? selectedIndex = 0,
    ValueChanged<int>? onSelected,
    VoidCallback? onCreate,
    DsBadge? badge,
    bool disableProfile = false,
  }) => DesktopHeader(
    destinations: destinations(badge: badge, disableProfile: disableProfile),
    selectedIndex: selectedIndex,
    onSelected: onSelected ?? (_) {},
    createLabel: 'Создать',
    onCreate: onCreate ?? () {},
    languageLabel: 'RU',
    languages: languages(),
  );

  double left(WidgetTester tester, String text) =>
      tester.getTopLeft(find.text(text)).dx;

  testWidgets('signed in: 1280 × 112, padding 32, Surface, BRQ-12 order', (
    tester,
  ) async {
    await pumpHeader(tester, signedIn());
    expect(tester.getSize(header), const Size(1280, 112));
    expect(tester.getTopLeft(find.text(brandWordmark)).dx, 32);
    final logo = tester.widget<Text>(find.text(brandWordmark));
    expect(logo.style?.fontSize, theme.textTheme.headlineMedium?.fontSize);
    expect(logo.style?.color, theme.colorScheme.onSurface);
    final order = [
      brandWordmark,
      'Лента',
      'Мои встречи',
      'Создать',
      'Уведомления',
    ];
    for (var i = 1; i < order.length; i++) {
      expect(
        left(tester, order[i]),
        greaterThan(left(tester, order[i - 1])),
        reason: order[i],
      );
    }
    expect(left(tester, 'RU'), greaterThan(left(tester, 'Профиль')));
    expect(tester.getTopRight(find.byType(DsButton).last).dx, 1280 - 32);
    final create = tester.widget<DsButton>(
      find.widgetWithText(DsButton, 'Создать'),
    );
    expect(create.type, DsButtonType.primary);
    expect(create.leadingIcon, DsIcons.add);
    final language = tester.widget<DsButton>(
      find.widgetWithText(DsButton, 'RU'),
    );
    expect(language.type, DsButtonType.text);
    expect(language.trailingIcon, DsIcons.expandMore);
    expect(find.byType(DsNavigationTab), findsNWidgets(4));
    expect(
      tester.widget<Text>(find.text('Лента')).style?.color,
      theme.colorScheme.primary,
    );
    expect(
      tester.widget<Text>(find.text('Профиль')).style?.color,
      theme.colorScheme.onSurfaceVariant,
    );
    final fill = tester.widget<ColoredBox>(
      find.descendant(of: header, matching: find.byType(ColoredBox)).first,
    );
    expect(fill.color, theme.colorScheme.surface);
    expect(find.byType(DsIcon), findsNWidgets(2)); // ⊕ and Expand More.
  });

  testWidgets('unbounded width: the Figma 1280', (tester) async {
    await pumpShell(
      tester,
      size: const Size(1440, 900),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: signedIn(),
      ),
    );
    expect(tester.getSize(header).width, 1280);
  });

  testWidgets('guest: no Profile, «Войти» outlined after the language', (
    tester,
  ) async {
    var signIns = 0;
    await pumpHeader(
      tester,
      DesktopHeader(
        destinations: destinations(guest: true),
        selectedIndex: 0,
        onSelected: (_) {},
        createLabel: 'Создать',
        onCreate: () {},
        languageLabel: 'RU',
        languages: languages(),
        signInLabel: 'Войти',
        onSignIn: () => signIns++,
      ),
    );
    expect(find.text('Профиль'), findsNothing);
    final order = ['Лента', 'Мои встречи', 'Создать', 'Уведомления', 'RU'];
    for (var i = 1; i < order.length; i++) {
      expect(left(tester, order[i]), greaterThan(left(tester, order[i - 1])));
    }
    expect(left(tester, 'Войти'), greaterThan(left(tester, 'RU')));
    final signIn = tester.widget<DsButton>(
      find.widgetWithText(DsButton, 'Войти'),
    );
    expect(signIn.type, DsButtonType.outlined);
    await tester.tap(find.text('Войти'));
    expect(signIns, 1);
  });

  testWidgets('without ⊕, language and sign in: only the destinations', (
    tester,
  ) async {
    await pumpHeader(
      tester,
      DesktopHeader(
        destinations: destinations().sublist(0, 1),
        selectedIndex: null,
        onSelected: (_) {},
      ),
    );
    expect(find.byType(DsButton), findsNothing);
    expect(
      tester.widget<Text>(find.text('Лента')).style?.color,
      theme.colorScheme.onSurfaceVariant,
    );
  });

  testWidgets('one destination with ⊕: ⊕ after it', (tester) async {
    await pumpHeader(
      tester,
      DesktopHeader(
        destinations: destinations().sublist(0, 1),
        selectedIndex: 0,
        onSelected: (_) {},
        createLabel: 'Создать',
        onCreate: () {},
      ),
    );
    expect(left(tester, 'Создать'), greaterThan(left(tester, 'Лента')));
  });

  testWidgets('taps: destinations (also the selected one), ⊕', (tester) async {
    final selected = <int>[];
    var creates = 0;
    await pumpHeader(
      tester,
      signedIn(
        onSelected: selected.add,
        onCreate: () => creates++,
        disableProfile: true,
      ),
    );
    await tester.tap(find.text('Уведомления'));
    await tester.tap(find.text('Лента'));
    await tester.tap(find.text('Создать'));
    await tester.tap(find.text('Профиль'), warnIfMissed: false);
    expect(selected, [2, 0]);
    expect(creates, 1);
  });

  testWidgets('unread badge after the label, meaning in the label', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpHeader(
      tester,
      signedIn(badge: const DsBadge.count(3, semanticLabel: '3 новых')),
    );
    final badge = find.byType(DsBadge);
    expect(badge, findsOneWidget);
    expect(
      tester.getTopLeft(badge).dx,
      greaterThan(tester.getTopRight(find.text('Уведомления')).dx),
    );
    expect(
      tester.getSemantics(find.text('Уведомления')).label,
      contains('3 новых'),
    );
    handle.dispose();
  });

  testWidgets('language: Selection menu of the languages', (tester) async {
    chosen.clear();
    await pumpHeader(tester, signedIn());
    await tester.tap(find.text('RU'));
    await tester.pumpAndSettle();
    final menu = tester.widget<DsMenu>(find.byType(DsMenu));
    expect(menu.type, DsMenuType.selection);
    expect(find.text('Language'), findsOneWidget);
    expect(find.text('Русский'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    await tester.tap(find.text('Қазақша'));
    await tester.pumpAndSettle();
    expect(chosen, ['Қазақша']);
    expect(find.byType(DsMenu), findsNothing);
  });

  testWidgets('semantics: navigation of links, header wordmark, hint', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpHeader(tester, signedIn());
    final group = tester.getSemantics(
      find.ancestor(
        of: find.byType(DsNavigationTab).first,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Semantics &&
              widget.properties.role == SemanticsRole.navigation,
        ),
      ),
    );
    expect(group.role, SemanticsRole.navigation);
    expect(group.label, 'Main navigation');
    final feed = tester.getSemantics(find.text('Лента'));
    expect(
      feed,
      isSemantics(
        label: 'Лента',
        isLink: true,
        isSelected: true,
        isFocusable: true,
        hasTapAction: true,
      ),
    );
    expect(feed.role, isNot(SemanticsRole.tab));
    expect(
      tester.getSemantics(find.text('Создать')),
      isSemantics(label: 'Создать', isButton: true, hasTapAction: true),
    );
    expect(
      tester.getSemantics(find.text(brandWordmark)),
      isSemantics(label: brandWordmark, isHeader: true),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Русский')),
      isSemantics(
        label: 'Русский',
        hint: 'Choose language',
        isButton: true,
        hasTapAction: true,
      ),
    );
    expect(find.bySemanticsLabel('RU'), findsNothing);
    handle.dispose();
  });

  testWidgets('→ / ← move focus through the destinations and ⊕', (
    tester,
  ) async {
    await pumpHeader(tester, signedIn());
    FocusNode node(String label) => Focus.of(tester.element(find.text(label)));
    node('Лента').requestFocus();
    await tester.pump();
    await pressKey(tester, LogicalKeyboardKey.arrowRight);
    expect(node('Мои встречи').hasFocus, isTrue);
    await pressKey(tester, LogicalKeyboardKey.arrowRight);
    expect(node('Создать').hasFocus, isTrue);
    await pressKey(tester, LogicalKeyboardKey.arrowRight);
    expect(node('Уведомления').hasFocus, isTrue);
    for (var i = 0; i < 4; i++) {
      await pressKey(tester, LogicalKeyboardKey.arrowLeft);
    }
    expect(node('Лента').hasFocus, isTrue);
  });

  DesktopHeader guest() => DesktopHeader(
    destinations: destinations(guest: true),
    selectedIndex: 0,
    onSelected: (_) {},
    createLabel: 'Создать',
    onCreate: () {},
    languageLabel: 'RU',
    languages: languages(),
    signInLabel: 'Войти',
    onSignIn: () {},
  );

  testWidgets('narrow or large text: the bar scrolls, no overflow', (
    tester,
  ) async {
    for (final (name, child) in [
      ('signed in', signedIn()),
      ('guest', guest()),
    ]) {
      for (final (width, scale) in [
        (1024.0, 2.0),
        (720.0, 1.0),
        (720.0, 2.0),
      ]) {
        await pumpHeader(
          tester,
          child,
          size: Size(width, 900),
          textScale: scale,
        );
        final reason = '$name $width × $scale';
        expect(tester.takeException(), isNull, reason: reason);
        expect(tester.getSize(header).width, width, reason: reason);
        expect(
          tester.getTopRight(find.text(brandWordmark)).dx,
          lessThanOrEqualTo(width / 2),
          reason: reason,
        );
        expect(find.byType(Scrollbar), findsOneWidget, reason: reason);
      }
    }
  });

  testWidgets('wide window: Surface full width, content in the 1280', (
    tester,
  ) async {
    await pumpHeader(tester, signedIn(), size: const Size(1600, 900));
    expect(tester.getSize(header).width, 1600);
    expect(
      tester.getTopLeft(find.text(brandWordmark)).dx,
      (1600 - 1280) / 2 + 32,
    );
    expect(
      tester.getTopRight(find.widgetWithText(DsButton, 'RU')).dx,
      1600 - (1600 - 1280) / 2 - 32,
    );
  });

  ScrollPosition barPosition(WidgetTester tester) => tester
      .state<ScrollableState>(
        find.descendant(of: header, matching: find.byType(Scrollable)),
      )
      .position;

  testWidgets('vertical mouse wheel scrolls the bar sideways', (tester) async {
    await pumpHeader(tester, guest(), size: const Size(720, 900));
    final position = barPosition(tester);
    expect(position.maxScrollExtent, greaterThan(0));
    final pointer = TestPointer(1, PointerDeviceKind.mouse);
    await tester.sendEventToBinding(
      pointer.hover(tester.getCenter(find.text('Лента'))),
    );
    await tester.sendEventToBinding(pointer.scroll(const Offset(0, 60)));
    await tester.pump();
    expect(position.pixels, 60);
  });

  testWidgets('focus moving to an off-screen item scrolls it into view', (
    tester,
  ) async {
    await pumpHeader(tester, guest(), size: const Size(720, 900));
    FocusNode node(String label) => Focus.of(tester.element(find.text(label)));
    node('Лента').requestFocus();
    await tester.pump();
    for (var i = 0; i < 3; i++) {
      await pressKey(tester, LogicalKeyboardKey.arrowRight);
    }
    await tester.pumpAndSettle();
    expect(node('Уведомления').hasFocus, isTrue);
    expect(barPosition(tester).pixels, greaterThan(0));
    expect(
      tester.getTopRight(find.text('Уведомления')).dx,
      lessThanOrEqualTo(720),
    );
    // Tab (language, then sign in) reaches the end and scrolls it in.
    for (var i = 0; i < 2; i++) {
      await pressKey(tester, LogicalKeyboardKey.tab);
    }
    await tester.pumpAndSettle();
    expect(Focus.of(tester.element(find.text('Войти'))).hasFocus, isTrue);
    expect(tester.getTopRight(find.text('Войти')).dx, lessThanOrEqualTo(720));
  });

  testWidgets('exactly one selected language is asserted', (tester) async {
    await pumpHeader(
      tester,
      DesktopHeader(
        destinations: destinations(),
        selectedIndex: 0,
        onSelected: (_) {},
        languageLabel: 'RU',
        languages: [
          DsMenuItem(label: 'Русский', onSelected: () {}),
          DsMenuItem(label: 'English', onSelected: () {}),
        ],
      ),
    );
    expect(tester.takeException(), isAssertionError);
  });

  test('paired parameters are asserted', () {
    expect(
      () => DesktopHeader(
        destinations: destinations(),
        selectedIndex: 0,
        onSelected: (_) {},
        signInLabel: 'Войти',
      ),
      throwsAssertionError,
    );
    expect(
      () => DesktopHeader(
        destinations: destinations(),
        selectedIndex: 0,
        onSelected: (_) {},
        languageLabel: 'RU',
      ),
      throwsAssertionError,
    );
    expect(
      () => DesktopHeader(
        destinations: destinations(),
        selectedIndex: 0,
        onSelected: (_) {},
        createLabel: 'Создать',
      ),
      throwsAssertionError,
    );
  });
}
