import 'package:client_preferences/src/features/legal_documents/data/models/legal_document_model/legal_document_model.dart';
import 'package:client_preferences/src/features/legal_documents/data/models/legal_document_summary_model/legal_document_summary_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a document writes what it reads', () {
    final json = {
      'code': 'terms',
      'version': '3',
      'title': 'Terms',
      'summary': 'Short',
      'body': '# Terms',
      'effective_at': '2026-01-01T00:00:00.000Z',
    };

    final model = LegalDocumentModel.fromJson(json);

    expect(model.effectiveAt, DateTime.utc(2026));
    expect(model.toJson(), json);
  });

  test('a summary writes what it reads', () {
    final json = {
      'code': 'privacy',
      'version': '1',
      'title': 'Privacy',
      'effective_at': '2026-02-01T00:00:00.000Z',
    };

    expect(LegalDocumentSummaryModel.fromJson(json).toJson(), json);
  });
}
