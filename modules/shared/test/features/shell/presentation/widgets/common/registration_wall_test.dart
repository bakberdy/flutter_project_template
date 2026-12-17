import 'package:brand/brand.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../../../../../design_system/test/support/package_assets.dart';
import '../../../../../support/product_harness.dart';

/// Figma `Context=Profile` copy.
RegistrationWall _wall({
  List<String> benefits = const [
    'Профили и статистика организаторов',
    'Запись на встречи и лист ожидания',
    'Чаты встреч и напоминания',
  ],
  VoidCallback? onRegister,
  VoidCallback? onSignIn,
  VoidCallback? onDocuments,
}) => RegistrationWall(
  title: 'Зарегистрируйтесь, чтобы открыть профиль',
  description:
      'Профили людей видны только участникам ${BrandConfig.appName}. '
      'Регистрация займёт пару минут.',
  benefits: [
    for (final benefit in benefits) (icon: DsIcons.person, label: benefit),
  ],
  registerLabel: 'Зарегистрироваться',
  onRegister: onRegister ?? () {},
  signInLabel: 'Уже есть аккаунт? Войти',
  onSignIn: onSignIn ?? () {},
  documentsLabel: 'Документы и правила',
  onDocuments: onDocuments ?? () {},
);

void main() {
  usePackageAssets();
  final theme = DsTheme.light();

  testWidgets('illustration, centred header, benefits, actions, link', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final calls = <String>[];
    await pumpProduct(
      tester,
      _wall(
        onRegister: () => calls.add('register'),
        onSignIn: () => calls.add('signIn'),
        onDocuments: () => calls.add('documents'),
      ),
    );
    final illustration = tester.widget<DsIllustration>(
      find.byType(DsIllustration),
    );
    expect(illustration.art, StatusIllustration.celebrate);
    final title = tester.widget<Text>(
      find.text('Зарегистрируйтесь, чтобы открыть профиль'),
    );
    expect(title.textAlign, TextAlign.center);
    expect(title.style?.fontSize, theme.textTheme.headlineSmall?.fontSize);
    expect(
      tester.getSemantics(
        find.text('Зарегистрируйтесь, чтобы открыть профиль'),
      ),
      isSemantics(isHeader: true),
    );
    expect(find.byType(DsSettingsRow), findsNWidgets(3));
    expect(
      tester
          .widgetList<DsButton>(find.byType(DsButton))
          .map((button) => button.type),
      [DsButtonType.primary, DsButtonType.text],
    );
    await tester.tap(find.text('Зарегистрироваться'));
    await tester.tap(find.text('Уже есть аккаунт? Войти'));
    await tester.tap(find.text('Документы и правила'));
    expect(calls, ['register', 'signIn', 'documents']);
    handle.dispose();
  });

  testWidgets('no benefits, no link; unbounded 408', (tester) async {
    await pumpProduct(
      tester,
      RegistrationWall(
        title: 'Здесь будут уведомления',
        benefits: const [
          (icon: DsIcons.person, label: ''),
          (icon: DsIcons.person, label: '  '),
        ],
        registerLabel: 'Зарегистрироваться',
        onRegister: () {},
        signInLabel: 'Уже есть аккаунт? Войти',
        onSignIn: () {},
        documentsLabel: 'Документы и правила',
      ),
      width: null,
    );
    expect(find.byType(DsSettingsRow), findsNothing);
    expect(find.byType(DsLink), findsNothing);
    expect(
      tester.getSize(find.byType(RegistrationWall)).width,
      DsSize.productListWidth,
    );
  });

  testWidgets('320 × 2 Kazakh fits', (tester) async {
    await pumpProduct(
      tester,
      RegistrationWall(
        title: 'Профильді ашу үшін тіркеліңіз',
        description:
            'Адамдардың профильдері тек ${BrandConfig.appName} '
            'қатысушыларына көрінеді.',
        benefits: const [
          (
            icon: DsIcons.person,
            label: 'Ұйымдастырушылардың профильдері мен статистикасы',
          ),
        ],
        registerLabel: 'Тіркелу',
        onRegister: () {},
        signInLabel: 'Аккаунт бар ма? Кіру',
        onSignIn: () {},
        documentsLabel: 'Құжаттар мен ережелер',
        onDocuments: () {},
      ),
      width: 320,
      textScale: 2,
      locale: const Locale('kk'),
    );
    expect(tester.takeException(), isNull);
  });

  productGoldens('registration_wall', _wall);
}
