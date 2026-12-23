import 'package:bloc/bloc.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/name_bloc.dart';

void main() {
  test(
    'the log of a Bloc names its events and states without their data',
    () async {
      final previous = Bloc.observer;
      addTearDown(() => Bloc.observer = previous);
      final talker = Talker(settings: TalkerSettings(useConsoleLogs: false));
      initializeCoreMonitoring(talker);

      final bloc = NameBloc()..add(const NameTyped('Aigerim'));
      await bloc.stream.first;
      await bloc.close();

      final log = talker.history.map((entry) => entry.message).join('\n');
      expect(log, contains('NameBloc'));
      expect(log, contains('NameTyped'));
      expect(log, contains('NameState'));
      expect(log, isNot(contains('Aigerim')));
    },
  );
}
