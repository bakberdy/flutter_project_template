import 'dart:io';

import 'package:client_profile/src/common/data/models/session_record.dart';
import 'package:client_profile/src/common/data/sample/sample_account_state.dart';
import 'package:client_profile/src/common/data/sample/sample_avatar_files.dart';
import 'package:client_profile/src/common/data/sample/sample_behavior.dart';
import 'package:client_profile/src/features/data_export/data/datasources/sample_data_export_remote_data_source.dart';
import 'package:client_profile/src/features/data_export/domain/entities/data_export.dart';
import 'package:client_profile/src/features/delete_account/data/datasources/sample_account_deletion_remote_data_source.dart';
import 'package:client_profile/src/features/delete_account/domain/entities/deletion_reason.dart';
import 'package:client_profile/src/features/profile_editor/data/datasources/sample_profile_editor_remote_data_source.dart';
import 'package:client_profile/src/features/profile_photos/data/datasources/sample_profile_photos_remote_data_source.dart';
import 'package:client_profile/src/features/sessions/data/datasources/sample_sessions_remote_data_source.dart';
import 'package:clock/clock.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late SampleAccountState account;
  late SampleBehavior behavior;
  late Directory directory;
  late SampleAvatarFiles files;

  setUp(() async {
    account = SampleAccountState();
    behavior = SampleBehavior();
    directory = await Directory.systemTemp.createTemp('avatars');
    files = SampleAvatarFiles.inDirectory(() async => directory);
  });

  tearDown(() => directory.delete(recursive: true));

  group('sessions', () {
    late SampleSessionsRemoteDataSource source;

    setUp(() => source = SampleSessionsRemoteDataSource(account, behavior));

    test('lists the sessions with this device marked', () async {
      final sessions = await source.list();

      expect(sessions.where((session) => session.isCurrent), hasLength(1));
      expect(sessions.length, greaterThan(1));
    });

    test('ending a session removes it', () async {
      await source.revoke('session-tablet');

      final sessions = await source.list();
      expect(
        sessions.map((session) => session.id),
        isNot(contains('session-tablet')),
      );
    });

    test('ending an unknown session is a 404', () async {
      await expectLater(
        source.revoke('nope'),
        throwsA(
          isA<ApiException>().having(
            (error) => error.response?.statusCode,
            'status',
            404,
          ),
        ),
      );
    });

    test('the list is a copy', () async {
      (await source.list()).clear();

      expect(await source.list(), isNotEmpty);
    });
  });

  group('avatar', () {
    late SampleProfilePhotosRemoteDataSource source;

    setUp(() {
      source = SampleProfilePhotosRemoteDataSource(account, files, behavior);
    });

    AppPickedFile picked() => const AppPickedFile(
      bytes: [1, 2, 3],
      filename: 'a.jpg',
      sourcePath: '/tmp/a.jpg',
      contentType: 'image/jpeg',
    );

    test(
      'upload reports progress up to one and keeps the file on the device',
      () async {
        final progress = <double>[];

        await source.uploadAvatar(file: picked(), onProgress: progress.add);

        expect(progress.last, 1);
        expect(progress, orderedEquals([...progress]..sort()));
        expect(
          File.fromUri(Uri.parse('${account.avatarUrl}')).readAsBytesSync(),
          [1, 2, 3],
        );
      },
    );

    test('a new upload replaces the earlier file', () async {
      await source.uploadAvatar(file: picked(), onProgress: (_) {});
      final first = account.avatarUrl;
      await Future<void>.delayed(const Duration(milliseconds: 2));

      await source.uploadAvatar(file: picked(), onProgress: (_) {});

      expect(account.avatarUrl, isNot(first));
      expect(directory.listSync(), hasLength(1));
    });

    test('remove deletes the file and the address', () async {
      await source.uploadAvatar(file: picked(), onProgress: (_) {});

      await source.removeAvatar();

      expect(account.avatarUrl, isNull);
      expect(directory.listSync(), isEmpty);
    });
  });

  group('profile editor', () {
    late SampleProfileEditorRemoteDataSource source;

    setUp(() {
      source = SampleProfileEditorRemoteDataSource(account, behavior);
    });

    test('refuses the name "Admin" in any case', () async {
      await expectLater(
        source.updateDisplayName('aDMin'),
        throwsA(
          isA<ApiException>().having(
            (error) => error.response?.statusCode,
            'status',
            422,
          ),
        ),
      );
      expect(account.displayName, 'Alex Morgan');
    });
  });

  group('data export', () {
    late SampleDataExportRemoteDataSource source;
    final start = DateTime.utc(2026, 12, 1, 12);

    setUp(() => source = SampleDataExportRemoteDataSource(account, behavior));

    test('goes from preparing to ready to expired', () async {
      final id = await withClock(Clock.fixed(start), () async {
        final record = await source.request();
        expect(record.status, DataExportStatus.preparing);
        return record.id;
      });

      Future<DataExportStatus> statusAfter(Duration duration) => withClock(
        Clock.fixed(start.add(duration)),
        () async => (await source.get(id)).status,
      );

      expect(
        await statusAfter(const Duration(seconds: 5)),
        DataExportStatus.preparing,
      );
      expect(
        await statusAfter(const Duration(seconds: 11)),
        DataExportStatus.ready,
      );
      expect(
        await statusAfter(const Duration(minutes: 11)),
        DataExportStatus.expired,
      );
    });

    test(
      'a second request while one is live returns the same export',
      () async {
        final first = await source.request();
        final second = await source.request();

        expect(second.id, first.id);
      },
    );

    test(
      'a request after the export expired and the cooldown is new',
      () async {
        final first = await withClock(Clock.fixed(start), source.request);

        final second = await withClock(
          Clock.fixed(start.add(const Duration(hours: 1))),
          source.request,
        );

        expect(second.id, isNot(first.id));
      },
    );

    test('the link is available only while the export is ready', () async {
      final record = await withClock(Clock.fixed(start), source.request);

      Future<Object> download(Duration after) => withClock(
        Clock.fixed(start.add(after)),
        () async {
          try {
            return await source.downloadLink(record.id);
          } on ApiException catch (error) {
            return error.response?.statusCode ?? 0;
          }
        },
      );

      expect(await download(const Duration(seconds: 1)), 409);
      expect(await download(const Duration(seconds: 11)), isA<Uri>());
      expect(await download(const Duration(hours: 1)), 410);
    });

    test('an unknown export is a 404', () async {
      await expectLater(
        source.get('nope'),
        throwsA(isA<ApiException>()),
      );
    });
  });

  group('account deletion', () {
    test('keeps no data of the account after the request', () async {
      final source = SampleAccountDeletionRemoteDataSource(
        account,
        files,
        behavior,
      );
      await files.write([1]);
      account
        ..avatarUrl = 'x'
        ..sessions = [
          SessionRecord(
            id: 's',
            platform: SessionPlatform.ios,
            lastActiveAt: DateTime.utc(2026),
            isCurrent: true,
          ),
        ];

      final preview = await source.preview();
      final record = await source.request(DeletionReason.userRequest);

      expect(
        preview.erasureDays,
        SampleAccountDeletionRemoteDataSource.erasureDays,
      );
      expect(account.avatarUrl, isNull);
      expect(account.sessions, isEmpty);
      expect(account.exportRequest, isNull);
      expect(account.deletionDueOn, record.dueOn);
      expect(directory.listSync(), isEmpty);
    });
  });
}
