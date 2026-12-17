import 'package:design_system/design_system.dart';
import 'package:design_system/src/mobile/scaffolds/internal/ds_app_bar_back_button.dart';
import 'package:design_system/src/mobile/scaffolds/internal/ds_large_app_bar_layout.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/package_assets.dart';

const _title = 'Активности';
const _longTitle =
    'Очень длинный заголовок страницы, который не помещается в одну строку';

/// Pumps [home] in a themed app of [width] × 800 with the given media.
Future<void> _pump(
  WidgetTester tester,
  Widget home, {
  double width = 440,
  double textScale = 1,
  double top = 0,
  double bottom = 0,
  double keyboard = 0,
  bool reduceMotion = false,
  TextDirection direction = TextDirection.ltr,
  ThemeData? theme,
}) async {
  tester.view.physicalSize = Size(width, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: theme ?? DsTheme.light(),
      locale: const Locale('en'),
      localizationsDelegates: const [
        ...GlobalMaterialLocalizations.delegates,
        DesignSystemLocalizations.delegate,
      ],
      supportedLocales: DesignSystemLocalizations.supportedLocales,
      builder: (context, app) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
          padding: EdgeInsets.only(
            top: top,
            bottom: keyboard > 0 ? 0 : bottom,
          ),
          viewPadding: EdgeInsets.only(top: top, bottom: bottom),
          viewInsets: EdgeInsets.only(bottom: keyboard),
          disableAnimations: reduceMotion,
        ),
        child: Directionality(
          textDirection: direction,
          child: app ?? const SizedBox.shrink(),
        ),
      ),
      home: home,
    ),
  );
}

ColorScheme _colors(WidgetTester tester) =>
    tester.element(find.byType(Scaffold).first).dsColors;

Widget _action(String label) => DsIconButton(
  icon: DsIcons.moreVert,
  semanticLabel: label,
  type: DsButtonType.text,
  onPressed: () {},
);

Widget _list() => ListView(
  children: [
    for (var i = 0; i < 60; i++) SizedBox(height: 48, child: Text('Row $i')),
  ],
);

Widget _sliverList() => SliverList.list(
  children: [
    for (var i = 0; i < 60; i++) SizedBox(height: 48, child: Text('Row $i')),
  ],
);

Color _barColor(WidgetTester tester, Finder bar) =>
    tester
        .widget<Material>(
          find.descendant(of: bar, matching: find.byType(Material)).first,
        )
        .color ??
    (throw StateError('bar without colour'));

double _opacityOf(WidgetTester tester, Finder text) => tester
    .widget<Opacity>(
      find.ancestor(of: text, matching: find.byType(Opacity)).first,
    )
    .opacity;

bool _excluded(WidgetTester tester, Finder text) => tester
    .widget<ExcludeSemantics>(
      find.ancestor(of: text, matching: find.byType(ExcludeSemantics)).first,
    )
    .excluding;

void main() {
  usePackageAssets();

  group('DsAppBar', () {
    testWidgets('52 high under the safe area, title centred', (tester) async {
      await _pump(
        tester,
        Scaffold(
          appBar: DsAppBar(
            title: _title,
            showBack: true,
            actions: [_action('Добавить'), _action('Ещё')],
          ),
        ),
        top: 34,
      );
      final bar = tester.getRect(find.byType(DsAppBar));
      expect(bar.height, 34 + DsSize.appBarCompact);
      expect(tester.getCenter(find.text(_title)).dx, closeTo(220, 0.5));
      expect(tester.getTopLeft(find.bySemanticsLabel('Back')).dx, 4);
      expect(tester.getTopRight(find.bySemanticsLabel('Ещё')).dx, 436);
      expect(
        _barColor(tester, find.byType(DsAppBar)),
        _colors(tester).surface,
      );
    });

    testWidgets('long title ellipsized at 320, text scale 2', (tester) async {
      await _pump(
        tester,
        Scaffold(
          appBar: DsAppBar(
            title: _longTitle,
            showBack: true,
            actions: [_action('Добавить'), _action('Ещё')],
          ),
        ),
        width: 320,
        textScale: 2,
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.widget<Text>(find.text(_longTitle)).overflow,
        TextOverflow.ellipsis,
      );
    });

    testWidgets('at most two actions', (tester) async {
      await _pump(
        tester,
        Scaffold(
          appBar: DsAppBar(
            title: _title,
            actions: [_action('a'), _action('b'), _action('c')],
          ),
        ),
      );
      expect(tester.takeException(), isAssertionError);
    });

    testWidgets('back shows on a pushed route and pops', (tester) async {
      await _pump(
        tester,
        Builder(
          builder: (context) => Scaffold(
            appBar: const DsAppBar(title: 'Root'),
            body: GestureDetector(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      const Scaffold(appBar: DsAppBar(title: _title)),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      );
      expect(find.byType(DsAppBarBackButton), findsNothing);
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.byType(DsAppBarBackButton), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Back'));
      await tester.pumpAndSettle();
      expect(find.text(_title), findsNothing);
      expect(find.text('Root'), findsOneWidget);
    });

    testWidgets('onBack overrides the pop; showBack false hides', (
      tester,
    ) async {
      var calls = 0;
      await _pump(
        tester,
        Scaffold(
          appBar: DsAppBar(
            title: _title,
            showBack: true,
            onBack: () => calls++,
          ),
        ),
      );
      await tester.tap(find.bySemanticsLabel('Back'));
      expect(calls, 1);

      await _pump(
        tester,
        const Scaffold(appBar: DsAppBar(title: _title, showBack: false)),
      );
      expect(find.byType(DsAppBarBackButton), findsNothing);
    });

    testWidgets('RTL mirrors the arrow and moves actions left', (
      tester,
    ) async {
      await _pump(
        tester,
        Scaffold(
          appBar: DsAppBar(
            title: _title,
            showBack: true,
            actions: [_action('Ещё')],
          ),
        ),
        direction: TextDirection.rtl,
      );
      final flip = tester.widget<Transform>(
        find
            .descendant(
              of: find.byType(DsAppBarBackButton),
              matching: find.byType(Transform),
            )
            .first,
      );
      expect(flip.transform.storage.first, -1);
      // The flip swaps the corners; the centre stays.
      expect(tester.getCenter(find.byType(DsIconButton).first).dx, 412);
      expect(tester.getTopLeft(find.bySemanticsLabel('Ещё')).dx, 4);
    });

    testWidgets('turns Surface Container without shadow when scrolled', (
      tester,
    ) async {
      await _pump(
        tester,
        Scaffold(
          appBar: const DsAppBar(title: _title),
          body: _list(),
        ),
      );
      await tester.drag(find.byType(ListView), const Offset(0, -200));
      await tester.pumpAndSettle();
      final material = tester.widget<Material>(
        find
            .descendant(
              of: find.byType(DsAppBar),
              matching: find.byType(Material),
            )
            .first,
      );
      expect(material.color, _colors(tester).surfaceContainer);
      expect(material.elevation, 0);
    });

    testWidgets('sliver: pinned, 52 + safe area', (tester) async {
      await _pump(
        tester,
        Scaffold(
          body: CustomScrollView(
            slivers: [
              const DsSliverAppBar(title: _title, showBack: true),
              _sliverList(),
            ],
          ),
        ),
        top: 20,
      );
      expect(
        tester.getSize(find.byType(AppBar)).height,
        20 + DsSize.appBarCompact,
      );
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -400));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text(_title)).dy, greaterThan(20));
      expect(find.text(_title).hitTestable(), findsOneWidget);
      expect(
        _barColor(tester, find.byType(DsSliverAppBar)),
        _colors(tester).surfaceContainer,
      );
    });
  });

  group('DsLargeAppBar', () {
    testWidgets('72 high, headline title, action 16 from the end', (
      tester,
    ) async {
      await _pump(
        tester,
        Scaffold(
          appBar: DsLargeAppBar(title: 'Главная', actions: [_action('Ещё')]),
        ),
        top: 34,
      );
      expect(
        tester.getSize(find.byType(DsLargeAppBar)).height,
        34 + DsSize.appBarLarge,
      );
      final title = tester.widget<Text>(find.text('Главная').first);
      expect(title.style?.fontSize, DsTypeScale.headlineLarge.fontSize);
      expect(tester.getTopLeft(find.text('Главная').first).dx, 16);
      final action = tester.getRect(find.bySemanticsLabel('Ещё'));
      expect(action.right, 440 - 16);
      expect(action.top, 34 + 8);
      expect(find.byType(DsAppBarBackButton), findsNothing);
    });

    testWidgets('text scale 2 and a long title at 320: no overflow', (
      tester,
    ) async {
      await _pump(
        tester,
        Scaffold(
          appBar: DsLargeAppBar(
            title: _longTitle,
            actions: [_action('a'), _action('b')],
          ),
        ),
        width: 320,
        textScale: 2,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('sliver collapses 72 → 52 and swaps the titles', (
      tester,
    ) async {
      await _pump(
        tester,
        Scaffold(
          body: CustomScrollView(
            slivers: [
              DsSliverLargeAppBar(
                title: 'Главная',
                actions: [_action('Ещё')],
              ),
              _sliverList(),
            ],
          ),
        ),
      );
      final header = find.byType(DsLargeAppBarLayout);
      expect(tester.getSize(header).height, DsSize.appBarLarge);
      final titles = find.text('Главная');
      expect(_opacityOf(tester, titles.first), 1);
      expect(_opacityOf(tester, titles.last), 0);
      expect(_excluded(tester, titles.first), isFalse);
      expect(_excluded(tester, titles.last), isTrue);

      await tester.drag(find.byType(CustomScrollView), const Offset(0, -15));
      await tester.pump();
      expect(_opacityOf(tester, titles.last), closeTo(0.5, 0.01));

      await tester.drag(find.byType(CustomScrollView), const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(tester.getSize(header).height, DsSize.appBarCompact);
      expect(_opacityOf(tester, titles.first), 0);
      expect(_opacityOf(tester, titles.last), 1);
      expect(_excluded(tester, titles.first), isTrue);
      expect(_excluded(tester, titles.last), isFalse);
      expect(tester.getCenter(titles.last).dx, closeTo(220, 0.5));
      expect(tester.getTopRight(find.bySemanticsLabel('Ещё')).dx, 436);
      expect(
        _barColor(tester, header),
        _colors(tester).surfaceContainer,
      );
    });

    testWidgets('sliver with reduced motion switches without a fade', (
      tester,
    ) async {
      await _pump(
        tester,
        Scaffold(
          body: CustomScrollView(
            slivers: [
              const DsSliverLargeAppBar(title: 'Главная'),
              _sliverList(),
            ],
          ),
        ),
        reduceMotion: true,
      );
      final titles = find.text('Главная');
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -15));
      await tester.pump();
      expect(_opacityOf(tester, titles.first), 1);
      expect(_opacityOf(tester, titles.last), 0);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -30));
      await tester.pump();
      expect(_opacityOf(tester, titles.first), 0);
      expect(_opacityOf(tester, titles.last), 1);
    });
  });

  group('DsModalAppBar', () {
    testWidgets('cancel and confirm at the ends, title centred', (
      tester,
    ) async {
      var saved = 0;
      await _pump(
        tester,
        Scaffold(
          appBar: DsModalAppBar(
            title: 'Редактирование',
            cancelLabel: 'Отмена',
            onCancel: () {},
            confirmLabel: 'Готово',
            onConfirm: () => saved++,
          ),
        ),
        top: 20,
      );
      expect(
        tester.getSize(find.byType(DsModalAppBar)).height,
        20 + DsSize.appBarModal,
      );
      final cancel = tester.getRect(find.byType(DsButton).first);
      final confirm = tester.getRect(find.byType(DsButton).last);
      expect(cancel.left, 4);
      expect(confirm.right, 436);
      expect(cancel.top, 24);
      expect(
        tester.getCenter(find.text('Редактирование')).dx,
        closeTo(220, 0.5),
      );
      await tester.tap(find.text('Готово'));
      expect(saved, 1);
    });

    testWidgets('confirm disabled, loading, hidden; cancel pops', (
      tester,
    ) async {
      await _pump(
        tester,
        const Scaffold(
          appBar: DsModalAppBar(
            title: 'Редактирование',
            cancelLabel: 'Отмена',
            confirmLabel: 'Готово',
          ),
        ),
      );
      expect(
        tester.widget<DsButton>(find.byType(DsButton).last).onPressed,
        isNull,
      );

      await _pump(
        tester,
        Scaffold(
          appBar: DsModalAppBar(
            title: 'Редактирование',
            cancelLabel: 'Отмена',
            confirmLabel: 'Готово',
            onConfirm: () {},
            confirmLoading: true,
          ),
        ),
      );
      expect(
        tester.widget<DsButton>(find.byType(DsButton).last).loading,
        isTrue,
      );

      await _pump(
        tester,
        Builder(
          builder: (context) => Scaffold(
            body: GestureDetector(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const Scaffold(
                    appBar: DsModalAppBar(
                      title: 'Редактирование',
                      cancelLabel: 'Отмена',
                    ),
                  ),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.byType(DsButton), findsOneWidget);
      await tester.tap(find.text('Отмена'));
      await tester.pumpAndSettle();
      expect(find.byType(DsModalAppBar), findsNothing);
    });

    testWidgets('text scale 2 at 320: no overflow', (tester) async {
      await _pump(
        tester,
        Scaffold(
          appBar: DsModalAppBar(
            title: _longTitle,
            cancelLabel: 'Отмена',
            confirmLabel: 'Сохранить',
            onConfirm: () {},
          ),
        ),
        width: 320,
        textScale: 2,
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('DsPageHeader', () {
    testWidgets('search under the bar with 16 sides; without search', (
      tester,
    ) async {
      await _pump(
        tester,
        const Scaffold(
          body: Column(
            children: [
              DsPageHeader(
                appBar: DsLargeAppBar(title: 'Главная'),
                search: DsSearchBar(placeholder: 'Поиск'),
              ),
            ],
          ),
        ),
      );
      final search = tester.getRect(find.byType(DsSearchBar));
      expect(search.left, 16);
      expect(search.right, 424);
      expect(search.top, DsSize.appBarLarge);
      expect(
        tester.getSize(find.byType(DsPageHeader)).height,
        search.bottom + 16,
      );

      await _pump(
        tester,
        const Scaffold(
          body: Column(
            children: [
              DsPageHeader(appBar: DsAppBar(title: _title)),
            ],
          ),
        ),
      );
      expect(
        tester.getSize(find.byType(DsPageHeader)).height,
        DsSize.appBarCompact,
      );
    });
  });

  group('DsBottomActionBar', () {
    const primary = DsBottomAction(label: 'Продолжить', onPressed: null);

    testWidgets('single: one Primary filling the width', (tester) async {
      await _pump(
        tester,
        const Scaffold(
          bottomNavigationBar: DsBottomActionBar(primary: primary),
        ),
      );
      final button = tester.getRect(find.byType(DsButton));
      expect(button.left, 16);
      expect(button.right, 424);
      expect(
        tester.getSize(find.byType(DsBottomActionBar)).height,
        48 + 24 + 1,
      );
    });

    testWidgets('row: outlined secondary and primary share the width', (
      tester,
    ) async {
      var taps = 0;
      await _pump(
        tester,
        Scaffold(
          bottomNavigationBar: DsBottomActionBar(
            primary: DsBottomAction(
              label: 'Сохранить',
              onPressed: () => taps++,
            ),
            secondary: DsBottomAction(label: 'Назад', onPressed: () {}),
          ),
        ),
      );
      final buttons = tester.widgetList<DsButton>(find.byType(DsButton));
      expect(buttons.map((b) => b.type), [
        DsButtonType.outlined,
        DsButtonType.primary,
      ]);
      final first = tester.getRect(find.byType(DsButton).first);
      final last = tester.getRect(find.byType(DsButton).last);
      expect(first.width, last.width);
      expect(last.left - first.right, 8);
      await tester.tap(find.text('Сохранить'));
      expect(taps, 1);
    });

    testWidgets('stacked: primary above a text secondary', (tester) async {
      await _pump(
        tester,
        Scaffold(
          bottomNavigationBar: DsBottomActionBar(
            primary: primary,
            secondary: DsBottomAction(label: 'Позже', onPressed: () {}),
            stacked: true,
          ),
        ),
      );
      final buttons = tester.widgetList<DsButton>(find.byType(DsButton));
      expect(buttons.map((b) => b.type), [
        DsButtonType.primary,
        DsButtonType.text,
      ]);
      expect(
        tester.getRect(find.byType(DsButton).last).top -
            tester.getRect(find.byType(DsButton).first).bottom,
        8,
      );
    });

    testWidgets('keeps the safe area; sits on the keyboard without it', (
      tester,
    ) async {
      const bar = Scaffold(
        bottomNavigationBar: DsBottomActionBar(primary: primary),
      );
      await _pump(tester, bar, bottom: 34);
      expect(tester.getRect(find.byType(DsButton)).bottom, 800 - 34 - 12);

      await _pump(tester, bar, bottom: 34, keyboard: 300);
      expect(tester.getRect(find.byType(DsButton)).bottom, 800 - 300 - 12);
    });

    testWidgets('long labels at 320 and text scale 2: no overflow', (
      tester,
    ) async {
      await _pump(
        tester,
        Scaffold(
          bottomNavigationBar: DsBottomActionBar(
            primary: DsBottomAction(
              label: 'Записаться и отметиться сейчас',
              onPressed: () {},
            ),
            secondary: DsBottomAction(
              label: 'Отложить решение',
              onPressed: () {},
            ),
          ),
        ),
        width: 320,
        textScale: 2,
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('page transitions and theme', () {
    test(
      'theme: app bar centring, inset, scrolled colour; design-system builders',
      () {
        final theme = DsTheme.light();
        expect(theme.appBarTheme.centerTitle, isTrue);
        expect(theme.appBarTheme.titleSpacing, DsSpacing.spacing16);
        expect(theme.appBarTheme.toolbarHeight, DsSize.appBarCompact);
        expect(
          WidgetStateProperty.resolveAs(theme.appBarTheme.backgroundColor, {
            WidgetState.scrolledUnder,
          }),
          theme.colorScheme.surfaceContainer,
        );
        for (final platform in TargetPlatform.values) {
          final builder = theme.pageTransitionsTheme.builders[platform];
          expect(builder, isA<DsPageTransitionsBuilder>());
          expect(builder?.transitionDuration, DsMotion.durationEnter);
          expect(builder?.reverseTransitionDuration, DsMotion.durationExit);
        }
      },
    );

    for (final reduce in [false, true]) {
      testWidgets('push with reduced motion $reduce', (tester) async {
        await _pump(
          tester,
          Builder(
            builder: (context) => Scaffold(
              body: GestureDetector(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const Scaffold(body: Text('next')),
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
          reduceMotion: reduce,
        );
        expect(tester.element(find.text('open')).dsReduceMotion, reduce);
        await tester.tap(find.text('open'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        // Midway through the 300 ms transition the new page is either
        // still moving in or, with reduced motion, already in place.
        final page = tester.getRect(
          find.ancestor(of: find.text('next'), matching: find.byType(Scaffold)),
        );
        expect(page.topLeft == Offset.zero, reduce);
        await tester.pumpAndSettle();
        expect(find.text('next'), findsOneWidget);
      });
    }
  });

  group('review fixes: app bars', () {
    testWidgets('full-screen dialog route shows Close and pops', (
      tester,
    ) async {
      await _pump(
        tester,
        Builder(
          builder: (context) => Scaffold(
            body: GestureDetector(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  fullscreenDialog: true,
                  builder: (_) => const Scaffold(
                    body: CustomScrollView(
                      slivers: [DsSliverAppBar(title: _title)],
                    ),
                  ),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<DsIconButton>(find.byType(DsIconButton)).icon,
        DsIcons.close,
      );
      await tester.tap(find.bySemanticsLabel('Close'));
      await tester.pumpAndSettle();
      expect(find.text(_title), findsNothing);
    });

    for (final sliver in [false, true]) {
      testWidgets('a Scaffold drawer shows Menu (sliver $sliver)', (
        tester,
      ) async {
        await _pump(
          tester,
          Scaffold(
            drawer: const Drawer(child: Text('drawer')),
            appBar: sliver ? null : const DsAppBar(title: _title),
            body: sliver
                ? const CustomScrollView(
                    slivers: [DsSliverAppBar(title: _title)],
                  )
                : null,
          ),
        );
        expect(
          tester.widget<DsIconButton>(find.byType(DsIconButton)).icon,
          DsIcons.menu,
        );
        await tester.tap(find.bySemanticsLabel('Open menu'));
        await tester.pumpAndSettle();
        expect(find.text('drawer'), findsOneWidget);
      });
    }

    testWidgets('every bar caps text scale at 1.2', (tester) async {
      Future<void> check(
        PreferredSizeWidget bar,
        String text,
        double line,
      ) async {
        await _pump(tester, Scaffold(appBar: bar), textScale: 2);
        expect(tester.takeException(), isNull);
        expect(
          tester.getSize(find.text(text).first).height,
          closeTo(line * DsSize.appBarMaxTextScale, 0.5),
        );
      }

      await check(const DsAppBar(title: _title), _title, 24);
      await check(const DsLargeAppBar(title: 'Главная'), 'Главная', 40);
      await check(
        const DsModalAppBar(title: 'Ред', cancelLabel: 'Отмена'),
        'Ред',
        24,
      );
    });

    testWidgets('large and modal titles are headers that name the route', (
      tester,
    ) async {
      Semantics header(String text) => tester.widget<Semantics>(
        find
            .ancestor(
              of: find.text(text).first,
              matching: find.byType(Semantics),
            )
            .first,
      );
      await _pump(
        tester,
        const Scaffold(appBar: DsLargeAppBar(title: 'Главная')),
      );
      expect(header('Главная').properties.header, isTrue);
      expect(header('Главная').properties.namesRoute, isTrue);
      await _pump(
        tester,
        const Scaffold(
          appBar: DsModalAppBar(title: 'Ред', cancelLabel: 'Отмена'),
        ),
      );
      expect(header('Ред').properties.header, isTrue);
      expect(header('Ред').properties.namesRoute, isTrue);
    });

    testWidgets('collapsing: exactly one title in semantics at rest', (
      tester,
    ) async {
      await _pump(
        tester,
        Scaffold(
          body: CustomScrollView(
            slivers: [
              const DsSliverLargeAppBar(title: 'Главная'),
              _sliverList(),
            ],
          ),
        ),
      );
      final titles = find.text('Главная');
      // 5 of 20: large title still visible.
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -5));
      await tester.pump();
      expect(_excluded(tester, titles.first), isFalse);
      expect(_excluded(tester, titles.last), isTrue);
      // 15 of 20 (t = 0.75): large faded out, compact half in.
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -10));
      await tester.pump();
      expect(_opacityOf(tester, titles.first), 0);
      expect(_excluded(tester, titles.first), isTrue);
      expect(_excluded(tester, titles.last), isFalse);
    });

    testWidgets('modal: long labels ellipsize clear of the title', (
      tester,
    ) async {
      await _pump(
        tester,
        Scaffold(
          appBar: DsModalAppBar(
            title: 'Ред',
            cancelLabel: 'Отменить все изменения и закрыть',
            confirmLabel: 'Сохранить все изменения сейчас',
            onConfirm: () {},
          ),
        ),
        width: 320,
      );
      expect(tester.takeException(), isNull);
      final title = tester.getRect(find.text('Ред'));
      final cancel = tester.getRect(find.byType(DsButton).first);
      final confirm = tester.getRect(find.byType(DsButton).last);
      expect(cancel.width, lessThanOrEqualTo((320 - 8 - 8) / 3 + 0.01));
      expect(cancel.right, lessThanOrEqualTo(title.left));
      expect(confirm.left, greaterThanOrEqualTo(title.right));
    });

    testWidgets('modal: Cancel is disabled while saving', (tester) async {
      await _pump(
        tester,
        Scaffold(
          appBar: DsModalAppBar(
            title: 'Ред',
            cancelLabel: 'Отмена',
            onCancel: () {},
            confirmLabel: 'Готово',
            onConfirm: () {},
            confirmLoading: true,
          ),
        ),
      );
      expect(
        tester.widget<DsButton>(find.byType(DsButton).first).onPressed,
        isNull,
      );
    });

    for (final dark in [false, true]) {
      testWidgets('status bar style under large and modal bars, dark $dark', (
        tester,
      ) async {
        final theme = dark ? DsTheme.dark() : DsTheme.light();
        final expected = dark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark;
        for (final bar in const <PreferredSizeWidget>[
          DsLargeAppBar(title: 'Главная'),
          DsModalAppBar(title: 'Ред', cancelLabel: 'Отмена'),
        ]) {
          await _pump(tester, Scaffold(appBar: bar), theme: theme);
          final region = tester.widget<AnnotatedRegion<SystemUiOverlayStyle>>(
            find
                .descendant(
                  of: find.byWidget(bar),
                  matching: find.byType(AnnotatedRegion<SystemUiOverlayStyle>),
                )
                .first,
          );
          expect(region.value, expected, reason: '$bar');
        }
      });
    }
  });

  group('review fixes: bottom bar and transitions', () {
    testWidgets('safeArea false drops the bottom inset', (tester) async {
      await _pump(
        tester,
        const Scaffold(
          bottomNavigationBar: DsBottomActionBar(
            primary: DsBottomAction(label: 'Продолжить', onPressed: null),
            safeArea: false,
          ),
        ),
        bottom: 34,
      );
      expect(tester.getRect(find.byType(DsButton)).bottom, 800 - 12);
    });

    test('platform builder is the Material one per platform', () {
      for (final platform in TargetPlatform.values) {
        final expected =
            const PageTransitionsTheme().builders[platform] ??
            const ZoomPageTransitionsBuilder();
        expect(
          DsPageTransitionsBuilder(
            platform: platform,
          ).platformBuilder.runtimeType,
          expected.runtimeType,
          reason: '$platform',
        );
      }
    });

    for (final reduce in [false, true]) {
      testWidgets('iOS edge swipe pops, reduced motion $reduce', (
        tester,
      ) async {
        await _pump(
          tester,
          Builder(
            builder: (context) => Scaffold(
              body: GestureDetector(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const Scaffold(body: Text('next')),
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
          theme: DsTheme.light().copyWith(platform: TargetPlatform.iOS),
          reduceMotion: reduce,
        );
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();
        expect(find.text('next'), findsOneWidget);
        await tester.dragFrom(const Offset(5, 400), const Offset(400, 0));
        await tester.pumpAndSettle();
        expect(find.text('next'), findsNothing);
        expect(find.text('open'), findsOneWidget);
      });
    }

    testWidgets('delegated transition is skipped under reduced motion', (
      tester,
    ) async {
      final builder = TargetPlatform.values
          .map((platform) => DsPageTransitionsBuilder(platform: platform))
          .firstWhere((b) => b.platformBuilder.delegatedTransition != null);
      final delegated = builder.delegatedTransition;
      expect(delegated, isNotNull);
      const child = SizedBox(key: Key('child'));
      for (final reduce in [false, true]) {
        Widget? built;
        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(disableAnimations: reduce),
            child: Builder(
              builder: (context) {
                built = delegated?.call(
                  context,
                  const AlwaysStoppedAnimation(0.5),
                  const AlwaysStoppedAnimation(0.5),
                  false,
                  child,
                );
                return const SizedBox.shrink();
              },
            ),
          ),
        );
        expect(identical(built, child), reduce, reason: 'reduce $reduce');
      }
    });
  });
}
