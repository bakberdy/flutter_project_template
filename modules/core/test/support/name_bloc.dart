import 'package:bloc/bloc.dart';

/// A Bloc whose event and state hold a person's name and print it, for the
/// tests of the log.
class NameBloc extends Bloc<NameTyped, NameState> {
  NameBloc() : super(const NameState('')) {
    on<NameTyped>((event, emit) => emit(NameState(event.name)));
  }
}

class NameTyped {
  const NameTyped(this.name);

  final String name;

  @override
  String toString() => 'NameTyped($name)';
}

class NameState {
  const NameState(this.name);

  final String name;

  @override
  String toString() => 'NameState($name)';
}
