import 'dart:async';

import 'package:client_preferences/src/features/legal_documents/domain/analytics/legal_documents_events.dart';
import 'package:client_preferences/src/features/legal_documents/domain/entities/legal_document_summary.dart';
import 'package:client_preferences/src/features/legal_documents/domain/entities/legal_documents_list.dart';
import 'package:client_preferences/src/features/legal_documents/domain/repositories/legal_documents_repository.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// Loads every legal document in force in the given interface language
/// (BRQ-14 S2, AC5), the main documents first.
@lazySingleton
class LoadLegalDocumentsUseCase extends UseCase<LegalDocumentsList, String> {
  LoadLegalDocumentsUseCase(this._repository);

  final LegalDocumentsRepository _repository;

  static const _order = [
    'terms_of_service',
    'privacy_policy',
    'personal_data_consent',
    'community_rules',
    'organizer_terms',
    'moderation_policy',
    'consent_c2_location',
    'consent_c5_marketing',
  ];

  @override
  FutureEither<LegalDocumentsList> call(String languageCode) async {
    final result = await _repository.list(languageCode: languageCode);
    result.fold(
      (failure) => unawaited(
        Analytics.track(LegalDocumentsUseCaseEvent.failure('list', failure)),
      ),
      (_) {},
    );
    return result.map(
      (list) => LegalDocumentsList(
        documents: [...list.documents]
          ..sort((a, b) => _rank(a).compareTo(_rank(b))),
        isSaved: list.isSaved,
      ),
    );
  }

  /// A type this version of the app does not know goes last.
  static int _rank(LegalDocumentSummary document) {
    final index = _order.indexOf(document.documentType);
    return index < 0 ? _order.length : index;
  }
}
