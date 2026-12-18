import 'package:client_notifications/src/features/push/data/datasources/sample_push_token_data_source.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a registered token is kept, replaced and deleted', () async {
    final source = SamplePushTokenDataSource();
    await source.register(
      token: 'a',
      platform: 'ios',
      language: 'en',
      permission: 'granted',
    );
    await source.register(
      token: 'b',
      platform: 'ios',
      language: 'kk',
      permission: 'denied',
    );
    expect(source.token, 'b');
    expect(source.language, 'kk');
    expect(source.permission, 'denied');
    await source.delete();
    expect(source.token, isNull);
  });

  test('a failed call throws what the repository maps', () async {
    final source = SamplePushTokenDataSource();
    source.calls.failNextOffline(SamplePushTokenDataSource.registerOp);
    await expectLater(
      source.register(
        token: 'a',
        platform: 'ios',
        language: 'en',
        permission: 'granted',
      ),
      throwsA(isA<ApiException>()),
    );
    expect(source.token, isNull);
  });
}
