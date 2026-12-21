import 'package:client_profile/src/features/sessions/data/datasources/sessions_remote_data_source.dart';
import 'package:client_profile/src/features/sessions/data/models/device_session_model/device_session_model.dart';
import 'package:client_profile/src/features/sessions/data/repositories/sessions_repository_impl.dart';
import 'package:client_profile/src/features/sessions/domain/entities/device_session.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRemote extends Mock implements SessionsRemoteDataSource {}

DeviceSessionModel _record(
  String id,
  DevicePlatform platform,
  DateTime at, {
  bool current = false,
}) => DeviceSessionModel(
  id: id,
  platform: platform,
  deviceLabel: current ? 'iPhone 17' : null,
  appVersion: '1.4.0',
  lastActiveAt: at,
  isCurrent: current,
);

void main() {
  late _MockRemote remote;
  late SessionsRepositoryImpl repository;

  setUp(() {
    remote = _MockRemote();
    repository = SessionsRepositoryImpl(remote);
  });

  test('list maps the sessions and puts the most recent first', () async {
    when(() => remote.list()).thenAnswer(
      (_) async => [
        _record('a', DevicePlatform.other, DateTime.utc(2026, 11, 20, 9)),
        _record(
          'b',
          DevicePlatform.ios,
          DateTime.utc(2026, 11, 29, 10),
          current: true,
        ),
      ],
    );

    final sessions = (await repository.list()).toOption().toNullable();

    expect(sessions?.map((s) => s.id), ['b', 'a']);
    expect(sessions?.first.isCurrent, isTrue);
    expect(sessions?.first.platform, DevicePlatform.ios);
    expect(sessions?.first.deviceLabel, 'iPhone 17');
    expect(sessions?.last.deviceLabel, isNull);
  });

  test('revoke asks the data source to end that session', () async {
    when(() => remote.revoke(any())).thenAnswer((_) async {});

    final result = await repository.revoke('a');

    expect(result.isRight(), isTrue);
    verify(() => remote.revoke('a')).called(1);
  });

  test('a failing read is a failure', () async {
    when(() => remote.list()).thenThrow(StateError('unreadable'));

    expect((await repository.list()).isLeft(), isTrue);
  });
}
