import 'package:auto_route/auto_route.dart';
import 'package:client_notifications/gen/l10n/client_notifications_localizations.dart';
import 'package:client_notifications/src/common/domain/entities/notification_kind.dart';
import 'package:client_notifications/src/common/domain/entities/notification_target.dart';
import 'package:client_notifications/src/features/notification_center/domain/entities/app_notification.dart';
import 'package:client_notifications/src/features/notification_center/domain/entities/notification_list.dart';
import 'package:client_notifications/src/features/notification_center/domain/usecases/load_notifications_use_case.dart';
import 'package:client_notifications/src/features/notification_center/domain/usecases/mark_all_notifications_read_use_case.dart';
import 'package:client_notifications/src/features/notification_center/domain/usecases/open_notification_use_case.dart';
import 'package:client_notifications/src/features/notification_center/presentation/blocs/notification_center_bloc.dart';
import 'package:client_notifications/src/features/notification_center/presentation/widgets/notification_center_view.dart';
import 'package:client_notifications/src/features/notification_settings/domain/entities/notification_setting.dart';
import 'package:client_notifications/src/features/notification_settings/domain/entities/notification_settings_data.dart';
import 'package:client_notifications/src/features/notification_settings/domain/usecases/load_notification_settings_use_case.dart';
import 'package:client_notifications/src/features/notification_settings/domain/usecases/set_marketing_consent_use_case.dart';
import 'package:client_notifications/src/features/notification_settings/domain/usecases/set_notification_type_use_case.dart';
import 'package:client_notifications/src/features/notification_settings/presentation/blocs/notification_settings_bloc.dart';
import 'package:client_notifications/src/features/notification_settings/presentation/screens/notification_settings_screen.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../design_system/test/support/accessibility_guidelines.dart';
import '../../../design_system/test/support/package_assets.dart';

class _MockLoad extends Mock implements LoadNotificationsUseCase {}

class _MockOpen extends Mock implements OpenNotificationUseCase {}

class _MockMarkAll extends Mock implements MarkAllNotificationsReadUseCase {}

class _MockLoadSettings extends Mock
    implements LoadNotificationSettingsUseCase {}

class _MockSetType extends Mock implements SetNotificationTypeUseCase {}

class _MockSetMarketing extends Mock implements SetMarketingConsentUseCase {}

AppNotification _notification(
  String id, {
  required NotificationKind type,
  required String title,
  required DateTime createdAt,
  bool isRead = false,
}) => AppNotification(
  id: id,
  type: type,
  title: title,
  message: 'The organizer changed the start time to 19:00.',
  eventTitle: 'Board games at the café',
  target: NotificationTarget(type: NotificationTargetType.event, eventId: id),
  createdAt: createdAt,
  isRead: isRead,
);

final _now = DateTime.now();

final _notifications = NotificationList(
  items: [
    _notification(
      'n-1',
      type: NotificationKind.eventChanged,
      title: 'Event changed',
      createdAt: _now.subtract(const Duration(minutes: 5)),
    ),
    _notification(
      'n-2',
      type: NotificationKind.chatMessage,
      title: 'New message',
      createdAt: _now.subtract(const Duration(days: 2)),
      isRead: true,
    ),
  ],
);

const _settings = NotificationSettingsData(
  settings: [
    NotificationSetting(
      key: 'join_request_decided',
      enabled: true,
      canDisable: true,
    ),
    NotificationSetting(key: 'chat_message', enabled: false, canDisable: true),
    NotificationSetting(key: 'reminder_24h', enabled: true, canDisable: true),
    NotificationSetting(
      key: 'account_security',
      enabled: true,
      canDisable: false,
    ),
  ],
  marketing: MarketingConsent(granted: false, maxPerWeek: 2),
);

class _MockStackRouter extends Mock implements StackRouter {}

void main() {
  usePackageAssets();

  setUpAll(() => registerFallbackValue(const NoParams()));

  late _MockLoad load;
  late _MockLoadSettings loadSettings;

  setUp(() {
    load = _MockLoad();
    when(() => load(any())).thenAnswer((_) async => Right(_notifications));
    loadSettings = _MockLoadSettings();
    when(
      () => loadSettings(any()),
    ).thenAnswer((_) async => const Right(_settings));
    GetIt.instance
      ..registerFactoryParam<NotificationCenterBloc, String, void>(
        (userId, _) =>
            NotificationCenterBloc(userId, load, _MockOpen(), _MockMarkAll()),
      )
      ..registerFactory<NotificationSettingsBloc>(
        () => NotificationSettingsBloc(
          loadSettings,
          _MockSetType(),
          _MockSetMarketing(),
        ),
      );
  });

  tearDown(() => GetIt.instance.reset());

  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    bool dark = false,
    Locale locale = const Locale('en'),
    double width = 400,
  }) async {
    tester.view.physicalSize = Size(width, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        theme: dark ? DsTheme.dark() : DsTheme.light(),
        localizationsDelegates: const [
          ...GlobalMaterialLocalizations.delegates,
          ClientNotificationsLocalizations.delegate,
          DesignSystemLocalizations.delegate,
          SharedLocalizations.delegate,
        ],
        supportedLocales: ClientNotificationsLocalizations.supportedLocales,
        home: child,
      ),
    );
    await tester.pumpAndSettle();
  }

  const center = Scaffold(
    body: SafeArea(child: NotificationCenterView(userId: 'u-1')),
  );

  Future<void> reflowsAtDoubleText(WidgetTester tester, Widget child) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pump(tester, child);
    tester.view.physicalSize = Size(360, tester.view.physicalSize.height);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }

  testWidgets('the settings icon opens the settings path', (tester) async {
    final router = _MockStackRouter();
    when(() => router.pushPath<Object?>(any())).thenAnswer((_) async => null);

    await pump(
      tester,
      StackRouterScope(controller: router, stateHash: 0, child: center),
    );
    await tester.tap(find.bySemanticsLabel('Notification settings'));
    await tester.pump();

    verify(
      () => router.pushPath<Object?>(ClientNotificationsPaths.settings),
    ).called(1);
  });

  // Kazakh has the longest title and mark-all label; the settings icon must
  // sit at the end edge on one line and when the actions stack at large text.
  for (final scale in [1.0, 2.0]) {
    testWidgets('the settings icon stays at the end edge (kk, $scale x text)', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      // The test font is wider than the real one, so a wider view stands in
      // for a phone at 1x.
      final width = scale == 1 ? 700.0 : 393.0;
      await pump(tester, center, locale: const Locale('kk'), width: width);

      final icon = tester.getRect(find.byType(DsIconButton));
      expect(tester.takeException(), isNull);
      expect(icon.right, greaterThanOrEqualTo(width - DsSpacing.spacing8));
    });
  }

  group('accessibility (NFR-06)', () {
    for (final dark in [false, true]) {
      final theme = dark ? 'dark' : 'light';

      testWidgets('the notification center meets the guidelines ($theme)', (
        tester,
      ) async {
        await pump(tester, center, dark: dark);
        expect(find.text('Event changed'), findsOneWidget);

        await expectAccessibilityGuidelines(tester);
      });

      testWidgets('an empty center meets the guidelines ($theme)', (
        tester,
      ) async {
        when(
          () => load(any()),
        ).thenAnswer((_) async => const Right(NotificationList(items: [])));
        await pump(tester, center, dark: dark);

        await expectAccessibilityGuidelines(tester);
      });

      testWidgets('the notification settings meet the guidelines ($theme)', (
        tester,
      ) async {
        await pump(tester, const _SettingsScreen(), dark: dark);
        expect(find.byType(DsStateView), findsNothing);

        await expectAccessibilityGuidelines(tester);
      });
    }

    testWidgets('the center reflows at 200 % text on a phone width', (
      tester,
    ) async {
      await reflowsAtDoubleText(tester, center);
    });

    testWidgets('the settings reflow at 200 % text on a phone width', (
      tester,
    ) async {
      await reflowsAtDoubleText(tester, const _SettingsScreen());
    });
  });
}

/// The settings screen is a routed page: its wrapper provides the bloc.
class _SettingsScreen extends StatelessWidget {
  const _SettingsScreen();

  @override
  Widget build(BuildContext context) =>
      const NotificationSettingsScreen().wrappedRoute(context);
}
