import 'package:client_preferences/src/common/data/models/consent_model/consent_model.dart';
import 'package:client_preferences/src/common/domain/entities/consent.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reads snake case keys and falls back to the defaults', () {
    final model = ConsentModel.fromJson(const {
      'code': 'diagnostics',
      'version': '2',
      'title': 'Diagnostics',
      'description': 'Crash reports',
      'granted': true,
    });

    expect(
      model.props,
      const Consent(
        code: 'diagnostics',
        version: '2',
        title: 'Diagnostics',
        description: 'Crash reports',
        granted: true,
      ).props,
    );
  });

  test('writes what it reads', () {
    final json = {
      'code': 'marketing',
      'version': '1',
      'title': 'News',
      'description': 'Offers',
      'granted': false,
      'withdrawable': false,
      'reset_for_new_text': true,
    };

    expect(ConsentModel.fromJson(json).toJson(), json);
  });
}
