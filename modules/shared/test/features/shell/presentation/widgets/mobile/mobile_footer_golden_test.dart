import 'package:brand/brand.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';
import 'package:shared/ui_mobile.dart';

import '../../../../../../../design_system/test/support/package_assets.dart';
import '../../../../../support/product_harness.dart';

/// `MobileFooter`, light and dark (deferred-work L194, L203). The
/// images are generated and compared on Linux only (see
/// `flutter_test_config.dart`).
void main() {
  usePackageAssets();

  final footer = MobileFooter(
    tagline: 'Less scrolling. More living.',
    links: [
      for (final label in ['О проекте', 'Правила сообщества', 'Поддержка'])
        FooterLink(label: label, onPressed: () {}),
    ],
    copyright: '© 2026 ${BrandConfig.appName} · Алматы',
  );

  group('MobileFooter goldens', () {
    for (final dark in [false, true]) {
      final theme = dark ? 'dark' : 'light';

      testWidgets(theme, (tester) async {
        await pumpProduct(tester, footer, width: 440, dark: dark);
        await expectProductGolden(tester, 'mobile_footer_$theme');
      });
    }
  });
}
