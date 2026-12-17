// Test fakes implement contracts that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:client_preferences/src/features/legal_documents/data/datasources/published_legal_documents_remote_data_source.dart';
import 'package:client_test_support/src/testing/client_api_error.dart';
import 'package:client_test_support/src/testing/fake_call_control.dart';
import 'package:core/core.dart';

/// `GET /v1/legal-documents` and `GET /v1/legal-documents/{id}` as the
/// documents screens read them (BRQ-14 S2, A3, AC5): all eight types in kk,
/// ru and en, at version 1.0 in force since 2026-12-01 in Almaty, without a
/// session.
///
/// Titles and texts name the type, the version and the language, so a test can
/// tell which document opened. [announce] adds the next version of a type;
/// [publish] puts a new version in force.
class FakePublishedLegalDocumentsRemoteDataSource
    implements PublishedLegalDocumentsRemoteDataSource {
  /// The operations a test holds, counts or fails with `FakeCallControl`.
  static const listCurrentOp = 'published_legal_documents.list_current';
  static const getOp = 'published_legal_documents.get';

  /// The document types of the contract, in the server's order.
  static const types = [
    'terms_of_service',
    'privacy_policy',
    'personal_data_consent',
    'organizer_terms',
    'moderation_policy',
    'consent_c5_marketing',
    'consent_c2_location',
    'community_rules',
  ];

  static const _languages = ['kk', 'ru', 'en'];

  /// Midnight of 1 December 2026 in Almaty.
  static final defaultEffectiveAt = DateTime.utc(2026, 11, 30, 19);

  final Map<String, String> _versions = {for (final type in types) type: '1.0'};
  final Map<String, ({String version, DateTime effectiveAt})> _announced = {};

  /// Full text by document type; the default names the document.
  final Map<String, String> bodies = {};

  /// No document is published yet.
  bool empty = false;

  static String titleOf(String type, String languageCode) =>
      'Document $type ($languageCode)';

  static String summaryOf(String type, String version, String languageCode) =>
      'Summary of $type $version ($languageCode)';

  static String bodyOf(String type, String version, String languageCode) =>
      'Full text of $type $version ($languageCode)';

  static String idOf(String type, String version, String languageCode) =>
      '$type|$version|$languageCode';

  void announce(
    String type, {
    required String version,
    required DateTime effectiveAt,
  }) => _announced[type] = (version: version, effectiveAt: effectiveAt);

  void publish(String type, {required String version}) =>
      _versions[type] = version;

  @override
  Future<DataMap> listCurrent({required String languageCode}) async {
    await FakeCallControl.instance.enter(listCurrentOp);
    return {
      'items': [
        if (!empty)
          for (final MapEntry(key: type, value: version) in _versions.entries)
            {
              'document_id': idOf(type, version, languageCode),
              'document_type': type,
              'language': languageCode,
              'version': version,
              'status': 'effective',
              'title': titleOf(type, languageCode),
              'effective_at': defaultEffectiveAt.toIso8601String(),
              'is_authoritative': languageCode != 'en',
              'upcoming': _upcoming(type, languageCode),
            },
      ],
    };
  }

  DataMap? _upcoming(String type, String languageCode) {
    final next = _announced[type];
    if (next == null) return null;
    return {
      'document_id': idOf(type, next.version, languageCode),
      'version': next.version,
      'announced_at': defaultEffectiveAt.toIso8601String(),
      'effective_at': next.effectiveAt.toIso8601String(),
      'requires_reconsent': false,
    };
  }

  @override
  Future<DataMap> get({
    required String documentId,
    required String languageCode,
  }) async {
    await FakeCallControl.instance.enter(getOp);
    final parts = documentId.split('|');
    if (parts.length != 3 || !types.contains(parts.first)) {
      throw fakeClientApiError(
        path: '/v1/legal-documents/$documentId',
        statusCode: 404,
        errorCode: 'LEGAL_DOCUMENT_NOT_FOUND',
      );
    }
    final [type, version, language] = parts;
    final next = _announced[type];
    final announcedFor = next?.version == version ? next?.effectiveAt : null;
    return {
      'document_id': documentId,
      'document_type': type,
      'language': language,
      'version': version,
      'status': announcedFor == null ? 'effective' : 'announced',
      'title': titleOf(type, language),
      'summary': summaryOf(type, version, language),
      'body': bodies[type] ?? bodyOf(type, version, language),
      'effective_at': (announcedFor ?? defaultEffectiveAt).toIso8601String(),
      'translations': [
        for (final other in _languages)
          if (other != language)
            {
              'language': other,
              'document_id': idOf(type, version, other),
              'is_authoritative': other != 'en',
            },
      ],
    };
  }
}
