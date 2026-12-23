import 'package:bloc/bloc.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('writes events and states by type name, never their values', () async {
    final previousObserver = Bloc.observer;
    addTearDown(() => Bloc.observer = previousObserver);
    final talker = Talker(settings: TalkerSettings(useConsoleLogs: false));
    initializeCoreMonitoring(talker);

    const before = _ContactState(name: 'Aru Before', email: 'old@example.com');
    const change = _ContactChanged(name: 'Aru After', email: 'new@example.com');
    final bloc = _ContactBloc(before);
    addTearDown(bloc.close);

    bloc.add(change);
    final after = await bloc.stream.first;

    // Their own text has the values, so only the log can leave them out.
    expect('$before', allOf(contains(before.name), contains(before.email)));
    expect('$change', allOf(contains(change.name), contains(change.email)));
    expect('$after', allOf(contains(change.name), contains(change.email)));

    final log = talker.history
        .map((entry) => entry.generateTextMessage())
        .join('\n');
    expect(
      log,
      allOf([
        contains('$_ContactBloc'),
        contains('$_ContactChanged'),
        contains('$_ContactState'),
      ]),
    );
    expect(log, isNot(contains(before.name)));
    expect(log, isNot(contains(before.email)));
    expect(log, isNot(contains(change.name)));
    expect(log, isNot(contains(change.email)));
  });
}

class _ContactBloc extends Bloc<_ContactChanged, _ContactState> {
  _ContactBloc(super.initialState) {
    on<_ContactChanged>(
      (event, emit) =>
          emit(_ContactState(name: event.name, email: event.email)),
    );
  }
}

class _ContactChanged {
  const _ContactChanged({required this.name, required this.email});

  final String name;
  final String email;

  @override
  String toString() => '_ContactChanged(name: $name, email: $email)';
}

class _ContactState {
  const _ContactState({required this.name, required this.email});

  final String name;
  final String email;

  @override
  String toString() => '_ContactState(name: $name, email: $email)';
}
