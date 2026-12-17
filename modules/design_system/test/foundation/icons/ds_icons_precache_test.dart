import 'package:design_system/design_system.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/package_assets.dart';

void main() {
  usePackageAssets();

  setUp(svg.cache.clear);

  testWidgets('DsIcon reuses the entry precache put in the svg cache', (
    tester,
  ) async {
    await tester.runAsync(
      () => DsIcons.precache(const [DsIcons.add, DsIcons.bell]),
    );
    expect(svg.cache.count, 2);

    await tester.pumpWidget(
      MaterialApp(
        theme: DsTheme.light(),
        home: const Row(
          children: [DsIcon(DsIcons.add), DsIcon(DsIcons.bell)],
        ),
      ),
    );

    // A DsIcon whose cache key differed from the precached one would add
    // a second entry for the same file.
    expect(svg.cache.count, 2);
  });
}
