import 'package:flutter/foundation.dart';

/// The Empty or Error status of `Desktop/Table`: heading, description and,
/// for an error, the retry action. All texts come from the caller.
@immutable
class DsTableMessage {
  const DsTableMessage({
    required this.title,
    this.description,
    this.actionLabel,
    this.onAction,
  }) : assert(
         actionLabel == null || onAction != null,
         'An action label needs its callback',
       );

  /// Figma `Heading`.
  final String title;

  /// Figma `Description`; null shows none.
  final String? description;

  /// Figma `Retry` (`Shared/Button/Secondary`); null shows no action.
  final String? actionLabel;
  final VoidCallback? onAction;
}
