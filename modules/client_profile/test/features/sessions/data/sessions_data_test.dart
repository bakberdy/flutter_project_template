import 'package:client_profile/src/features/sessions/data/api/sessions_api.dart';
import 'package:client_profile/src/features/sessions/data/datasources/sessions_remote_data_source.dart';
import 'package:client_profile/src/features/sessions/data/repositories/sessions_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRemote extends Mock implements SessionsRemoteDataSource {}

Map<String, Object?> _item(
  String id,
  String platform,
  String at, {
  bool current = false,
}) => {
  'session_id': id,
  'platform': platform,
  'device_label': current ? 'iPhone 17' : null,
  'app_version': '1.4.0',
  'created_at': '2026-11-01T10:00:00Z',
  'last_active_at': at,
  'is_current': current,
};

void main() {
  late _MockRemote remote;
  late SessionsRepositoryImpl repository;

  setUp(() {
    remote = _MockRemote();
    repository = SessionsRepositoryImpl(remote);
  });

  test('list maps the sessions and puts the most recent first', () async {
    when(() => remote.list()).thenAnswer(
      (_) async => AuthSessionPageResponse.fromJson({
        'items': [
          _item('a', 'web', '2026-11-20T09:00:00Z'),
          _item('b', 'ios', '2026-11-29T10:00:00Z', current: true),
        ],
        'pagination': {
          'page': 1,
          'limit': 100,
          'total_items': 2,
          'total_pages': 1,
          'has_next': false,
          'has_previous': false,
        },
      }),
    );

    final sessions = (await repository.list()).toOption().toNullable();

    expect(sessions?.map((s) => s.id), ['b', 'a']);
    expect(sessions?.first.isCurrent, isTrue);
    expect(sessions?.first.platform, 'ios');
    expect(sessions?.first.deviceLabel, 'iPhone 17');
    expect(sessions?.last.deviceLabel, isNull);
  });

  test('revoke calls the operation for that session', () async {
    when(() => remote.revoke(any())).thenAnswer((_) async {});

    final result = await repository.revoke('a');

    expect(result.isRight(), isTrue);
    verify(() => remote.revoke('a')).called(1);
  });

  test('a failing or malformed read is a failure', () async {
    when(() => remote.list()).thenAnswer(
      (_) async => AuthSessionPageResponse.fromJson(<String, Object?>{}),
    );

    expect((await repository.list()).isLeft(), isTrue);
  });
}
