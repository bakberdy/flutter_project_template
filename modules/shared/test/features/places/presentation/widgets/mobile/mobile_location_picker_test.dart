import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';
import 'package:shared/ui_mobile.dart';

import '../../../../../../../design_system/test/support/package_assets.dart';
import '../../../../../support/product_harness.dart';
import '../common/location_picker_cases.dart';

void main() {
  usePackageAssets();
  final scheme = DsTheme.light().colorScheme;

  locationPickerCases(desktop: false);

  testWidgets('mobile: Surface fill, padding 16, title title/large', (
    tester,
  ) async {
    await pumpProduct(tester, samplePicker(desktop: false));
    final fill = tester.widget<ColoredBox>(
      find
          .descendant(
            of: find.byType(MobileLocationPicker),
            matching: find.byType(ColoredBox),
          )
          .first,
    );
    expect(fill.color, scheme.surface);
    final box = tester.getRect(find.byType(MobileLocationPicker));
    expect(
      tester.getRect(find.text(sampleTitle)).left,
      closeTo(box.left + 16, 1),
    );
  });

  productGoldens(
    'mobile_location_picker',
    () => samplePicker(
      desktop: false,
      status: LocationPickerStatus.selected,
    ),
  );
  productGoldens(
    'mobile_location_picker_error',
    () => samplePicker(desktop: false, status: LocationPickerStatus.error),
  );
}
