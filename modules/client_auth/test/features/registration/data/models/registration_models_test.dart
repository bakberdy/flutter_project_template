import 'package:client_auth/src/features/registration/data/models/consent_document_model/consent_document_model.dart';
import 'package:client_auth/src/features/registration/data/models/consent_grant_model/consent_grant_model.dart';
import 'package:client_auth/src/features/registration/data/models/registration_result_model/registration_result_model.dart';
import 'package:client_auth/src/features/registration/domain/entities/consent_document.dart';
import 'package:flutter_test/flutter_test.dart';

/// Each model reads snake case keys and writes back what it read.
void main() {
  test('a consent document', () {
    const json = {
      'id': 'terms',
      'title': 'Terms',
      'version': '1.0',
      'is_required': true,
    };

    final consent = ConsentDocumentModel.fromJson(json);

    expect(
      consent.props,
      const ConsentDocument(
        id: 'terms',
        title: 'Terms',
        version: '1.0',
        isRequired: true,
      ).props,
    );
    expect(consent.toJson(), json);
  });

  test('a consent grant and a registration result', () {
    const grant = {'id': 'terms', 'version': '1.0'};
    const result = {
      'user_id': 'user-1',
      'tokens': {'access_token': 'a', 'refresh_token': 'r'},
    };

    expect(ConsentGrantModel.fromJson(grant).toJson(), grant);
    expect(RegistrationResultModel.fromJson(result).toJson(), result);
  });
}
