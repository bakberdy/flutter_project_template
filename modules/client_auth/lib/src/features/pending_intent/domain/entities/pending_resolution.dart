import 'package:equatable/equatable.dart';
import 'package:shared/shared.dart';

/// What the app does after sign-in with the pending intent (BRQ-01 S2,
/// AC4; Story 101.7, D4).
sealed class PendingResolution extends Equatable {
  const PendingResolution();

  @override
  List<Object?> get props => const [];
}

/// Nothing was pending, it expired, or its action has no handler.
final class NoPendingResolution extends PendingResolution {
  const NoPendingResolution();
}

/// Open [destination] without a prompt.
final class OpenPendingDestination extends PendingResolution {
  const OpenPendingDestination(this.destination);

  final PendingDestination destination;

  @override
  List<Object?> get props => [destination];
}

/// Offer [action] behind a confirmation prompt; it runs only on Confirm.
final class ConfirmPendingAction extends PendingResolution {
  const ConfirmPendingAction(this.action);

  final PendingAction action;

  @override
  List<Object?> get props => [action];
}
