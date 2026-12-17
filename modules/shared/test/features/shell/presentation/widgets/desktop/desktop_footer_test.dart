import 'dart:ui' show SemanticsRole;

import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';
import 'package:shared/ui_desktop.dart';

import '../../../../../../../design_system/test/support/package_assets.dart';
import '../../../../../support/shell_harness.dart';

void main() {
  usePackageAssets();

  final theme = DsTheme.light();
  const tagline = 'Less scrolling. More living.';
  const copyright = '© 2026 Example · Алматы';

  final opened = <String>[];

  List<FooterLink> links(List<String> labels) => [
    for (final label in labels)
      FooterLink(label: label, onPressed: () => opened.add(label)),
  ];

  const three = ['О проекте', 'Правила сообщества', 'Поддержка'];

  Future<void> pumpFooter(
    WidgetTester tester,
    Widget child, {
    required Size size,
    double textScale = 1,
  }) => pumpShell(
    tester,
    size: size,
    textScale: textScale,
    child: Align(alignment: Alignment.bottomCenter, child: child),
  );

  testWidgets('desktop: padding 32, wordmark and tagline, links, copyright', (
    tester,
  ) async {
    opened.clear();
    await pumpFooter(
      tester,
      DesktopFooter(
        tagline: tagline,
        links: links(three),
        copyright: copyright,
      ),
      size: const Size(1280, 900),
    );
    final footer = find.byType(DesktopFooter);
    expect(tester.getSize(footer).width, 1280);
    final top = tester.getTopLeft(footer);
    expect(
      tester.getTopLeft(find.text(brandWordmark)) - top,
      const Offset(32, 32),
    );
    expect(
      tester.widget<Text>(find.text(brandWordmark)).style?.fontSize,
      theme.textTheme.headlineMedium?.fontSize,
    );
    final taglineText = tester.widget<Text>(find.text(tagline));
    expect(taglineText.style?.fontSize, theme.textTheme.titleLarge?.fontSize);
    expect(taglineText.style?.color, theme.colorScheme.onSurface);
    expect(
      tester.getTopLeft(find.text(tagline)).dx,
      tester.getTopRight(find.text(brandWordmark)).dx + 16,
    );
    final copyrightText = tester.widget<Text>(find.text(copyright));
    expect(copyrightText.style?.fontSize, theme.textTheme.bodySmall?.fontSize);
    expect(copyrightText.style?.color, theme.colorScheme.onSurfaceVariant);
    expect(find.byType(DsLink), findsNWidgets(3));
    expect(find.text('·'), findsNWidgets(2));
    expect(
      tester.getBottomLeft(find.text(copyright)).dy,
      tester.getBottomLeft(footer).dy - 32,
    );
    final fill = tester.widget<ColoredBox>(
      find.descendant(of: footer, matching: find.byType(ColoredBox)).first,
    );
    expect(fill.color, theme.colorScheme.surface);
    await tester.tap(find.text('Поддержка'));
    expect(opened, ['Поддержка']);
  });

  testWidgets('desktop: unbounded width is the Figma 1280', (tester) async {
    await pumpShell(
      tester,
      size: const Size(1440, 900),
      child: const SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DesktopFooter(),
      ),
    );
    expect(tester.getSize(find.byType(DesktopFooter)).width, 1280);
  });

  testWidgets('only the wordmark without tagline, links and copyright', (
    tester,
  ) async {
    await pumpFooter(
      tester,
      const DesktopFooter(),
      size: const Size(1280, 900),
    );
    expect(find.byType(DsLink), findsNothing);
    expect(find.byType(Text), findsOneWidget);
    // Wordmark (headline/medium, 36 high) plus padding 32 on both sides.
    expect(tester.getSize(find.byType(DesktopFooter)).height, 100);
  });

  testWidgets('semantics: contentInfo, links, separators hidden', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpFooter(
      tester,
      DesktopFooter(links: links(three), copyright: copyright),
      size: const Size(1280, 900),
    );
    final region = tester.getSemantics(
      find.descendant(
        of: find.byType(DesktopFooter),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Semantics &&
              widget.properties.role == SemanticsRole.contentInfo,
        ),
      ),
    );
    expect(region.role, SemanticsRole.contentInfo);
    expect(
      tester.getSemantics(find.text('Поддержка')),
      isSemantics(label: 'Поддержка', isLink: true, hasTapAction: true),
    );
    expect(find.bySemanticsLabel('·'), findsNothing);
    handle.dispose();
  });

  testWidgets('desktop wide window: Surface full width, content in 1280', (
    tester,
  ) async {
    await pumpFooter(
      tester,
      const DesktopFooter(tagline: tagline),
      size: const Size(1600, 900),
    );
    final footer = find.byType(DesktopFooter);
    expect(tester.getSize(footer).width, 1600);
    expect(
      tester.getTopLeft(find.text(brandWordmark)).dx,
      (1600 - 1280) / 2 + 32,
    );
    expect(
      tester.getTopRight(find.text(tagline)).dx,
      lessThanOrEqualTo(1600 - (1600 - 1280) / 2 - 32),
    );
  });

  testWidgets('empty tagline and copyright are hidden like null', (
    tester,
  ) async {
    await pumpFooter(
      tester,
      const DesktopFooter(tagline: '', copyright: ''),
      size: const Size(1280, 900),
    );
    expect(find.byType(Text), findsOneWidget);
    expect(tester.getSize(find.byType(DesktopFooter)).height, 100);
  });

  testWidgets('a link without onPressed is disabled', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpFooter(
      tester,
      const DesktopFooter(
        links: [FooterLink(label: 'Поддержка', onPressed: null)],
      ),
      size: const Size(1280, 900),
    );
    expect(tester.widget<DsLink>(find.byType(DsLink)).onPressed, isNull);
    expect(
      tester.getSemantics(find.text('Поддержка')),
      isSemantics(
        label: 'Поддержка',
        isLink: true,
        hasEnabledState: true,
        isEnabled: false,
        hasTapAction: false,
      ),
    );
    handle.dispose();
  });
}
