// The contracts this sample implements live in the module's src/.
// ignore_for_file: implementation_imports

import 'package:client_preferences/src/features/user_preferences/data/datasources/settings_data_source.dart';
import 'package:client_preferences/src/features/user_preferences/data/models/consent_model.dart';
import 'package:client_test_support/src/core/sample/sample_calls.dart';
import 'package:client_test_support/src/core/sample/sample_world.dart';
import 'package:core/core.dart';

/// Settings kept in memory, so the app runs without a server. An app replaces
/// it with its own [SettingsDataSource].
///
/// The sample asks for three consents: the terms (a condition of the account,
/// given and fixed) and two optional ones, off at first. A signed-in person
/// of the sample data (`SampleWorld`) has the consents they gave when they
/// registered; a change is kept until the app restarts. The switches are in
/// [calls]; the operations are named by the `...Op` constants.
class SampleSettingsDataSource implements SettingsDataSource {
  SampleSettingsDataSource(this._world);

  static const consentsOp = 'settings.consents';
  static const recordConsentOp = 'settings.recordConsent';
  static const updateLanguageOp = 'settings.updateInterfaceLanguage';

  static const termsCode = 'terms';
  static const diagnosticsCode = 'diagnostics';
  static const updatesCode = 'product_updates';

  /// Delays, holds and failures of the calls.
  final SampleCalls calls = SampleCalls();

  /// The interface language the last [updateInterfaceLanguage] stored.
  String? interfaceLanguage;

  final SampleWorld _world;

  /// Used while nobody is signed in.
  final Map<String, bool> _granted = {
    termsCode: true,
    diagnosticsCode: false,
    updatesCode: false,
  };

  /// The codes whose consent text changed since the user gave them.
  final Set<String> _reset = {};

  /// Every consent change that reached the sample, oldest first, as
  /// `code:granted`.
  final List<String> recorded = [];

  /// Puts the sample in a given state.
  void seed({
    bool diagnostics = false,
    bool productUpdates = false,
    bool productUpdatesResetForNewText = false,
  }) {
    _granted[diagnosticsCode] = diagnostics;
    _granted[updatesCode] = productUpdates;
    _reset
      ..clear()
      ..addAll([if (productUpdatesResetForNewText) updatesCode]);
  }

  @override
  Future<List<ConsentModel>> consents({required String languageCode}) async {
    await calls.enter(consentsOp);
    return [for (final code in _granted.keys) _consent(code, languageCode)];
  }

  @override
  Future<ConsentModel> recordConsent({
    required String code,
    required String version,
    required bool granted,
    required String languageCode,
  }) async {
    await calls.enter(recordConsentOp);
    final current = _consent(code, languageCode);
    if (!_granted.containsKey(code) || !current.withdrawable) {
      throw SampleCalls.backendError(
        statusCode: 422,
        errorCode: 'CONSENT_NOT_CHANGEABLE',
      );
    }
    if (version != current.version) {
      throw SampleCalls.backendError(
        statusCode: 409,
        errorCode: 'CONSENT_VERSION_MISMATCH',
      );
    }
    _setGranted(code, granted: granted);
    _reset.remove(code);
    recorded.add('$code:$granted');
    return _consent(code, languageCode);
  }

  @override
  Future<void> updateInterfaceLanguage(String? languageCode) async {
    await calls.enter(updateLanguageOp);
    interfaceLanguage = languageCode;
  }

  /// The consents of the world's codes behind one consent of this screen.
  static const _worldCodes = {
    termsCode: [SampleWorld.termsConsent, SampleWorld.privacyConsent],
    diagnosticsCode: [SampleWorld.diagnosticsConsent],
    updatesCode: [SampleWorld.updatesConsent],
  };

  bool _isGranted(String code) {
    final person = _world.current;
    if (person == null) return _granted[code] ?? false;
    final codes = _worldCodes[code] ?? const <String>[];
    return codes.isNotEmpty && codes.every(person.grantedConsents.contains);
  }

  void _setGranted(String code, {required bool granted}) {
    final person = _world.current;
    if (person == null) {
      _granted[code] = granted;
      return;
    }
    final codes = _worldCodes[code] ?? const <String>[];
    if (granted) {
      person.grantedConsents.addAll(codes);
    } else {
      person.grantedConsents.removeAll(codes);
    }
  }

  ConsentModel _consent(String code, String languageCode) {
    final text = _texts[code]?[_languageOf(languageCode)];
    return ConsentModel(
      code: code,
      version: code == updatesCode ? '1.1' : '1.0',
      title: text?.title ?? code,
      description: text?.description ?? '',
      granted: _isGranted(code),
      withdrawable: code != termsCode,
      resetForNewText: _reset.contains(code),
    );
  }

  static String _languageOf(String languageCode) =>
      const {'ru', 'kk', 'en'}.contains(languageCode) ? languageCode : 'en';

  static const _texts =
      <String, Map<String, ({String title, String description})>>{
        termsCode: {
          'en': (
            title: 'Terms and privacy',
            description:
                'Needed to have an account. You can read the documents.',
          ),
          'ru': (
            title: 'Условия и конфиденциальность',
            description: 'Нужно для учётной записи. Документы можно прочитать.',
          ),
          'kk': (
            title: 'Шарттар және құпиялылық',
            description: 'Тіркелгі үшін қажет. Құжаттарды оқуға болады.',
          ),
        },
        diagnosticsCode: {
          'en': (
            title: 'Diagnostics',
            description: 'Send anonymous reports that help to fix problems.',
          ),
          'ru': (
            title: 'Диагностика',
            description:
                'Отправлять анонимные отчёты, которые помогают '
                'исправлять ошибки.',
          ),
          'kk': (
            title: 'Диагностика',
            description:
                'Қателерді түзетуге көмектесетін анонимді есептерді жіберу.',
          ),
        },
        updatesCode: {
          'en': (
            title: 'News and offers',
            description: 'Messages about new features and offers from the app.',
          ),
          'ru': (
            title: 'Новости и предложения',
            description:
                'Сообщения о новых возможностях и предложениях приложения.',
          ),
          'kk': (
            title: 'Жаңалықтар мен ұсыныстар',
            description:
                'Қолданбаның жаңа мүмкіндіктері мен ұсыныстары туралы '
                'хабарлар.',
          ),
        },
      };
}
