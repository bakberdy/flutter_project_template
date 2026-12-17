// Every message of the module that names the app through the {appName}
// placeholder, rendered in en, ru and kk with the name from BrandConfig (step 7
// of the brand-free plan, D35). The expected texts are the ones the founder
// confirmed; the name is whatever the brand file passed to the run holds.
import 'dart:async';

import 'package:brand/brand_config.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../support/auth_ui_support.dart';
import '../support/registration_ui_support.dart';

/// `registrationConsentsHeadline`, as confirmed (D35).
const _consentsHeadline = _Texts(
  en: 'Welcome to ${BrandConfig.appName}',
  ru: 'Добро пожаловать в приложение ${BrandConfig.appName}',
  kk: '${BrandConfig.appName} қолданбасына қош келдіңіз',
);

/// `registrationC5Label`, as confirmed (D35).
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

/// `registrationTermsSummary`, as confirmed (D35).
const _termsSummary = _Texts(
  en:
      'The Terms of Service set out how the app works: who may use it '
      '(people aged 18 and over), how events are published and '
      'joined, what content is not allowed and what happens when the '
      'rules are broken. ${BrandConfig.appName} does not organize '
      'events; the organizer of each event is responsible for it.',
  ru:
      'Пользовательское соглашение описывает, как работает '
      'приложение: кто может им пользоваться (люди от 18 лет), как '
      'публикуются события и как к ним присоединиться, какой контент '
      'запрещён и что происходит при нарушении правил. '
      '${BrandConfig.appName} не организует события: за каждое '
      'событие отвечает его организатор.',
  kk:
      'Пайдаланушы келісімі қолданбаның қалай жұмыс істейтінін '
      'сипаттайды: оны кім пайдалана алады (18 жастан асқандар), '
      'іс-шаралар қалай жарияланады және оларға қалай қосылуға '
      'болады, қандай контентке тыйым салынған және ережелер бұзылса '
      'не болады. ${BrandConfig.appName} іс-шараларды '
      'ұйымдастырмайды: әр іс-шара үшін оның ұйымдастырушысы жауап '
      'береді.',
);

/// `registrationPrivacySummary`, as confirmed (D35).
const _privacySummary = _Texts(
  en:
      'The Privacy Policy explains which personal data '
      '${BrandConfig.appName} processes (your phone number, name, '
      'date of birth, city and interests), why it is needed, how long '
      'it is kept and how you can download or delete it. Your date of '
      'birth and phone number are never shown to other people. '
      'Product analytics is anonymous.',
  ru:
      'Политика конфиденциальности объясняет, какие персональные '
      'данные обрабатывает ${BrandConfig.appName} (номер телефона, '
      'имя, дата рождения, город и интересы), зачем они нужны, '
      'сколько хранятся и как их выгрузить или удалить. Дата рождения '
      'и номер телефона никогда не показываются другим людям. '
      'Продуктовая аналитика анонимна.',
  kk:
      'Құпиялылық саясаты ${BrandConfig.appName} қандай дербес '
      'деректерді өңдейтінін (телефон нөмірі, аты, туған күні, қаласы '
      'және қызығушылықтары), олар не үшін қажет екенін, қанша уақыт '
      'сақталатынын және оларды қалай жүктеп алуға немесе жоюға '
      'болатынын түсіндіреді. Туған күн мен телефон нөмірі басқа '
      'адамдарға ешқашан көрсетілмейді. Өнім аналитикасы анонимді.',
);

/// `registrationPersonalDataSummary`, as confirmed (D35).
const _personalDataSummary = _Texts(
  en:
      'By giving this consent you allow ${BrandConfig.appName} to '
      'process your phone number, name, date of birth, city and '
      'interests to create and run your account. You can withdraw it '
      'by deleting your account.',
  ru:
      'Давая это согласие, вы разрешаете приложению '
      '${BrandConfig.appName} обрабатывать номер телефона, имя, дату '
      'рождения, город и интересы, чтобы создать и вести ваш аккаунт. '
      'Отозвать согласие можно, удалив аккаунт.',
  kk:
      'Осы келісімді бере отырып, сіз аккаунтыңызды ашу және жүргізу '
      'үшін ${BrandConfig.appName} қолданбасына телефон нөміріңізді, '
      'атыңызды, туған күніңізді, қалаңызды және қызығушылықтарыңызды '
      'өңдеуге рұқсат бересіз. Аккаунтты жою арқылы келісімді '
      'қайтарып алуға болады.',
);

/// `registrationMarketingSummary`, as confirmed (D35).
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

/// `riskAckBody`, as confirmed (D35).
const _riskBody = _Texts(
  en:
      '${BrandConfig.appName} does not organize or vet events and '
      'gives no guarantee about what happens at them. You take part '
      'at your own risk. The Organizer is responsible for the event.',
  ru:
      '${BrandConfig.appName} не организует события, не оценивает их '
      'и не даёт гарантий относительно того, что на них происходит. '
      'Вы участвуете на свой страх и риск. За событие отвечает '
      'Организатор.',
  kk:
      '${BrandConfig.appName} іс-шараларды ұйымдастырмайды, '
      'бағаламайды және онда болатын жағдайларға кепілдік бермейді. '
      'Сіз өз тәуекеліңізбен қатысасыз. Іс-шара үшін Ұйымдастырушы '
      'жауап береді.',
);

/// `riskAckOrganizerBody`, as confirmed (D35).
const _riskOrganizerBody = _Texts(
  en:
      '${BrandConfig.appName} does not organize events. '
      '${BrandConfig.appName} may review a public event before it '
      'appears in the feed, and always does for an event for two '
      'people or with a gender restriction; it may also hide or '
      'remove an event that breaks the rules. A review gives no '
      'guarantee about the event, the venue or the people who come. '
      'As the Organizer you are responsible for your event and you '
      'accept the Organizer Terms.',
  ru:
      '${BrandConfig.appName} не организует события. '
      '${BrandConfig.appName} может рассмотреть публичное событие до '
      'его появления в ленте, а событие на двоих или с ограничением '
      'по полу рассматривает всегда; ${BrandConfig.appName} также '
      'может скрыть или удалить событие, нарушающее правила. '
      'Рассмотрение не даёт никаких гарантий относительно события, '
      'места и людей, которые придут. Как Организатор вы отвечаете за '
      'своё событие и принимаете Условия для организаторов.',
  kk:
      '${BrandConfig.appName} іс-шараларды ұйымдастырмайды. '
      '${BrandConfig.appName} жария іс-шараны лентада көрінбес бұрын '
      'қарай алады, ал екі адамға арналған немесе жынысы бойынша '
      'шектелген іс-шараны әрдайым қарайды; сондай-ақ ережелерді '
      'бұзатын іс-шараны жасыруы немесе жоюы мүмкін. Қарау іс-шараға, '
      'орынға және келетін адамдарға ешқандай кепілдік бермейді. '
      'Ұйымдастырушы ретінде сіз өз іс-шараңыз үшін жауап бересіз '
      'және Ұйымдастырушы шарттарын қабылдайсыз.',
);

/// `riskAckOrganizerTermsSummary`, as confirmed (D35).
const _organizerTermsSummary = _Texts(
  en:
      'The Organizer Terms describe what an Organizer is responsible '
      'for: the accuracy of the event description, the place and the '
      'people who attend, and following the Community Rules. '
      '${BrandConfig.appName} does not organize or guarantee events.',
  ru:
      'Условия для организаторов описывают, за что отвечает '
      'Организатор: достоверность описания события, место и людей, '
      'которые приходят, и соблюдение Правил сообщества. '
      '${BrandConfig.appName} не организует события и не даёт '
      'гарантий.',
  kk:
      'Ұйымдастырушы шарттары Ұйымдастырушының нені жауап беретінін '
      'сипаттайды: іс-шара сипаттамасының дұрыстығы, орын және '
      'келетін адамдар, Қауымдастық ережелерін сақтау. '
      '${BrandConfig.appName} іс-шараларды ұйымдастырмайды және '
      'кепілдік бермейді.',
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

const _unacknowledged = ClientViewer.signedIn(
  participantRiskAcknowledged: false,
  organizerRiskAcknowledged: false,
);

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

  group('risk acknowledgment', () {
    Future<void> open(
      WidgetTester tester,
      AcknowledgmentKind kind,
      Locale locale,
    ) async {
      await createAuthEnvironment(viewer: _unacknowledged);
      final shell = await pumpClientRoutes(
        tester,
        routes: authUiRoutes,
        path: hostPath,
        locale: locale,
      );
      unawaited(
        shell.root.pushPath<Object?>(
          ClientAuthPaths.riskAcknowledgmentFor(kind.name),
        ),
      );
      await settleClient(tester);
    }

    for (final locale in _locales) {
      final code = locale.languageCode;

      testWidgets('the participant body and Terms summary name the app '
          '($code)', (tester) async {
        await open(tester, AcknowledgmentKind.participant, locale);
        final l10n = await l10nOf(locale);
        expect(find.text(_riskBody.of(code)), findsOneWidget);
        await expectSummary(
          tester,
          l10n.registrationTermsLink,
          _termsSummary.of(code),
        );
      });

      testWidgets('the organizer body and Organizer Terms summary name the '
          'app ($code)', (tester) async {
        await open(tester, AcknowledgmentKind.organizer, locale);
        final l10n = await l10nOf(locale);
        expect(find.text(_riskOrganizerBody.of(code)), findsOneWidget);
        await expectSummary(
          tester,
          l10n.riskAckOrganizerTermsLink,
          _organizerTermsSummary.of(code),
        );
      });
    }
  });
}
