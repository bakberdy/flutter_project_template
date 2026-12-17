// Every message of the module that names the app through the {appName}
// placeholder, rendered in en, ru and kk with the name from BrandConfig. The
// expected texts are the ones the founder confirmed; the name is whatever the
// brand file passed to the run holds.
import 'package:brand/brand_config.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/auth_ui_support.dart';
import '../support/registration_ui_support.dart';

/// `registrationConsentsHeadline`, as confirmed.
const _consentsHeadline = _Texts(
  en: 'Welcome to ${BrandConfig.appName}',
  ru: 'Добро пожаловать в приложение ${BrandConfig.appName}',
  kk: '${BrandConfig.appName} қолданбасына қош келдіңіз',
);

/// `registrationC5Label`, as confirmed.
const _c5Label = _Texts(
  en:
      'I agree to receive news and offers from '
      '${BrandConfig.appName}',
  ru:
      'Хочу получать новости и предложения от приложения '
      '${BrandConfig.appName}',
  kk:
      '${BrandConfig.appName} қолданбасынан жаңалықтар мен ұсыныстар '
      'алуға келісемін',
);

/// `registrationTermsSummary`, as confirmed.
const _termsSummary = _Texts(
  en:
      'The Terms of Service set out how the app works: who may use it, '
      'how events are published and joined, what content is not '
      'allowed and what happens when the '
      'rules are broken. ${BrandConfig.appName} does not organize '
      'events; the organizer of each event is responsible for it.',
  ru:
      'Пользовательское соглашение описывает, как работает '
      'приложение: кто может им пользоваться, как '
      'публикуются события и как к ним присоединиться, какой контент '
      'запрещён и что происходит при нарушении правил. '
      '${BrandConfig.appName} не организует события: за каждое '
      'событие отвечает его организатор.',
  kk:
      'Пайдаланушы келісімі қолданбаның қалай жұмыс істейтінін '
      'сипаттайды: оны кім пайдалана алады, '
      'іс-шаралар қалай жарияланады және оларға қалай қосылуға '
      'болады, қандай контентке тыйым салынған және ережелер бұзылса '
      'не болады. ${BrandConfig.appName} іс-шараларды '
      'ұйымдастырмайды: әр іс-шара үшін оның ұйымдастырушысы жауап '
      'береді.',
);

/// `registrationPrivacySummary`, as confirmed.
const _privacySummary = _Texts(
  en:
      'The Privacy Policy explains which personal data '
      '${BrandConfig.appName} processes (your phone number and name), '
      'why it is needed, how long it is kept and how you can download '
      'or delete it. Your phone number is never shown to other '
      'people. '
      'Product analytics is anonymous.',
  ru:
      'Политика конфиденциальности объясняет, какие персональные '
      'данные обрабатывает ${BrandConfig.appName} (номер телефона и '
      'имя), зачем они нужны, сколько хранятся и как их выгрузить '
      'или удалить. Номер телефона никогда не показывается другим '
      'людям. '
      'Продуктовая аналитика анонимна.',
  kk:
      'Құпиялылық саясаты ${BrandConfig.appName} қандай дербес '
      'деректерді өңдейтінін (телефон нөмірі және аты), олар не үшін '
      'қажет екенін, қанша уақыт сақталатынын және оларды қалай жүктеп '
      'алуға немесе жоюға болатынын түсіндіреді. Телефон нөмірі басқа '
      'адамдарға ешқашан көрсетілмейді. Өнім аналитикасы анонимді.',
);

/// `registrationPersonalDataSummary`, as confirmed.
const _personalDataSummary = _Texts(
  en:
      'By giving this consent you allow ${BrandConfig.appName} to '
      'process your phone number and name to create and run your '
      'account. You can withdraw it by deleting your account.',
  ru:
      'Давая это согласие, вы разрешаете приложению '
      '${BrandConfig.appName} обрабатывать номер телефона и имя, '
      'чтобы создать и вести ваш аккаунт. '
      'Отозвать согласие можно, удалив аккаунт.',
  kk:
      'Осы келісімді бере отырып, сіз аккаунтыңызды ашу және жүргізу '
      'үшін ${BrandConfig.appName} қолданбасына телефон нөміріңізді '
      'және атыңызды өңдеуге рұқсат бересіз. Аккаунтты жою арқылы келісімді '
      'қайтарып алуға болады.',
);

/// `registrationMarketingSummary`, as confirmed.
const _marketingSummary = _Texts(
  en:
      'With this consent ${BrandConfig.appName} may send you news '
      'about the app and offers. It is optional, does not affect your '
      'account and can be withdrawn at any time.',
  ru:
      'С этим согласием ${BrandConfig.appName} может присылать вам '
      'новости о приложении и предложения. Оно необязательно, не '
      'влияет на аккаунт и отзывается в любой момент.',
  kk:
      'Осы келісіммен ${BrandConfig.appName} сізге қолданба '
      'жаңалықтары мен ұсыныстарын жібере алады. Ол міндетті емес, '
      'аккаунтқа әсер етпейді және кез келген уақытта қайтарып '
      'алынады.',
);

/// A text in the three interface languages.
class _Texts {
  const _Texts({required this.en, required this.ru, required this.kk});

  final String en;
  final String ru;
  final String kk;

  String of(String code) => switch (code) {
    'en' => en,
    'ru' => ru,
    _ => kk,
  };
}

const _locales = [Locale('en'), Locale('ru'), Locale('kk')];

void main() {
  /// Taps the document link and expects its local summary, shown because the
  /// text of the document cannot be loaded.
  Future<void> expectSummary(
    WidgetTester tester,
    String link,
    String summary,
  ) async {
    FakeCallControl.instance.failNextOffline(
      FakeLegalDocumentTextRemoteDataSource.listCurrentOp,
    );
    await tapAndSettle(tester, find.widgetWithText(DsLink, link));
    expect(find.text(summary), findsOneWidget);
  }

  test('the brand file is passed to the run', () {
    expect(BrandConfig.appName, isNotEmpty);
  });

  group('registration, step 1', () {
    for (final locale in _locales) {
      final code = locale.languageCode;

      testWidgets('the headline and the marketing consent name the app '
          '($code)', (tester) async {
        await openRegistration(tester, locale: locale);
        expect(find.text(_consentsHeadline.of(code)), findsOneWidget);
        expect(find.text(_c5Label.of(code)), findsOneWidget);
      });

      testWidgets('the Terms summary names the app ($code)', (tester) async {
        await openRegistration(tester, locale: locale);
        final l10n = await l10nOf(locale);
        await expectSummary(
          tester,
          l10n.registrationTermsLink,
          _termsSummary.of(code),
        );
      });

      testWidgets('the Privacy summary names the app ($code)', (tester) async {
        await openRegistration(tester, locale: locale);
        final l10n = await l10nOf(locale);
        await expectSummary(
          tester,
          l10n.registrationPrivacyLink,
          _privacySummary.of(code),
        );
      });

      testWidgets('the personal data summary names the app ($code)', (
        tester,
      ) async {
        await openRegistration(tester, locale: locale);
        final l10n = await l10nOf(locale);
        await expectSummary(
          tester,
          l10n.registrationPersonalDataLink,
          _personalDataSummary.of(code),
        );
      });

      testWidgets('the marketing summary names the app ($code)', (
        tester,
      ) async {
        await openRegistration(tester, locale: locale);
        final l10n = await l10nOf(locale);
        await expectSummary(
          tester,
          l10n.registrationMarketingLink,
          _marketingSummary.of(code),
        );
      });
    }
  });
}
