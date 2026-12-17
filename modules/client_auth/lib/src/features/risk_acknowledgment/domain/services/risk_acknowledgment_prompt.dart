import 'package:core/core.dart';
import 'package:shared/shared.dart';

/// Shows the acknowledgment screen over the current screen and completes
/// with true once the person accepted, false when they declined or closed
/// it. A screen that cannot be opened is a failure.
abstract interface class RiskAcknowledgmentPrompt {
  FutureEither<bool> show(AcknowledgmentKind kind);
}
