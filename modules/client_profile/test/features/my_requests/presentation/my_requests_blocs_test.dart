import 'dart:async';

import 'package:client_profile/src/features/my_requests/domain/entities/request_action_kind.dart';
import 'package:client_profile/src/features/my_requests/domain/entities/request_detail.dart';
import 'package:client_profile/src/features/my_requests/domain/entities/request_group_filter.dart';
import 'package:client_profile/src/features/my_requests/domain/entities/request_item.dart';
import 'package:client_profile/src/features/my_requests/domain/usecases/cancel_request_use_case.dart';
import 'package:client_profile/src/features/my_requests/domain/usecases/download_request_export_use_case.dart';
import 'package:client_profile/src/features/my_requests/domain/usecases/get_request_detail_use_case.dart';
import 'package:client_profile/src/features/my_requests/domain/usecases/get_request_summary_use_case.dart';
import 'package:client_profile/src/features/my_requests/domain/usecases/get_requests_use_case.dart';
import 'package:client_profile/src/features/my_requests/presentation/blocs/my_requests/my_requests_bloc.dart';
import 'package:client_profile/src/features/my_requests/presentation/blocs/request_action/request_action_bloc.dart';
import 'package:client_profile/src/features/my_requests/presentation/blocs/request_detail/request_detail_bloc.dart';
import 'package:client_profile/src/features/my_requests/presentation/blocs/requests_summary/requests_summary_bloc.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/request_fixtures.dart';

class _MockSummary extends Mock implements GetRequestSummaryUseCase {}

class _MockList extends Mock implements GetRequestsUseCase {}

class _MockDetail extends Mock implements GetRequestDetailUseCase {}

class _MockCancel extends Mock implements CancelRequestUseCase {}

class _MockDownload extends Mock implements DownloadRequestExportUseCase {}

void main() {
  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(RequestGroupFilter.active);
  });

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  group('RequestsSummaryBloc', () {
    test('shows the number of active requests; a failure keeps it', () async {
      final summary = _MockSummary();
      when(() => summary(any())).thenAnswer((_) async => const Right(2));
      final bloc = RequestsSummaryBloc(summary);
      addTearDown(bloc.close);

      bloc.add(const RequestsSummaryEvent.started());
      await settle();
      expect(bloc.state.activeCount, 2);

      when(() => summary(any())).thenAnswer(
        (_) async => const Left(NoConnectionFailure(source: 't')),
      );
      bloc.add(const RequestsSummaryEvent.started());
      await settle();
      expect(bloc.state.activeCount, 2);
    });
  });

  group('MyRequestsBloc', () {
    late _MockList list;
    late MyRequestsBloc bloc;

    setUp(() {
      list = _MockList();
      when(() => list(RequestGroupFilter.active)).thenAnswer(
        (_) async => Right([item('a1')]),
      );
      when(() => list(RequestGroupFilter.completed)).thenAnswer(
        (_) async => Right([item('c1', status: 'done')]),
      );
      bloc = MyRequestsBloc(list);
    });

    tearDown(() => bloc.close());

    test('opens on Active', () async {
      bloc.add(const MyRequestsEvent.started());
      await settle();

      expect(bloc.state.group, RequestGroupFilter.active);
      expect(bloc.state.lists[RequestGroupFilter.active]?.single.id, 'a1');
    });

    test('a chip loads its own list and keeps the other', () async {
      bloc.add(const MyRequestsEvent.started());
      await settle();

      bloc.add(
        const MyRequestsEvent.groupChanged(RequestGroupFilter.completed),
      );
      await settle();

      expect(bloc.state.group, RequestGroupFilter.completed);
      expect(bloc.state.lists[RequestGroupFilter.completed]?.single.id, 'c1');
      expect(bloc.state.lists[RequestGroupFilter.active], isNotNull);
    });

    test('a failed reload keeps the last loaded list (A17)', () async {
      bloc.add(const MyRequestsEvent.started());
      await settle();
      when(() => list(RequestGroupFilter.active)).thenAnswer(
        (_) async => const Left(NoConnectionFailure(source: 't')),
      );

      bloc.add(const MyRequestsEvent.started());
      await settle();

      expect(bloc.state.status, isA<ErrorStateStatus>());
      expect(bloc.state.lists[RequestGroupFilter.active]?.single.id, 'a1');
    });

    test('a first load that fails has no list', () async {
      when(() => list(RequestGroupFilter.active)).thenAnswer(
        (_) async => const Left(NoConnectionFailure(source: 't')),
      );

      bloc.add(const MyRequestsEvent.started());
      await settle();

      expect(bloc.state.lists, isEmpty);
      expect(bloc.state.status, isA<ErrorStateStatus>());
    });

    test(
      'a retry keeps the failure while it loads; success clears it',
      () async {
        when(() => list(RequestGroupFilter.active)).thenAnswer(
          (_) async => const Left(NoConnectionFailure(source: 't')),
        );
        bloc.add(const MyRequestsEvent.started());
        await settle();

        final pending = Completer<Either<Failure, List<RequestItem>>>();
        when(
          () => list(RequestGroupFilter.active),
        ).thenAnswer((_) => pending.future);
        bloc.add(const MyRequestsEvent.started());
        await settle();
        expect(bloc.state.status.isLoading, isTrue);
        expect(bloc.state.failure, isA<NoConnectionFailure>());

        pending.complete(Right([item('a1')]));
        await settle();
        expect(bloc.state.failure, isNull);
      },
    );
  });

  group('RequestDetailBloc', () {
    test('loads the request by its id; failures can be retried', () async {
      final get = _MockDetail();
      when(() => get(any())).thenAnswer(
        (_) async => const Left(NoConnectionFailure(source: 't')),
      );
      final bloc = RequestDetailBloc('r-1', get);
      addTearDown(bloc.close);

      bloc.add(const RequestDetailEvent.started());
      await settle();
      expect(bloc.state.status, isA<ErrorStateStatus>());

      when(() => get(any())).thenAnswer((_) async => Right(detail()));
      bloc.add(const RequestDetailEvent.started());
      await settle();

      expect(bloc.state.detail?.id, 'r-1');
      verify(() => get('r-1')).called(2);
    });

    test('a retry keeps the failure while it loads', () async {
      final get = _MockDetail();
      when(() => get(any())).thenAnswer(
        (_) async => const Left(NoConnectionFailure(source: 't')),
      );
      final bloc = RequestDetailBloc('r-1', get);
      addTearDown(bloc.close);
      bloc.add(const RequestDetailEvent.started());
      await settle();

      final pending = Completer<Either<Failure, RequestDetail>>();
      when(() => get(any())).thenAnswer((_) => pending.future);
      bloc.add(const RequestDetailEvent.started());
      await settle();
      expect(bloc.state.status.isLoading, isTrue);
      expect(bloc.state.failure, isA<NoConnectionFailure>());

      pending.complete(Right(detail()));
      await settle();
      expect(bloc.state.failure, isNull);
    });
  });

  group('RequestActionBloc', () {
    late _MockCancel cancel;
    late _MockDownload download;
    late RequestActionBloc bloc;

    setUp(() {
      cancel = _MockCancel();
      download = _MockDownload();
      bloc = RequestActionBloc(cancel, download);
    });

    tearDown(() => bloc.close());

    test('Cancel request calls its use case; true asks for a reload', () async {
      when(() => cancel(any())).thenAnswer((_) async => const Right(true));
      final states = <RequestActionState>[];
      bloc.stream.listen(states.add);

      bloc.add(const RequestActionEvent.cancelRequested('ev-1'));
      await settle();

      verify(() => cancel('ev-1')).called(1);
      expect(states.first.status, isA<LoadingStateStatus>());
      expect(states.first.running, RequestActionKind.cancelJoinRequest);
      expect(states.last.status, isA<SuccessStateStatus>());
      expect(states.last.running, isNull);
      expect(states.last.requestChanged, isTrue);
    });

    test('Download calls its use case; false changes nothing', () async {
      when(() => download(any())).thenAnswer((_) async => const Right(false));
      final states = <RequestActionState>[];
      bloc.stream.listen(states.add);

      bloc.add(const RequestActionEvent.downloadRequested('e-1'));
      await settle();

      verify(() => download('e-1')).called(1);
      expect(states.first.running, RequestActionKind.downloadExport);
      expect(states.last.status, isA<SuccessStateStatus>());
      expect(states.last.requestChanged, isFalse);
    });

    test('a failure is an error state, no reload', () async {
      const failure = NoConnectionFailure(source: 't');
      when(() => cancel(any())).thenAnswer((_) async => const Left(failure));

      bloc.add(const RequestActionEvent.cancelRequested('ev-1'));
      await settle();

      expect(bloc.state.status, const StateStatus.error(failure));
      expect(bloc.state.running, isNull);
      expect(bloc.state.requestChanged, isFalse);
    });

    test('an action that comes while another runs is ignored', () async {
      final answer = Completer<Either<Failure, bool>>();
      when(() => cancel(any())).thenAnswer((_) => answer.future);
      when(() => download(any())).thenAnswer((_) async => const Right(false));

      bloc
        ..add(const RequestActionEvent.cancelRequested('ev-1'))
        ..add(const RequestActionEvent.cancelRequested('ev-1'))
        ..add(const RequestActionEvent.downloadRequested('e-1'));
      await settle();

      expect(bloc.state.running, RequestActionKind.cancelJoinRequest);
      answer.complete(const Right(true));
      await settle();

      verify(() => cancel('ev-1')).called(1);
      verifyNever(() => download(any()));
      expect(bloc.state.requestChanged, isTrue);
    });
  });
}
