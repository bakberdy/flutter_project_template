import 'package:client_notifications/src/features/notification_settings/data/datasources/notification_settings_data_source.dart';
import 'package:client_notifications/src/features/notification_settings/data/repositories/notification_settings_repository_impl.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockSource extends Mock implements NotificationSettingsDataSource {}

void main() {
  test('an answer that cannot be read is a failure, not a crash', () async {
    final source = _MockSource();
    when(source.settings).thenAnswer((_) async => throw TypeError());

    final result = await NotificationSettingsRepositoryImpl(source).load();

    expect(
      result.swap().toOption().toNullable(),
      isA<InvalidResponseFailure>(),
    );
  });
}
