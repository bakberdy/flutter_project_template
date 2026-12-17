/// The 18+ rule of the registration (BRQ-01 R10, A14, AC10): the age is
/// computed on the registration date in Asia/Almaty.
abstract final class RegistrationAge {
  /// Years a user must have reached on the registration date.
  static const minimum = 18;

  /// Asia/Almaty is UTC+5 all year (no daylight saving), as the backend
  /// computes it.
  static const _almatyOffset = Duration(hours: 5);

  /// The calendar date in Asia/Almaty at [now].
  static DateTime almatyDate(DateTime now) {
    final almaty = now.toUtc().add(_almatyOffset);
    return DateTime(almaty.year, almaty.month, almaty.day);
  }

  /// Full years from [dateOfBirth] to [date]; only the year, month and day
  /// of both are read.
  static int yearsOn(DateTime dateOfBirth, DateTime date) {
    final years = date.year - dateOfBirth.year;
    final beforeBirthday =
        date.month < dateOfBirth.month ||
        (date.month == dateOfBirth.month && date.day < dateOfBirth.day);
    return beforeBirthday ? years - 1 : years;
  }

  /// Whether [dateOfBirth] gives at least [minimum] years on the
  /// Asia/Almaty date at [now].
  static bool isAdultAt(DateTime dateOfBirth, DateTime now) =>
      yearsOn(dateOfBirth, almatyDate(now)) >= minimum;
}
