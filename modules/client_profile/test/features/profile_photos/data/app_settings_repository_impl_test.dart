import 'package:client_profile/src/features/profile_photos/data/datasources/app_settings_data_source.dart';
import 'package:client_profile/src/features/profile_photos/data/repositories/app_settings_repository_impl.dart';
import 'package:client_profile/src/features/profile_photos/domain/failures/app_settings_not_opened_failure.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockSource extends Mock implements AppSettingsDataSource {}

void main() {
  test('settings that do not open are their own failure', () async {
    final source = _MockSource();
    when(source.open).thenThrow(StateError('no settings'));

    final result = await AppSettingsRepositoryImpl(source).open();

    expect(
      result.swap().toOption().toNullable(),
      isA<AppSettingsNotOpenedFailure>(),
    );
  });
}
