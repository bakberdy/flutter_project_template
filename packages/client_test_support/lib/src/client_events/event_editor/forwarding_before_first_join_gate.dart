import 'package:core/core.dart';
import 'package:shared/shared.dart';

/// The `BeforeFirstJoinGate` the use cases resolve from the container (the
/// real app registers its gate there, Story 105.4 D1; the pump of the test
/// environment only provides it to the widget tree). It forwards to the gate
/// of the pumped shell once the screen is up: set [target] from
/// `ClientTestRouter.beforeFirstJoinGate` right after `pumpClientRoutes`
/// returns (nothing calls the gate while the screen opens).
class ForwardingBeforeFirstJoinGate implements BeforeFirstJoinGate {
  /// The gate of the pumped shell.
  BeforeFirstJoinGate? target;

  @override
  FutureEither<bool> ensure(AcknowledgmentKind kind) {
    final gate = target;
    if (gate == null) {
      throw StateError(
        'ForwardingBeforeFirstJoinGate.target is not set: assign '
        'shell.beforeFirstJoinGate after pumpClientRoutes',
      );
    }
    return gate.ensure(kind);
  }
}
