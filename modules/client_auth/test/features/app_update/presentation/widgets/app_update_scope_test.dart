import 'package:client_auth/client_auth.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class _MockAppUpdateBloc extends Mock implements AppUpdateBloc {}

void main() {
  setUpAll(() => registerFallbackValue(const AppUpdateEvent.started()));

  late _MockAppUpdateBloc bloc;

  setUp(() async {
    await sl.reset();
    bloc = _MockAppUpdateBloc();
    when(() => bloc.state).thenReturn(const AppUpdateState());
    when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => bloc.isClosed).thenReturn(false);
    when(() => bloc.add(any())).thenReturn(null);
    when(() => bloc.close()).thenAnswer((_) async {});
    // The scope creates its bloc from the container.
    sl.registerFactory<AppUpdateBloc>(() => bloc);
  });

  tearDown(sl.reset);

  Future<void> pump(WidgetTester tester) => tester.pumpWidget(
    const Directionality(
      textDirection: TextDirection.ltr,
      child: AppUpdateScope(child: SizedBox()),
    ),
  );

  testWidgets('checks once after the first frame (D6)', (tester) async {
    await pump(tester);
    await tester.pump();

    verify(() => bloc.add(const AppUpdateEvent.started())).called(1);
    verifyNever(() => bloc.add(const AppUpdateEvent.resumed()));
  });

  testWidgets('checks again when the app returns to the foreground', (
    tester,
  ) async {
    await pump(tester);
    await tester.pump();

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    verifyNever(() => bloc.add(const AppUpdateEvent.resumed()));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);

    verify(() => bloc.add(const AppUpdateEvent.resumed())).called(1);
  });

  testWidgets('stops listening when removed', (tester) async {
    await pump(tester);
    await tester.pump();
    await tester.pumpWidget(const SizedBox());

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);

    verifyNever(() => bloc.add(const AppUpdateEvent.resumed()));
  });

  testWidgets('a lifecycle callback after the bloc closed adds nothing', (
    tester,
  ) async {
    await pump(tester);
    await tester.pump();
    when(() => bloc.isClosed).thenReturn(true);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);

    expect(tester.takeException(), isNull);
    verifyNever(() => bloc.add(const AppUpdateEvent.resumed()));
  });

  testWidgets('the scope provides the bloc and starts the check', (
    tester,
  ) async {
    late AppUpdateBloc provided;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: AppUpdateScope(
          child: Builder(
            builder: (context) {
              provided = context.read<AppUpdateBloc>();
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    await tester.pump();

    expect(provided, same(bloc));
    verify(() => bloc.add(const AppUpdateEvent.started())).called(1);
  });

  testWidgets('the scope closes its bloc when removed', (tester) async {
    await pump(tester);
    await tester.pump();
    verifyNever(() => bloc.close());

    await tester.pumpWidget(const SizedBox());

    verify(() => bloc.close()).called(1);
  });
}
