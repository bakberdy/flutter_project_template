import 'package:client_auth/src/features/maintenance/domain/entities/maintenance_notice.dart';
import 'package:client_auth/src/features/maintenance/domain/entities/maintenance_window.dart';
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
    registerFallbackValue(const LoadMaintenanceParams());
    registerFallbackValue(_window);
    registerFallbackValue(const NoParams());
  });

  setUp(() {
    load = _MockLoad();
    dismiss = _MockDismiss();
    outage = _MockOutage();
    when(() => load.window).thenReturn(_window);
    when(() => load(any()))
        .thenAnswer((_) async => Right(MaintenanceNotice.banner(_window)));
    when(() => dismiss(any())).thenAnswer((_) async => const Right(unit));
    when(() => outage(any())).thenAnswer((_) async => const Right(true));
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

  test('dismissing hides the banner and stores the window', () async {
    bloc.add(const MaintenanceEvent.started());
    await settle();
    bloc.add(const MaintenanceEvent.dismissed());
    await settle();
    expect(bloc.state.notice, const MaintenanceNotice.none());
    verify(() => dismiss(_window)).called(1);
  });

  test('service unavailable inside a window blocks', () async {
    bloc.add(const MaintenanceEvent.serviceUnavailable());
    await settle();
    expect(bloc.state.blocking, isTrue);
    expect(bloc.state.window, _window);
  });

  test('service unavailable without an active window is ignored', () async {
    when(() => outage(any())).thenAnswer((_) async => const Right(false));
    bloc.add(const MaintenanceEvent.serviceUnavailable());
    await settle();
    expect(bloc.state.blocking, isFalse);
  });

  test('try again: still down keeps the state', () async {
    bloc.add(const MaintenanceEvent.serviceUnavailable());
    await settle();
    when(() => load(any()))
        .thenAnswer((_) async => const Left(UnknownFailure(source: 't')));
    bloc.add(const MaintenanceEvent.retryRequested());
    await settle();
    expect(bloc.state.blocking, isTrue);
    expect(bloc.state.retrying, isFalse);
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
        .thenAnswer((_) async => const Right(MaintenanceNotice.none()));
    bloc.add(const MaintenanceEvent.retryRequested());
    await settle();
    expect(bloc.state.blocking, isFalse);
    expect(bloc.state.notice, const MaintenanceNotice.none());
  });
}
