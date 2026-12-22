import 'package:client_notifications/src/common/data/datasources/firebase_push_setup_data_source.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('without the Firebase defines there is no project', () {
    // Tests run without FIREBASE_*, as a build whose project is not set up.
    expect(FirebasePushSetupDataSourceImpl.optionsFromEnv(), isNull);
  });

  test('without a project Firebase does not start', () async {
    expect(await FirebasePushSetupDataSourceImpl(null).start(), isFalse);
  });
}
