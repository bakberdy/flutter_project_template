// The contracts this sample implements live in the module's src/.
// ignore_for_file: implementation_imports

import 'package:client_notifications/src/common/domain/entities/notification_kind.dart';
import 'package:client_notifications/src/common/domain/entities/notification_target.dart';
import 'package:client_notifications/src/features/notification_center/data/datasources/notification_data_source.dart';
import 'package:client_notifications/src/features/notification_center/data/models/notification_model/notification_model.dart';
import 'package:client_notifications/src/features/notification_center/data/models/notification_page_model/notification_page_model.dart';
import 'package:client_test_support/src/core/sample/sample_calls.dart';
import 'package:clock/clock.dart';

/// A handful of notifications in memory, so the app runs without a server. An
/// app replaces it with its own [NotificationDataSource].
///
/// The list has six entries of the four kinds, newest first, written in ru, kk
/// and en. Reading changes the state until the app restarts. [seed] puts any
/// number of generated entries in place, to try paging. The switches are in
/// [calls]; the operations are named by the `...Op` constants.
class SampleNotificationDataSource implements NotificationDataSource {
  SampleNotificationDataSource() : _items = _initial(clock.now());

  static const listOp = 'notifications.list';
  static const markReadOp = 'notifications.markRead';
  static const markAllReadOp = 'notifications.markAllRead';
  static const unreadCountOp = 'notifications.unreadCount';

  /// Delays, holds and failures of the calls.
  final SampleCalls calls = SampleCalls();

  List<_Entry> _items;

  /// Replaces the list with [count] generated entries, every third one read,
  /// the newest first, one per hour back from now.
  void seed(int count) {
    final now = clock.now();
    _items = [
      for (var i = 0; i < count; i++)
        _Entry(
          id: 'n$i',
          kind: 'general',
          createdAt: now.subtract(Duration(hours: i + 1)),
          isRead: i % 3 == 2,
          texts: {
            for (final language in const ['en', 'ru', 'kk'])
              language: (title: 'Notification ${i + 1}', message: 'Sample $i'),
          },
        ),
    ];
  }

  /// Empties the list.
  void clear() => _items = [];

  @override
  Future<NotificationPageModel> list({
    required String languageCode,
    required int limit,
    String? cursor,
  }) async {
    await calls.enter(listOp);
    final start = int.tryParse(cursor ?? '') ?? 0;
    final end = (start + limit).clamp(0, _items.length);
    return NotificationPageModel(
      items: [
        for (final entry in _items.sublist(start.clamp(0, end), end))
          entry.toModel(languageCode),
      ],
      nextCursor: end < _items.length ? '$end' : null,
    );
  }

  @override
  Future<int> markRead(String notificationId) async {
    await calls.enter(markReadOp);
    final index = _items.indexWhere((entry) => entry.id == notificationId);
    if (index < 0) {
      throw SampleCalls.backendError(
        statusCode: 404,
        errorCode: 'NOTIFICATION_NOT_FOUND',
      );
    }
    _items[index] = _items[index].asRead();
    return _unread;
  }

  @override
  Future<int> markAllRead() async {
    await calls.enter(markAllReadOp);
    _items = [for (final entry in _items) entry.asRead()];
    return 0;
  }

  @override
  Future<int> unreadCount() async {
    await calls.enter(unreadCountOp);
    return _unread;
  }

  int get _unread => _items.where((entry) => !entry.isRead).length;

  static List<_Entry> _initial(DateTime now) => [
    _Entry(
      id: 'sample-security',
      kind: 'security',
      createdAt: now.subtract(const Duration(minutes: 12)),
      texts: const {
        'en': (
          title: 'New sign-in',
          message: 'Your account was signed in on a new device.',
        ),
        'ru': (
          title: 'Новый вход',
          message: 'В вашу учётную запись вошли с нового устройства.',
        ),
        'kk': (
          title: 'Жаңа кіру',
          message: 'Тіркелгіңізге жаңа құрылғыдан кірді.',
        ),
      },
    ),
    _Entry(
      id: 'sample-system',
      kind: 'system',
      createdAt: now.subtract(const Duration(hours: 3)),
      targetType: 'notification_settings',
      texts: const {
        'en': (
          title: 'Choose what you receive',
          message: 'You can switch some notifications off in the settings.',
        ),
        'ru': (
          title: 'Выберите, что получать',
          message: 'Часть уведомлений можно отключить в настройках.',
        ),
        'kk': (
          title: 'Нені алатыныңызды таңдаңыз',
          message: 'Кейбір хабарландыруларды баптауларда өшіруге болады.',
        ),
      },
    ),
    _Entry(
      id: 'sample-account',
      kind: 'account',
      createdAt: now.subtract(const Duration(hours: 26)),
      isRead: true,
      texts: const {
        'en': (
          title: 'Profile updated',
          message: 'The changes to your profile were saved.',
        ),
        'ru': (
          title: 'Профиль обновлён',
          message: 'Изменения в вашем профиле сохранены.',
        ),
        'kk': (
          title: 'Профиль жаңартылды',
          message: 'Профиліңіздегі өзгерістер сақталды.',
        ),
      },
    ),
    _Entry(
      id: 'sample-general',
      kind: 'general',
      createdAt: now.subtract(const Duration(days: 2)),
      texts: const {
        'en': (
          title: 'What is new',
          message: 'This is a sample message of the app’s own content.',
        ),
        'ru': (
          title: 'Что нового',
          message: 'Это пример сообщения с собственным содержимым приложения.',
        ),
        'kk': (
          title: 'Не жаңалық',
          message: 'Бұл қолданбаның өз мазмұнындағы хабардың үлгісі.',
        ),
      },
    ),
    _Entry(
      id: 'sample-system-maintenance',
      kind: 'system',
      createdAt: now.subtract(const Duration(days: 4)),
      isRead: true,
      texts: const {
        'en': (
          title: 'Maintenance finished',
          message: 'The service works as usual again.',
        ),
        'ru': (
          title: 'Работы завершены',
          message: 'Сервис снова работает как обычно.',
        ),
        'kk': (
          title: 'Жұмыстар аяқталды',
          message: 'Қызмет қайтадан әдеттегідей жұмыс істеп тұр.',
        ),
      },
    ),
    _Entry(
      id: 'sample-security-password',
      kind: 'security',
      createdAt: now.subtract(const Duration(days: 9)),
      isRead: true,
      texts: const {
        'en': (
          title: 'Security tip',
          message: 'Review the devices that are signed in to your account.',
        ),
        'ru': (
          title: 'Совет по безопасности',
          message: 'Проверьте устройства, на которых выполнен вход.',
        ),
        'kk': (
          title: 'Қауіпсіздік кеңесі',
          message: 'Тіркелгіңізге кірген құрылғыларды тексеріңіз.',
        ),
      },
    ),
  ];
}

class _Entry {
  const _Entry({
    required this.id,
    required this.kind,
    required this.createdAt,
    required this.texts,
    this.isRead = false,
    this.targetType,
  });

  final String id;
  final String kind;
  final DateTime createdAt;
  final bool isRead;
  final String? targetType;
  final Map<String, ({String title, String message})> texts;

  _Entry asRead() => _Entry(
    id: id,
    kind: kind,
    createdAt: createdAt,
    texts: texts,
    isRead: true,
    targetType: targetType,
  );

  NotificationModel toModel(String languageCode) {
    final text = texts[languageCode] ?? texts['en'];
    return NotificationModel(
      id: id,
      kind: NotificationKind.fromKey(kind),
      title: text?.title ?? '',
      message: text?.message ?? '',
      createdAt: createdAt,
      isRead: isRead,
      target: switch (targetType) {
        final type? => NotificationTarget(type: type),
        null => null,
      },
    );
  }
}
