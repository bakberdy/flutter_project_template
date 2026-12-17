import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../../../../../design_system/test/support/package_assets.dart';
import '../../../../../support/product_harness.dart';

const _title = 'Отмечено 4 из 10';
const _hint =
    'Покажите QR-код участникам или отметьте их вручную до пн, 16 ноября, '
    '00:00';

void main() {
  usePackageAssets();
  final theme = DsTheme.light();

  testWidgets('title and hint: Figma styles, gap 4, no background', (
    tester,
  ) async {
    await pumpProduct(
      tester,
      const AttendanceSummary(title: _title, hint: _hint),
    );
    final title = tester.widget<Text>(find.text(_title));
    expect(title.style?.fontSize, theme.textTheme.titleMedium?.fontSize);
    expect(title.style?.color, theme.colorScheme.onSurface);
    final hint = tester.widget<Text>(find.text(_hint));
    expect(hint.style?.fontSize, theme.textTheme.bodyMedium?.fontSize);
    expect(hint.style?.color, theme.colorScheme.onSurfaceVariant);
    expect(
      tester.getTopLeft(find.text(_hint)).dy -
          tester.getBottomLeft(find.text(_title)).dy,
      4,
    );
    expect(tester.getSize(find.byType(AttendanceSummary)).width, 408);
    expect(
      find.descendant(
        of: find.byType(AttendanceSummary),
        matching: find.byType(DecoratedBox),
      ),
      findsNothing,
    );
  });

  testWidgets('without a hint: one line', (tester) async {
    await pumpProduct(tester, const AttendanceSummary(title: _title));
    expect(find.byType(Text), findsOneWidget);
  });

  testWidgets('unbounded width: Figma 408', (tester) async {
    await pumpProduct(
      tester,
      const AttendanceSummary(title: _title),
      width: null,
    );
    expect(tester.getSize(find.byType(AttendanceSummary)).width, 408);
  });

  productGoldens(
    'attendance_summary',
    () => const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: DsSpacing.spacing24,
      children: [
        AttendanceSummary(title: _title, hint: _hint),
        AttendanceSummary(title: 'Явка не отмечена'),
      ],
    ),
  );
}
