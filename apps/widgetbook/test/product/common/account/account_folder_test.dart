import 'package:design_system_widgetbook/src/catalogue_tree.dart';
import 'package:design_system_widgetbook/src/product/common/account/account_folder.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../../../../modules/design_system/test/support/package_assets.dart';
import '../../../support/catalogue_harness.dart';

void main() {
  usePackageAssets();

  String path(String component, String useCase) => CatalogueTree.route(
    component,
    useCase,
    root: CatalogueTree.product,
    platforms: const [CatalogueTree.common],
  );

  folderTests(
    components: AccountFolder.components,
    declared: AccountFolder.families,
    families: const {
      'AuthHero': AuthHero,
      'LogoutOptions': LogoutOptions,
      'NotificationItem': NotificationItem,
      'OtpLimitDialog': OtpLimitDialog,
      'ProfileHeader': ProfileHeader,
    },
    path: path,
  );

  test('every family has its variants as use cases', () {
    final useCases = {
      for (final component in AccountFolder.components())
        component.name: component.useCases.map((useCase) => useCase.name),
    };
    expect(useCases['AuthHero'], ['Default']);
    expect(useCases['LogoutOptions'], AccountFolder.logoutVariants.keys);
    expect(
      useCases['NotificationItem'],
      AccountFolder.notificationVariants.keys,
    );
    expect(useCases['OtpLimitDialog'], AccountFolder.otpVariants.keys);
    expect(useCases['ProfileHeader'], AccountFolder.profileVariants.keys);
  });

  testWidgets('variants map to the component properties', (tester) async {
    for (final MapEntry(key: name, value: signingOut)
        in AccountFolder.logoutVariants.entries) {
      await pumpCatalogue(tester, '/?path=${path('LogoutOptions', name)}');
      expect(
        first<LogoutOptions>(tester).signingOut,
        signingOut,
        reason: name,
      );
      await tester.pumpWidget(const SizedBox.shrink());
    }
    for (final MapEntry(key: name, value: read)
        in AccountFolder.notificationVariants.entries) {
      await pumpCatalogue(tester, '/?path=${path('NotificationItem', name)}');
      expect(first<NotificationItem>(tester).read, read, reason: name);
      await tester.pumpWidget(const SizedBox.shrink());
    }
    for (final MapEntry(key: name, value: ready)
        in AccountFolder.otpVariants.entries) {
      await pumpCatalogue(tester, '/?path=${path('OtpLimitDialog', name)}');
      expect(first<OtpLimitDialog>(tester).ready, ready, reason: name);
      await tester.pumpWidget(const SizedBox.shrink());
    }
    for (final MapEntry(key: name, value: (view, photoCover, upload))
        in AccountFolder.profileVariants.entries) {
      await pumpCatalogue(tester, '/?path=${path('ProfileHeader', name)}');
      final header = first<ProfileHeader>(tester);
      expect(header.view, view, reason: name);
      expect(header.cover != null, photoCover, reason: name);
      expect(header.upload, upload, reason: name);
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  testWidgets('a tap marks an unread notification as read', (tester) async {
    await pumpCatalogue(
      tester,
      '/?path=${path('NotificationItem', 'Unread')}',
    );
    expect(first<NotificationItem>(tester).read, isFalse);
    await tester.tap(find.text(AccountFolder.notificationTitle));
    await tester.pump();
    expect(first<NotificationItem>(tester).read, isTrue);
  });
}
