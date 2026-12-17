import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';
import 'package:shared/ui_desktop.dart';

import '../../../../../../../design_system/test/support/package_assets.dart';
import '../../../../../support/product_harness.dart';
import '../common/location_picker_cases.dart';

void main() {
  usePackageAssets();
  final scheme = DsTheme.light().colorScheme;

  locationPickerCases(desktop: true);

  testWidgets('desktop: Surface, Corner/Extra-large, the error under '
      'the search; unbounded 960', (
    tester,
  ) async {
    await pumpProduct(tester, samplePicker(desktop: true), width: 960);
    final material = tester.widget<Material>(
      find
          .descendant(
            of: find.byType(DesktopLocationPicker),
            matching: find.byType(Material),
          )
          .first,
    );
    expect(material.color, scheme.surface);
    expect(material.shape, DsShape.shapeExtraLarge);
    await pumpProduct(
      tester,
      samplePicker(desktop: true, status: LocationPickerStatus.error),
      width: 960,
    );
    final field = tester.getRect(find.byType(DsCombobox<String>));
    final error = tester.getRect(find.byType(DsStateView));
    expect(error.top, closeTo(field.bottom + 24, 1));
    await pumpProduct(tester, samplePicker(desktop: true), width: null);
    expect(tester.getSize(find.byType(DesktopLocationPicker)).width, 960);
  });

  productGoldens(
    'desktop_location_picker',
    () => samplePicker(desktop: true),
    width: 960,
  );
  productGoldens(
    'desktop_location_picker_selected',
    () => samplePicker(desktop: true, status: LocationPickerStatus.selected),
    width: 960,
  );
  productGoldens(
    'desktop_location_picker_error',
    () => samplePicker(desktop: true, status: LocationPickerStatus.error),
    width: 960,
  );
}
