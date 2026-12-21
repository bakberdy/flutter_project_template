// The contracts this sample implements live in the module's src/.
// ignore_for_file: implementation_imports

import 'package:client_preferences/src/features/legal_documents/data/datasources/legal_documents_data_source.dart';
import 'package:client_preferences/src/features/legal_documents/data/models/legal_document_model/legal_document_model.dart';
import 'package:client_preferences/src/features/legal_documents/data/models/legal_document_summary_model/legal_document_summary_model.dart';
import 'package:client_test_support/src/core/sample/sample_calls.dart';

/// Two short placeholder documents in ru, kk and en, so the app runs without
/// a server. An app replaces it with its own [LegalDocumentsDataSource].
///
/// The texts say that they are placeholders. The switches are in [calls]; the
/// operations are named by the `...Op` constants.
class SampleDocumentsDataSource implements LegalDocumentsDataSource {
  static const listOp = 'legal_documents.list';
  static const getOp = 'legal_documents.get';

  static const termsCode = 'terms';
  static const privacyCode = 'privacy';

  /// The moment the sample documents took effect.
  static final effectiveAt = DateTime.utc(2026);

  /// Delays, holds and failures of the calls.
  final SampleCalls calls = SampleCalls();

  /// No document is published.
  bool empty = false;

  @override
  Future<List<LegalDocumentSummaryModel>> list({
    required String languageCode,
  }) async {
    await calls.enter(listOp);
    if (empty) return const [];
    final language = _languageOf(languageCode);
    return [
      for (final MapEntry(key: code, value: byLanguage) in _texts.entries)
        if (byLanguage[language] case final text?)
          LegalDocumentSummaryModel(
            code: code,
            version: _version,
            title: text.title,
            effectiveAt: effectiveAt,
          ),
    ];
  }

  @override
  Future<LegalDocumentModel> get({
    required String code,
    required String languageCode,
  }) async {
    await calls.enter(getOp);
    final text = _texts[code]?[_languageOf(languageCode)];
    if (empty || text == null) {
      throw SampleCalls.backendError(
        statusCode: 404,
        errorCode: 'DOCUMENT_NOT_FOUND',
      );
    }
    return LegalDocumentModel(
      code: code,
      version: _version,
      title: text.title,
      summary: text.summary,
      body: text.body,
      effectiveAt: effectiveAt,
    );
  }

  static const _version = '1.0';

  static String _languageOf(String languageCode) =>
      const {'ru', 'kk', 'en'}.contains(languageCode) ? languageCode : 'en';

  static const _texts =
      <String, Map<String, ({String title, String summary, String body})>>{
        termsCode: {
          'en': (
            title: 'Terms of use',
            summary:
                'This is a placeholder document. Replace it with your terms.',
            body:
                '# Terms of use\n\n'
                'This text is a placeholder. It stands where the terms of use '
                'of your app go.\n\n'
                '## What to put here\n\n'
                '- who may use the app;\n'
                '- what the user may and may not do;\n'
                '- how an account can be closed.\n',
          ),
          'ru': (
            title: 'Условия использования',
            summary: 'Это документ-заглушка. Замените его своими условиями.',
            body:
                '# Условия использования\n\n'
                'Этот текст — заглушка. Он стоит на месте условий '
                'использования вашего приложения.\n\n'
                '## Что здесь написать\n\n'
                '- кто может пользоваться приложением;\n'
                '- что пользователю можно и нельзя;\n'
                '- как закрыть учётную запись.\n',
          ),
          'kk': (
            title: 'Пайдалану шарттары',
            summary: 'Бұл — үлгі құжат. Оны өз шарттарыңызбен ауыстырыңыз.',
            body:
                '# Пайдалану шарттары\n\n'
                'Бұл мәтін — үлгі. Ол қолданбаңыздың пайдалану шарттары '
                'тұратын орында тұр.\n\n'
                '## Мұнда не жазу керек\n\n'
                '- қолданбаны кім пайдалана алады;\n'
                '- пайдаланушыға не мүмкін, не мүмкін емес;\n'
                '- тіркелгіні қалай жабуға болады.\n',
          ),
        },
        privacyCode: {
          'en': (
            title: 'Privacy policy',
            summary:
                'This is a placeholder document. Replace it with your policy.',
            body:
                '# Privacy policy\n\n'
                'This text is a placeholder. It stands where the privacy '
                'policy of your app goes.\n\n'
                '## What to put here\n\n'
                '- which data the app collects and why;\n'
                '- how long the data is kept;\n'
                '- how a user asks for a copy or for deletion.\n',
          ),
          'ru': (
            title: 'Политика конфиденциальности',
            summary: 'Это документ-заглушка. Замените его своей политикой.',
            body:
                '# Политика конфиденциальности\n\n'
                'Этот текст — заглушка. Он стоит на месте политики '
                'конфиденциальности вашего приложения.\n\n'
                '## Что здесь написать\n\n'
                '- какие данные собирает приложение и зачем;\n'
                '- как долго данные хранятся;\n'
                '- как попросить копию данных или их удаление.\n',
          ),
          'kk': (
            title: 'Құпиялылық саясаты',
            summary: 'Бұл — үлгі құжат. Оны өз саясатыңызбен ауыстырыңыз.',
            body:
                '# Құпиялылық саясаты\n\n'
                'Бұл мәтін — үлгі. Ол қолданбаңыздың құпиялылық саясаты '
                'тұратын орында тұр.\n\n'
                '## Мұнда не жазу керек\n\n'
                '- қолданба қандай деректерді және не үшін жинайды;\n'
                '- деректер қанша уақыт сақталады;\n'
                '- деректердің көшірмесін немесе жоюды қалай сұрауға болады.\n',
          ),
        },
      };
}
