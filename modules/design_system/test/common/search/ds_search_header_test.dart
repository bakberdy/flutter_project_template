import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/package_assets.dart';
import '../inputs/support/input_harness.dart';

void main() {
  usePackageAssets();

  testWidgets('Cancel calls back and leaves the rest of the width to the bar', (
    tester,
  ) async {
    var cancelled = 0;
    await pumpField(
      tester,
      DsSearchHeader(
        bar: const DsSearchBar(placeholder: 'Search events'),
        cancelLabel: 'Cancel',
        onCancel: () => cancelled++,
      ),
    );

    await tester.tap(find.text('Cancel'));
    expect(cancelled, 1);
    expect(
      tester.getSize(find.byType(DsSearchBar)).width,
      greaterThan(tester.getSize(find.byType(DsButton)).width),
    );
  });
}
