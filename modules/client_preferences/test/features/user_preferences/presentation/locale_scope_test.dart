// The language scope: it creates and closes the `LocaleBloc` and reads the
// system language at start, on resume and when the system locales change
// (BRQ-02 R11).
import 'package:client_preferences/client_preferences.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _LocaleObserver extends BlocObserver {
  final List<String> started = [];
  final List<LocaleBloc> closed = [];

  @override
  void onEvent(Bloc<dynamic, dynamic> bloc, Object? event) {
    super.onEvent(bloc, event);
    if (bloc is LocaleBloc && event is LocaleStarted) {
      started.add(event.deviceLanguageCode);
    }
  }

  @override
  void onClose(BlocBase<dynamic> bloc) {
    super.onClose(bloc);
    if (bloc is LocaleBloc) closed.add(bloc);
  }
}

void _setSystemLanguage(WidgetTester tester, String languageCode) {
  tester.platformDispatcher
    ..localeTestValue = Locale(languageCode)
    ..localesTestValue = [Locale(languageCode)];
}

Future<_LocaleObserver> _pump(WidgetTester tester) async {
  final env = await ClientFakeEnvironment.create(
    viewer: const ClientViewer.signedIn(),
  );
  addTearDown(env.dispose);
  final observer = _LocaleObserver();
  final previous = Bloc.observer;
  Bloc.observer = observer;
  addTearDown(() => Bloc.observer = previous);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  _setSystemLanguage(tester, 'ru');
  await tester.pumpWidget(
    const LocaleScope(
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: SizedBox.shrink(),
      ),
    ),
  );
  await tester.pump();
  return observer;
}

void main() {
  testWidgets('it reads the system language at start', (tester) async {
    final observer = await _pump(tester);
    expect(observer.started, ['ru']);
  });

  testWidgets('it provides the bloc below it', (tester) async {
    await _pump(tester);
    final context = tester.element(find.byType(SizedBox));
    expect(context.read<LocaleBloc>().isClosed, isFalse);
  });

  testWidgets('it reads the language again on resume', (tester) async {
    final observer = await _pump(tester);
    _setSystemLanguage(tester, 'kk');
    observer.started.clear();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(observer.started.toSet(), {'kk'});
  });

  testWidgets('it reads the language again when the locales change', (
    tester,
  ) async {
    final observer = await _pump(tester);
    observer.started.clear();
    _setSystemLanguage(tester, 'en');
    await tester.pump();
    expect(observer.started, isNotEmpty);
    expect(observer.started.toSet(), {'en'});
  });

  testWidgets('it closes the bloc and reads nothing after that', (
    tester,
  ) async {
    final observer = await _pump(tester);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    expect(observer.closed, hasLength(1));
    expect(observer.closed.single.isClosed, isTrue);

    observer.started.clear();
    _setSystemLanguage(tester, 'kk');
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(observer.started, isEmpty);
  });
}
