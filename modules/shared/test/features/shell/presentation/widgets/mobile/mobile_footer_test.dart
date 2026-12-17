import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';
import 'package:shared/ui_mobile.dart';

import '../../../../../../../design_system/test/support/package_assets.dart';
import '../../../../../support/shell_harness.dart';

void main() {
  usePackageAssets();

  const tagline = 'Less scrolling. More living.';
  const copyright = '© 2026 Example · Алматы';

  final opened = <String>[];

  List<FooterLink> links(List<String> labels) => [
    for (final label in labels)
      FooterLink(label: label, onPressed: () => opened.add(label)),
  ];

  const three = ['О проекте', 'Правила сообщества', 'Поддержка'];
  const five = [
    ...three,
    'Пользовательское соглашение',
    'Политика конфиденциальности',
  ];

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

  testWidgets('mobile: padding 16, tagline wraps, links wrap to lines', (
    tester,
  ) async {
    await pumpFooter(
      tester,
      MobileFooter(
        tagline: tagline,
        links: links(five),
        copyright: copyright,
      ),
      size: const Size(440, 900),
    );
    final footer = find.byType(MobileFooter);
    expect(tester.getSize(footer).width, 440);
    expect(
      tester.getTopLeft(find.text(brandWordmark)).dx -
          tester.getTopLeft(footer).dx,
      16,
    );
    // Wordmark centred against the wrapped tagline, which starts at 16.
    expect(
      tester.getTopLeft(find.text(tagline)).dy - tester.getTopLeft(footer).dy,
      16,
    );
    expect(
      tester.getCenter(find.text(brandWordmark)).dy,
      tester.getCenter(find.text(tagline)).dy,
    );
    expect(tester.getSize(find.text(tagline)).height, greaterThan(28));
    expect(
      tester.getTopLeft(find.text(five.last)).dy,
      greaterThan(tester.getTopLeft(find.text(five.first)).dy),
    );
    for (final label in five) {
      expect(tester.getTopRight(find.text(label)).dx, lessThan(440 - 16));
    }
  });

  testWidgets('mobile: unbounded width is the Figma 440', (tester) async {
    await pumpShell(
      tester,
      child: const SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: MobileFooter(),
      ),
    );
    expect(tester.getSize(find.byType(MobileFooter)).width, 440);
  });

  testWidgets('mobile: 320 at text scale 2, no overflow', (tester) async {
    await pumpShell(
      tester,
      size: const Size(320, 900),
      textScale: 2,
      child: SingleChildScrollView(
        child: MobileFooter(
          tagline: tagline,
          links: links(five),
          copyright: copyright,
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('a separator stays on the line of the link after it', (
    tester,
  ) async {
    for (final width in [440.0, 360.0, 320.0]) {
      await pumpShell(
        tester,
        size: Size(width, 900),
        child: SingleChildScrollView(
          child: MobileFooter(links: links(five)),
        ),
      );
      final separators = find.text('·');
      expect(separators, findsNWidgets(4));
      for (var i = 0; i < 4; i++) {
        expect(
          tester.getCenter(separators.at(i)).dy,
          tester.getCenter(find.text(five[i + 1])).dy,
          reason: '$width ${five[i + 1]}',
        );
        expect(
          tester.getTopLeft(separators.at(i)).dx,
          lessThan(tester.getTopLeft(find.text(five[i + 1])).dx),
        );
      }
      final wrap = tester.widget<Wrap>(find.byType(Wrap));
      expect(wrap.runSpacing, DsSpacing.spacing4);
    }
  });

  testWidgets('mobile wide window: the content fills the width', (
    tester,
  ) async {
    await pumpFooter(
      tester,
      const MobileFooter(copyright: copyright),
      size: const Size(900, 900),
    );
    expect(tester.getTopLeft(find.text(brandWordmark)).dx, 16);
  });

  testWidgets('narrower than the padding: no negative constraints', (
    tester,
  ) async {
    await pumpFooter(
      tester,
      const MobileFooter(),
      size: const Size(24, 900),
    );
    expect(tester.takeException(), isNull);
  });
}
