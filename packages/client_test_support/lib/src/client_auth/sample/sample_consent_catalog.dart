import 'package:client_test_support/src/core/sample/sample_world.dart';
import 'package:core/core.dart';

/// One consent of the sample data, with its title in every language.
class SampleConsent {
  const SampleConsent({
    required this.id,
    required this.isRequired,
    required this.titles,
  });

  final String id;
  final bool isRequired;

  /// By language code: `en`, `ru` and `kk`.
  final Map<String, String> titles;
}

/// The consents the sample data sources agree on: the registration asks for
/// them and the document links open their texts. By default the Terms of
/// Service and the Privacy Policy are required and the news consent is
/// optional. Replace [consents] to play an app with other consents, or none.
class SampleConsentCatalog {
  static const terms = SampleWorld.termsConsent;
  static const privacy = SampleWorld.privacyConsent;
  static const news = SampleWorld.updatesConsent;

  /// The version every consent document has; a registration that sends
  /// another one is refused (`DOCUMENT_VERSION_NOT_CURRENT`).
  String currentVersion = '1.0';

  List<SampleConsent> consents = const [
    SampleConsent(
      id: terms,
      isRequired: true,
      titles: {
        'en': 'Terms of Service',
        'ru': 'Условия использования',
        'kk': 'Қолдану шарттары',
      },
    ),
    SampleConsent(
      id: privacy,
      isRequired: true,
      titles: {
        'en': 'Privacy Policy',
        'ru': 'Политика конфиденциальности',
        'kk': 'Құпиялылық саясаты',
      },
    ),
    SampleConsent(
      id: news,
      isRequired: false,
      titles: {
        'en': 'News and offers',
        'ru': 'Новости и предложения',
        'kk': 'Жаңалықтар мен ұсыныстар',
      },
    ),
  ];
}
