import 'package:client_auth/src/common/domain/entities/maintenance_window.dart';
import 'package:client_auth/src/features/maintenance/domain/entities/maintenance_notice.dart';
import 'package:client_auth/src/features/maintenance/domain/entities/maintenance_status.dart';
import 'package:client_auth/src/features/maintenance/domain/usecases/dismiss_maintenance_banner_use_case.dart';
import 'package:client_auth/src/features/maintenance/domain/usecases/load_maintenance_use_case.dart';
import 'package:client_auth/src/features/maintenance/domain/usecases/resolve_outage_use_case.dart';
import 'package:client_auth/src/features/maintenance/presentation/blocs/maintenance/maintenance_bloc.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockLoad extends Mock implements LoadMaintenanceUseCase {}

class _MockDismiss extends Mock implements DismissMaintenanceBannerUseCase {}

class _MockOutage extends Mock implements ResolveOutageUseCase {}

final _window = MaintenanceWindow(
  startsAt: DateTime.utc(2026, 12, 1, 20),
  endsAt: DateTime.utc(2026, 12, 1, 22),
);

void main() {
  late _MockLoad load;
  late _MockDismiss dismiss;
  late _MockOutage outage;
  late MaintenanceBloc bloc;

  setUpAll(() {
    registerFallbackValue(
      LoadMaintenanceParams(knownWindow: () => null, dismissedKey: () => null),
    );
    registerFallbackValue(const MaintenanceNotice.none());
    registerFallbackValue(const MaintenanceStatus());
  });

  setUp(() {
    load = _MockLoad();
    dismiss = _MockDismiss();
    outage = _MockOutage();
    when(() => load(any())).thenAnswer(
      (_) async => Right(
        MaintenanceStatus(
          notice: MaintenanceNotice.banner(_window),
          window: _window,
        ),
      ),
    );
    when(
      () => dismiss(any()),
    ).thenAnswer(
      (_) async =>
          Right((notice: const MaintenanceNotice.none(), key: _window.key)),
    );
    when(() => outage(any())).thenAnswer(
      (_) async => Right(MaintenanceStatus(blocking: true, window: _window)),
    );
    bloc = MaintenanceBloc(load, dismiss, outage);
  });

  tearDown(() => bloc.close());

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  test('started shows the banner', () async {
    bloc.add(const MaintenanceEvent.started());
    await settle();
    expect(bloc.state.notice, MaintenanceNotice.banner(_window));
    expect(bloc.state.blocking, isFalse);
  });

  test('a failed check changes nothing', () async {
    when(() => load(any()))
        .thenAnswer((_) async => const Left(UnknownFailure(source: 't')));
    bloc.add(const MaintenanceEvent.resumed());
    await settle();
    expect(bloc.state, const MaintenanceState());
  });

  test('dismissing shows the notice the use case leaves', () async {
    bloc.add(const MaintenanceEvent.started());
    await settle();
    bloc.add(const MaintenanceEvent.dismissed());
    await settle();
    expect(bloc.state.notice, const MaintenanceNotice.none());
    verify(() => dismiss(MaintenanceNotice.banner(_window))).called(1);
  });

  test('a read knows the window and the dismissal of this run', () async {
    bloc.add(const MaintenanceEvent.started());
    await settle();
    bloc.add(const MaintenanceEvent.dismissed());
    await settle();
    bloc.add(const MaintenanceEvent.resumed());
    await settle();
    final params =
        verify(() => load(captureAny())).captured.last as LoadMaintenanceParams;
    expect(params.knownWindow(), _window);
    expect(params.dismissedKey(), _window.key);
  });

  test('service unavailable inside a window blocks', () async {
    bloc.add(const MaintenanceEvent.serviceUnavailable());
    await settle();
    expect(bloc.state.blocking, isTrue);
    expect(bloc.state.window, _window);
  });

  test('service unavailable passes the status shown', () async {
    when(() => outage(any())).thenAnswer(
      (invocation) async =>
          Right(invocation.positionalArguments.single as MaintenanceStatus),
    );
    bloc.add(const MaintenanceEvent.serviceUnavailable());
    await settle();
    expect(bloc.state.blocking, isFalse);
    verify(() => outage(const MaintenanceStatus())).called(1);
  });

  test('try again: still down keeps the state', () async {
    bloc.add(const MaintenanceEvent.serviceUnavailable());
    await settle();
    when(() => load(any()))
        .thenAnswer((_) async => const Left(UnknownFailure(source: 't')));
    bloc.add(const MaintenanceEvent.retryRequested());
    expect(
      await bloc.stream.first.then((s) => s.retryButton),
      ButtonStatus.loading,
    );
    await settle();
    expect(bloc.state.blocking, isTrue);
    expect(bloc.state.retryButton, ButtonStatus.enabled);
    verify(
      () => load(
        any(
          that: isA<LoadMaintenanceParams>().having(
            (p) => p.force,
            'force',
            true,
          ),
        ),
      ),
    ).called(1);
  });

  test('try again: service up or window ended unblocks', () async {
    bloc.add(const MaintenanceEvent.serviceUnavailable());
    await settle();
    when(() => load(any()))
        .thenAnswer((_) async => const Right(MaintenanceStatus()));
    bloc.add(const MaintenanceEvent.retryRequested());
    await settle();
    expect(bloc.state.blocking, isFalse);
    expect(bloc.state.notice, const MaintenanceNotice.none());
  });
}
