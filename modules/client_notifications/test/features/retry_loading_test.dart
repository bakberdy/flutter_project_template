import 'dart:async';

import 'package:client_notifications/gen/l10n/client_notifications_localizations.dart';
import 'package:client_notifications/src/features/notification_center/domain/entities/notification_list.dart';
import 'package:client_notifications/src/features/notification_center/domain/usecases/load_notifications_use_case.dart';
import 'package:client_notifications/src/features/notification_center/domain/usecases/mark_all_notifications_read_use_case.dart';
import 'package:client_notifications/src/features/notification_center/domain/usecases/open_notification_use_case.dart';
import 'package:client_notifications/src/features/notification_center/presentation/blocs/notification_center_bloc.dart';
import 'package:client_notifications/src/features/notification_center/presentation/widgets/notification_center_view.dart';
import 'package:client_notifications/src/features/notification_settings/domain/entities/notification_settings_data.dart';
import 'package:client_notifications/src/features/notification_settings/domain/usecases/load_notification_settings_use_case.dart';
import 'package:client_notifications/src/features/notification_settings/domain/usecases/set_marketing_consent_use_case.dart';
import 'package:client_notifications/src/features/notification_settings/domain/usecases/set_notification_type_use_case.dart';
import 'package:client_notifications/src/features/notification_settings/presentation/blocs/notification_settings_bloc.dart';
import 'package:client_notifications/src/features/notification_settings/presentation/widgets/notification_settings_content.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../design_system/test/support/package_assets.dart';

class _MockLoad extends Mock implements LoadNotificationsUseCase {}

class _MockOpen extends Mock implements OpenNotificationUseCase {}

class _MockMarkAll extends Mock implements MarkAllNotificationsReadUseCase {}

class _MockLoadSettings extends Mock
    implements LoadNotificationSettingsUseCase {}

class _MockSetType extends Mock implements SetNotificationTypeUseCase {}

class _MockSetMarketing extends Mock implements SetMarketingConsentUseCase {}

const _failure = UnknownFailure(source: 'test');

Future<void> _pump(WidgetTester tester, Widget child) async {
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('en'),
      theme: DsTheme.light(),
      localizationsDelegates: const [
        ...GlobalMaterialLocalizations.delegates,
        ClientNotificationsLocalizations.delegate,
        DesignSystemLocalizations.delegate,
        SharedLocalizations.delegate,
      ],
      supportedLocales: ClientNotificationsLocalizations.supportedLocales,
      home: Scaffold(body: child),
    ),
  );
  await tester.pump();
}

DsButton _retryButton(WidgetTester tester) =>
    tester.widget<DsButton>(find.widgetWithText(DsButton, 'Try again'));

void main() {
  usePackageAssets();

  setUpAll(() => registerFallbackValue(const NoParams()));

  group('notification center', () {
    late _MockLoad load;

    setUp(() {
      load = _MockLoad();
      when(() => load(any())).thenAnswer((_) async => const Left(_failure));
      GetIt.instance.registerFactoryParam<NotificationCenterBloc, String, void>(
        (userId, _) =>
            NotificationCenterBloc(userId, load, _MockOpen(), _MockMarkAll()),
      );
    });

    tearDown(() => GetIt.instance.reset());

    test('a retry keeps the failure until the answer arrives', () async {
      final bloc = NotificationCenterBloc(
        'u-1',
        load,
        _MockOpen(),
        _MockMarkAll(),
      )..add(const NotificationCenterStarted());
      await bloc.stream.firstWhere(
        (state) => state.status == NotificationCenterStatus.failed,
      );

      final reload = Completer<Either<Failure, NotificationList>>();
      when(() => load(any())).thenAnswer((_) => reload.future);
      bloc.add(const NotificationCenterStarted());
      await bloc.stream.firstWhere(
        (state) => state.status == NotificationCenterStatus.loading,
      );
      expect(bloc.state.failure, _failure);

      reload.complete(const Right(NotificationList(items: [])));
      await bloc.stream.firstWhere(
        (state) => state.status == NotificationCenterStatus.ready,
      );
      expect(bloc.state.failure, isNull);
      await bloc.close();
    });

    testWidgets('Retry keeps the error and loads on its button', (
      tester,
    ) async {
      await _pump(tester, const NotificationCenterView(userId: 'u-1'));
      expect(_retryButton(tester).loading, isFalse);

      final reload = Completer<Either<Failure, NotificationList>>();
      when(() => load(any())).thenAnswer((_) => reload.future);
      await tester.tap(find.text('Try again'));
      await tester.pump();

      expect(find.byType(DsStateView), findsOneWidget);
      expect(_retryButton(tester).loading, isTrue);

      reload.complete(const Right(NotificationList(items: [])));
      await tester.pump();
      expect(find.text('Try again'), findsNothing);
    });
  });

  group('notification settings', () {
    late _MockLoadSettings load;

    setUp(() {
      load = _MockLoadSettings();
      when(() => load(any())).thenAnswer((_) async => const Left(_failure));
    });

    test('a retry keeps the load failure until the answer arrives', () async {
      final bloc = NotificationSettingsBloc(
        load,
        _MockSetType(),
        _MockSetMarketing(),
      )..add(const NotificationSettingsStarted());
      await bloc.stream.firstWhere(
        (state) => state.status == NotificationSettingsStatus.failed,
      );

      final reload = Completer<Either<Failure, NotificationSettingsData>>();
      when(() => load(any())).thenAnswer((_) => reload.future);
      bloc.add(const NotificationSettingsStarted());
      await bloc.stream.firstWhere(
        (state) => state.status == NotificationSettingsStatus.loading,
      );
      expect(bloc.state.loadFailure, _failure);

      reload.complete(const Right(NotificationSettingsData(settings: [])));
      await bloc.stream.firstWhere(
        (state) => state.status == NotificationSettingsStatus.ready,
      );
      expect(bloc.state.loadFailure, isNull);
      await bloc.close();
    });

    testWidgets('Retry keeps the error and loads on its button', (
      tester,
    ) async {
      final bloc = NotificationSettingsBloc(
        load,
        _MockSetType(),
        _MockSetMarketing(),
      )..add(const NotificationSettingsStarted());
      addTearDown(() => unawaited(bloc.close()));
      await _pump(
        tester,
        BlocProvider.value(
          value: bloc,
          child: const NotificationSettingsContent(),
        ),
      );
      expect(_retryButton(tester).loading, isFalse);

      final reload = Completer<Either<Failure, NotificationSettingsData>>();
      when(() => load(any())).thenAnswer((_) => reload.future);
      await tester.tap(find.text('Try again'));
      await tester.pump();

      expect(find.byType(DsStateView), findsOneWidget);
      expect(_retryButton(tester).loading, isTrue);

      reload.complete(const Right(NotificationSettingsData(settings: [])));
      await tester.pump();
      expect(find.text('Try again'), findsNothing);
    });
  });
}
