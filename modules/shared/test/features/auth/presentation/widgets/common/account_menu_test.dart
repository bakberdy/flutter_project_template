import 'package:brand/brand.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../../../../../design_system/test/support/package_assets.dart';
import '../../../../../support/product_harness.dart';

AccountMenu _signedIn({
  VoidCallback? onProfile,
  VoidCallback? onSignOut,
}) => AccountMenu.signedIn(
  name: 'Баха Есентай',
  detail: '+7 707 123 45 67',
  items: [
    AccountMenuItem(label: 'Мой профиль', onTap: onProfile ?? () {}),
    AccountMenuItem(label: 'Мои встречи', onTap: () {}),
    AccountMenuItem(label: 'Сохранённое', onTap: () {}),
    AccountMenuItem(label: 'Уведомления', count: 3, onTap: () {}),
    AccountMenuItem(label: 'Настройки', onTap: () {}),
    AccountMenuItem(label: 'Поддержка', onTap: () {}),
  ],
  signOutLabel: 'Выйти',
  onSignOut: onSignOut ?? () {},
);

AccountMenu _signedOut({VoidCallback? onSignIn}) => AccountMenu.signedOut(
  title: 'Присоединяйтесь к ${BrandConfig.appName}',
  body: 'Войдите, чтобы создавать встречи и находить компанию.',
  signInLabel: 'Войти',
  onSignIn: onSignIn ?? () {},
);

void main() {
  usePackageAssets();
  final theme = DsTheme.light();
  final menu = find.byType(AccountMenu);

  testWidgets('signed in: identity, rows with badge, destructive sign-out', (
    tester,
  ) async {
    var profile = 0;
    var signOut = 0;
    await pumpProduct(
      tester,
      _signedIn(onProfile: () => profile++, onSignOut: () => signOut++),
      width: 320,
    );
    final avatar = tester.widget<DsAvatar>(find.byType(DsAvatar));
    expect(avatar.size, DsAvatarSize.large);
    expect(avatar.name, 'Баха Есентай');
    expect(
      tester.widget<Text>(find.text('Баха Есентай')).style?.fontSize,
      theme.textTheme.titleMedium?.fontSize,
    );
    expect(find.byType(DsSettingsRow), findsNWidgets(6));
    expect(find.byType(DsDivider), findsNWidgets(2));
    expect(find.byType(DsBadge), findsOneWidget);
    final button = tester.widget<DsButton>(find.byType(DsButton));
    expect(button.type, DsButtonType.text);
    expect(button.tone, DsActionTone.destructive);
    await tester.tap(find.text('Мой профиль'));
    await tester.tap(find.text('Выйти'));
    expect((profile, signOut), (1, 1));
    // Content only: padding 8 (the popover or sheet gives the surface).
    expect(
      tester.getTopLeft(find.byType(DsAvatar)) - tester.getTopLeft(menu),
      const Offset(8, 8),
    );
  });

  testWidgets('signed out: header, body and the sign-in button', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    var signIn = 0;
    await pumpProduct(tester, _signedOut(onSignIn: () => signIn++));
    expect(find.byType(DsAvatar), findsNothing);
    expect(
      tester.getSemantics(
        find.text('Присоединяйтесь к ${BrandConfig.appName}'),
      ),
      isSemantics(isHeader: true),
    );
    await tester.tap(find.text('Войти'));
    expect(signIn, 1);
    handle.dispose();
  });

  testWidgets('no rows: one divider; count 0 shows no badge', (tester) async {
    await pumpProduct(
      tester,
      AccountMenu.signedIn(
        name: 'Баха Есентай',
        items: const [],
        signOutLabel: 'Выйти',
        onSignOut: () {},
      ),
    );
    expect(find.byType(DsDivider), findsOneWidget);
    await pumpProduct(
      tester,
      AccountMenu.signedIn(
        name: 'Баха Есентай',
        items: [
          AccountMenuItem(label: 'Уведомления', count: 0, onTap: () {}),
        ],
        signOutLabel: 'Выйти',
        onSignOut: () {},
      ),
    );
    expect(find.byType(DsBadge), findsNothing);
  });

  test('names and labels must not be empty', () {
    expect(
      () => AccountMenu.signedIn(
        name: '',
        items: const [],
        signOutLabel: 'Выйти',
        onSignOut: () {},
      ),
      throwsAssertionError,
    );
    expect(
      () => AccountMenu.signedOut(
        title: BrandConfig.appName,
        signInLabel: '',
        onSignIn: () {},
      ),
      throwsAssertionError,
    );
  });

  testWidgets('unbounded 320; RTL; 320 × 2 Kazakh fits', (tester) async {
    await pumpProduct(tester, _signedIn(), width: null);
    expect(tester.getSize(menu).width, DsSize.popoverMaxWidth);
    await pumpProduct(tester, _signedIn(), direction: TextDirection.rtl);
    expect(
      tester.getTopRight(menu).dx -
          tester.getTopRight(find.byType(DsAvatar)).dx,
      8,
    );
    await pumpProduct(
      tester,
      AccountMenu.signedIn(
        name: 'Бақберді Есентай',
        detail: '+7 707 123 45 67',
        items: [
          AccountMenuItem(label: 'Менің профилім', onTap: () {}),
          AccountMenuItem(
            label: 'Хабарландырулар',
            count: 120,
            onTap: () {},
          ),
        ],
        signOutLabel: 'Шығу',
        onSignOut: () {},
      ),
      width: 320,
      textScale: 2,
      locale: const Locale('kk'),
    );
    expect(tester.takeException(), isNull);
  });

  productGoldens(
    'account_menu',
    () => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: DsSpacing.spacing24,
      children: [_signedIn(), _signedOut()],
    ),
    width: 320,
  );
}
