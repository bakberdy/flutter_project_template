import 'package:bloc/bloc.dart';
import 'package:talker/talker.dart';
import 'package:talker_bloc_logger/talker_bloc_logger_observer.dart';
import 'package:talker_bloc_logger/talker_bloc_logger_settings.dart';

/// Logs the events and states of every Bloc by name only: they hold what a
/// person typed and what the server knows about them.
void initializeCoreMonitoring(Talker talker) {
  Bloc.observer = MultiBlocObserver(
    observers: [
      TalkerBlocObserver(
        talker: talker,
        settings: const TalkerBlocLoggerSettings(
          printEventFullData: false,
          printStateFullData: false,
        ),
      ),
    ],
  );
}
