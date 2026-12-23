import 'package:core/core.dart';

/// The display name cannot be used; shown under the name field.
sealed class DisplayNameFailure extends Failure {
  const DisplayNameFailure({required super.source, super.details});
}

/// Fewer than [minLength] characters after trimming (blank included).
final class DisplayNameTooShortFailure extends DisplayNameFailure {
  const DisplayNameTooShortFailure({
    required this.minLength,
    required super.source,
    super.details,
  });

  final int minLength;

  @override
  List<Object?> get props => [...super.props, minLength];
}

/// More than [maxLength] characters after trimming.
final class DisplayNameTooLongFailure extends DisplayNameFailure {
  const DisplayNameTooLongFailure({
    required this.maxLength,
    required super.source,
    super.details,
  });

  final int maxLength;

  @override
  List<Object?> get props => [...super.props, maxLength];
}

/// `INVALID_DISPLAY_NAME`: the data source refused the name's form.
final class DisplayNameInvalidFailure extends DisplayNameFailure {
  const DisplayNameInvalidFailure({required super.source, super.details});
}

/// `DISPLAY_NAME_NOT_ALLOWED`: the name breaks the community rules.
final class DisplayNameNotAllowedFailure extends DisplayNameFailure {
  const DisplayNameNotAllowedFailure({required super.source, super.details});
}

/// The backend refused the name with a message of its own: the
/// `BackendFieldFailure` of the name in the field errors of [details].
final class DisplayNameRejectedFailure extends DisplayNameFailure {
  const DisplayNameRejectedFailure({
    required super.source,
    required super.details,
  });

  /// The names a backend may give the field.
  static const fieldNames = {'display_name', 'displayName'};
}
