import 'dart:async';

import 'package:client_profile/src/features/current_user/domain/contracts/current_user_holder.dart';
import 'package:client_profile/src/features/current_user/domain/entities/current_user_state.dart';
import 'package:injectable/injectable.dart';

/// Holds the signed-in user in memory only: it is loaded again at start. The
/// container disposes it when it is reset.
@LazySingleton(as: CurrentUserHolder)
class InMemoryCurrentUserHolder implements CurrentUserHolder {
  final _changes = StreamController<CurrentUserState>.broadcast();
  CurrentUserState _state = const CurrentUserState();

  @override
  CurrentUserState get state => _state;

  @override
  Stream<CurrentUserState> get changes => _changes.stream;

  @override
  bool get isClosed => _changes.isClosed;

  @override
  void hold(CurrentUserState state) {
    if (isClosed || state == _state) return;
    _state = state;
    _changes.add(state);
  }

  @override
  @disposeMethod
  Future<void> dispose() => _changes.close();
}
