// Test fakes implement contracts that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:client_auth/src/common/data/datasources/legal_document_text_remote_data_source.dart';
import 'package:client_test_support/src/testing/client_api_error.dart';
import 'package:client_test_support/src/testing/fake_call_control.dart';
import 'package:core/core.dart';

/// `GET /v1/legal-documents` (one type) and `GET /v1/legal-documents/{id}`:
/// the text a legal-document link opens in its sheet (BRQ-01 S5.1, S6.1).
/// Every type has a title, a summary and a body that name the type and the
/// language, so a test can tell which document opened.
class FakeLegalDocumentTextRemoteDataSource
    implements LegalDocumentTextRemoteDataSource {
  /// The operations a test holds, counts or fails with `FakeCallControl`.
  static const listCurrentOp = 'legal_document_text.list_current';
  static const getOp = 'legal_document_text.get';

  /// The types asked for, oldest first.
  final List<String> askedTypes = [];

  /// The title of [type] in [languageCode], as served.
  static String titleOf(String type, String languageCode) =>
      'Document $type ($languageCode)';

  /// The summary of [type] in [languageCode], as served.
  static String summaryOf(String type, String languageCode) =>
      'Summary of $type ($languageCode)';

  /// The body of [type] in [languageCode], as served.
  static String bodyOf(String type, String languageCode) =>
      'Full text of $type ($languageCode)';

  @override
  Future<DataMap> listCurrent({
    required String type,
    required String languageCode,
  }) async {
    await FakeCallControl.instance.enter(listCurrentOp);
    askedTypes.add(type);
    return {
      'items': [
        {'document_id': '$type|$languageCode'},
      ],
    };
  }

  @override
  Future<DataMap> get({
    required String documentId,
    required String languageCode,
  }) async {
    await FakeCallControl.instance.enter(getOp);
    final parts = documentId.split('|');
    if (parts.length != 2) {
      throw fakeClientApiError(
        path: '/v1/legal-documents/$documentId',
        statusCode: 404,
        errorCode: 'LEGAL_DOCUMENT_NOT_FOUND',
      );
    }
    return {
      'title': titleOf(parts.first, languageCode),
      'summary': summaryOf(parts.first, languageCode),
      'body': bodyOf(parts.first, languageCode),
    };
  }
}
