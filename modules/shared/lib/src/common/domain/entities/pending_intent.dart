import 'package:equatable/equatable.dart';
import 'package:shared/src/common/navigation/client_main_tab.dart';

/// What a signed-out person was about to do when a wall sent them to
/// sign-in: exactly one destination or action, resumed after sign-in or
/// registration.
sealed class PendingIntent extends Equatable {
  const PendingIntent();

  @override
  List<Object?> get props => const [];
}

/// A screen the person was heading to; it is opened without a prompt.
sealed class PendingDestination extends PendingIntent {
  const PendingDestination();

  /// A main tab, e.g. the one whose wall was tapped.
  const factory PendingDestination.tab(ClientMainTab tab) =
      PendingTabDestination;
}

class PendingTabDestination extends PendingDestination {
  const PendingTabDestination(this.tab);

  final ClientMainTab tab;

  @override
  List<Object?> get props => [tab];
}

/// An operation the person started before signing in. It is only offered
/// behind a confirmation prompt, never run silently.
///
/// [type] is a string key the app owns; the app runs the action of a known
/// type (`PendingIntentListener.onRunAction`). An action that needs a value,
/// such as the id of the thing it acts on, carries it in [argument].
class PendingAction extends PendingIntent {
  const PendingAction({required this.type, this.argument});

  final String type;
  final String? argument;

  @override
  List<Object?> get props => [type, argument];
}
