import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

const _entry = Duration(milliseconds: 250);

/// Five frames, about 80 ms: the second tap of a double tap.
Future<void> _betweenTaps(WidgetTester tester) async {
  for (var frame = 0; frame < 5; frame++) {
    await tester.pump(const Duration(milliseconds: 16));
  }
}

/// Transitions that time a held route with the clock of the test. Only `pump`
/// moves it, together with the animations, so the time limit never runs out
/// because the machine is slow.
RouteEntryTransitions _transitions(WidgetTester tester) =>
    RouteEntryTransitions(
      stopwatch: () => tester.binding.clock.stopwatch()..start(),
    );

class _Taps {
  final List<String> log = [];
}

/// An app whose root navigator reports to [transitions], under the blocker,
/// with one full-screen button that opens a page holding a button at the same
/// spot.
Widget _app(
  RouteEntryTransitions transitions,
  _Taps taps, {
  Duration entry = _entry,
  void Function(BuildContext context)? open,
}) => MaterialApp(
  navigatorObservers: [RouteEntryObserver(transitions)],
  builder: (context, navigator) => RouteEntryInputBlocker(
    transitions: transitions,
    child: navigator ?? const SizedBox.shrink(),
  ),
  home: Builder(
    builder: (context) => _FullButton(
      label: 'open',
      onTap: () {
        taps.log.add('open');
        if (open != null) {
          open(context);
          return;
        }
        Navigator.of(context).push(
          PageRouteBuilder<void>(
            transitionDuration: entry,
            pageBuilder: (_, _, _) => _FullButton(
              label: 'confirm',
              onTap: () => taps.log.add('confirm'),
            ),
          ),
        );
      },
    ),
  ),
);

class _FullButton extends StatelessWidget {
  const _FullButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onTap,
    child: SizedBox.expand(child: Center(child: Text(label))),
  );
}

void main() {
  testWidgets('a tap while a page enters never reaches it', (tester) async {
    final transitions = _transitions(tester);
    final taps = _Taps();
    await tester.pumpWidget(_app(transitions, taps));

    await tester.tap(find.text('open'));
    await _betweenTaps(tester);
    expect(transitions.blocksInput, isTrue);
    await tester.tap(find.text('confirm'), warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(taps.log, ['open']);
    expect(transitions.blocksInput, isFalse);
    await tester.tap(find.text('confirm'));
    expect(taps.log, ['open', 'confirm']);
  });

  testWidgets('a tap on the barrier of an opening dialog does not close it', (
    tester,
  ) async {
    final transitions = _transitions(tester);
    final taps = _Taps();
    await tester.pumpWidget(
      _app(
        transitions,
        taps,
        open: (context) => showDialog<void>(
          context: context,
          builder: (_) => const AlertDialog(content: Text('dialog')),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await _betweenTaps(tester);
    await tester.tapAt(const Offset(4, 4));
    await tester.pumpAndSettle();

    expect(find.text('dialog'), findsOneWidget);
  });

  testWidgets('a route with no transition is never held', (tester) async {
    final transitions = _transitions(tester);
    final taps = _Taps();
    await tester.pumpWidget(_app(transitions, taps, entry: Duration.zero));

    await tester.tap(find.text('open'));
    await tester.pump();
    expect(transitions.blocksInput, isFalse);
    await tester.tap(find.text('confirm'));

    expect(taps.log, ['open', 'confirm']);
  });

  testWidgets('a route whose animation cannot run is released after twice '
      'its duration', (tester) async {
    final watches = <Stopwatch>[];
    final transitions = RouteEntryTransitions(
      stopwatch: () {
        final watch = _FakeStopwatch();
        watches.add(watch);
        return watch;
      },
    );
    final navigatorKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(
        home: TickerMode(
          // A tab that is not shown: its tickers are muted.
          enabled: false,
          child: Navigator(
            key: navigatorKey,
            observers: [RouteEntryObserver(transitions)],
            onGenerateRoute: (_) => MaterialPageRoute<void>(
              builder: (_) => const SizedBox.shrink(),
            ),
          ),
        ),
      ),
    );

    navigatorKey.currentState
        ?.push(
          PageRouteBuilder<void>(
            transitionDuration: _entry,
            pageBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
        )
        .ignore();
    await tester.pump(const Duration(seconds: 1));
    expect(transitions.blocksInput, isTrue);

    (watches.last as _FakeStopwatch).elapsedValue =
        _entry * 2 + const Duration(milliseconds: 1);
    expect(transitions.blocksInput, isFalse);
  });

  testWidgets('a nested navigator with its own observer is held too', (
    tester,
  ) async {
    final transitions = _transitions(tester);
    final nestedKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(
        navigatorObservers: [RouteEntryObserver(transitions)],
        builder: (context, navigator) => RouteEntryInputBlocker(
          transitions: transitions,
          child: navigator ?? const SizedBox.shrink(),
        ),
        home: Navigator(
          key: nestedKey,
          observers: [RouteEntryObserver(transitions)],
          onGenerateRoute: (_) => MaterialPageRoute<void>(
            builder: (_) => const SizedBox.shrink(),
          ),
        ),
      ),
    );

    nestedKey.currentState
        ?.push(MaterialPageRoute<void>(builder: (_) => const Text('step')))
        .ignore();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    expect(transitions.blocksInput, isTrue);

    await tester.pumpAndSettle();
    expect(transitions.blocksInput, isFalse);
  });
}

class _FakeStopwatch extends Fake implements Stopwatch {
  Duration elapsedValue = Duration.zero;

  @override
  Duration get elapsed => elapsedValue;
}
