import 'package:client_preferences/src/common/domain/entities/consent.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';

/// The consents with the button of each one, keyed by its code: a consent
/// that cannot be withdrawn takes no change, so its button is disabled.
class ConsentChoices extends Equatable {
  const ConsentChoices({required this.consents, required this.buttons});

  /// Decides the button of every consent in [consents].
  factory ConsentChoices.of(List<Consent> consents) => ConsentChoices(
    consents: consents,
    buttons: {
      for (final consent in consents)
        consent.code: ButtonStatus.fromEnabled(enabled: consent.withdrawable),
    },
  );

  final List<Consent> consents;
  final Map<String, ButtonStatus> buttons;

  @override
  List<Object?> get props => [consents, buttons];
}
