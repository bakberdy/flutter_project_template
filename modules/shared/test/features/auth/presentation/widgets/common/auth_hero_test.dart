import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

import '../../../../../../../design_system/test/support/package_assets.dart';
import '../../../../../support/product_harness.dart';

void main() {
  usePackageAssets();
  final art = find.byType(DsAuthHeroArt);

  testWidgets('fills up to 392 at 392 : 340, centred', (tester) async {
    await pumpProduct(tester, const AuthHero(), width: 320);
    expect(tester.getSize(art).width, 320);
    expect(tester.getSize(art).height, closeTo(320 * 340 / 392, 0.01));
    await pumpProduct(tester, const AuthHero(), width: 560);
    expect(tester.getSize(art).width, closeTo(DsSize.authHero.width, 0.01));
    expect(
      tester.getSize(art).height,
      closeTo(DsSize.authHero.height, 0.01),
    );
    expect(
      tester.getCenter(art).dx,
      tester.getCenter(find.byType(AuthHero)).dx,
    );
  });

  testWidgets('decorative: nothing announced', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpProduct(tester, const AuthHero());
    expect(tester.getSemantics(find.byType(AuthHero)).label, isEmpty);
    handle.dispose();
  });

  productGoldens('auth_hero', () => const AuthHero(), width: 392);
}
