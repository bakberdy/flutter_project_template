/// The countries whose phone numbers are grouped for display: Kazakhstan,
/// Russia, the United States and the United Kingdom. Add a country here (with
/// its dial code and mask) to group its numbers too.
enum DsCountry {
  kazakhstan('+7', '### ### ## ##'),
  russia('+7', '### ### ## ##'),
  unitedStates('+1', '### ### ####'),
  unitedKingdom('+44', '#### ######');

  const DsCountry(this.dialCode, this.mask);

  /// International dial code with the plus, for example `+7`.
  final String dialCode;

  /// Display mask of the national number; `#` is one digit.
  final String mask;

  static final RegExp _nonDigit = RegExp(r'\D');

  /// [e164] (for example `+12025550143`) grouped the way its country writes
  /// it (`+1 202 555 0143`). A number of a country that is not in [values],
  /// or that has no plus, comes back as it is.
  static String formatE164(String e164) {
    if (!e164.startsWith('+')) return e164;
    final byDialCodeLength = [...values]
      ..sort((a, b) => b.dialCode.length.compareTo(a.dialCode.length));
    for (final country in byDialCodeLength) {
      if (e164.startsWith(country.dialCode)) {
        final national = e164
            .substring(country.dialCode.length)
            .replaceAll(_nonDigit, '');
        return '${country.dialCode} ${country._applyMask(national)}';
      }
    }
    return e164;
  }

  String _applyMask(String national) {
    final buffer = StringBuffer();
    var index = 0;
    for (final char in mask.split('')) {
      if (index >= national.length) break;
      if (char == '#') {
        buffer.write(national[index]);
        index++;
      } else {
        buffer.write(char);
      }
    }
    return buffer.toString();
  }
}
