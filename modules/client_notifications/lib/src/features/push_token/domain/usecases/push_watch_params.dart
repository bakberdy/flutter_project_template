import 'package:equatable/equatable.dart';

/// What the push watchers need from the shell: whether a member is signed in
/// right now (read on each push, not once).
class PushWatchParams extends Equatable {
  const PushWatchParams({required this.signedIn});

  final bool Function() signedIn;

  @override
  List<Object?> get props => [signedIn];
}
