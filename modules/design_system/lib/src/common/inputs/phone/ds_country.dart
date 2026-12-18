import 'package:design_system/gen/assets.gen.dart';
import 'package:design_system/gen/l10n/design_system_localizations.dart';

/// The countries the phone field offers: Kazakhstan, Russia, the United
/// States and the United Kingdom. Add a country here (with its flag, name and
/// mask) to offer another one.
///
/// Each country carries its ISO code, dial code, national number length,
/// display mask (`#` is one digit) and trunk prefix, and converts between
/// the national digits the field shows and the E.164 value it stores.
enum DsCountry {
  kazakhstan('KZ', '+7', '### ### ## ##', trunkPrefix: '8'),
  russia('RU', '+7', '### ### ## ##', trunkPrefix: '8'),
  unitedStates('US', '+1', '### ### ####'),
  unitedKingdom('GB', '+44', '#### ######', trunkPrefix: '0');

  const DsCountry(
    this.isoCode,
    this.dialCode,
    this.mask, {
    this.trunkPrefix,
  });

  /// The country used when the device region is unknown or not offered.
  static const DsCountry fallback = unitedStates;

  /// The country of the device region ([isoCode], for example the
  /// `countryCode` of the device locale), or [fallback] when it is null or
  /// not in [values].
  static DsCountry forRegion(String? isoCode) =>
      isoCode == null ? fallback : fromIsoCode(isoCode) ?? fallback;

  /// ISO 3166-1 alpha-2 code, for example `KZ`.
  final String isoCode;

  /// International dial code with the plus, for example `+7`.
  final String dialCode;

  /// Display mask of the national number; `#` is one digit.
  final String mask;

  /// Domestic prefix dropped from a pasted number, for example `8` in
  /// `8 777 123 45 67`.
  final String? trunkPrefix;

  /// Digits of a full national number.
  int get nationalLength => '#'.allMatches(mask).length;

  String get _dialDigits => dialCode.substring(1);

  /// The country with this ISO code, or null.
  static DsCountry? fromIsoCode(String isoCode) {
    final code = isoCode.toUpperCase();
    for (final country in values) {
      if (country.isoCode == code) return country;
    }
    return null;
  }

  /// The first country with this dial code, or null. `+7` is Kazakhstan.
  static DsCountry? fromDialCode(String dialCode) {
    for (final country in values) {
      if (country.dialCode == dialCode) return country;
    }
    return null;
  }

  /// [e164] (for example `+12025550143`) grouped the way the phone field
  /// shows it (`+1 202 555 0143`). A number of a country that is not in
  /// [values], or that has no plus, comes back as it is.
  static String formatE164(String e164) {
    if (!e164.startsWith('+')) return e164;
    final byDialCodeLength = [...values]
      ..sort((a, b) => b.dialCode.length.compareTo(a.dialCode.length));
    for (final country in byDialCodeLength) {
      if (e164.startsWith(country.dialCode)) {
        final national = e164.substring(country.dialCode.length);
        return '${country.dialCode} ${country.formatNational(national)}';
      }
    }
    return e164;
  }

  /// Localized country name.
  String localizedName(DesignSystemLocalizations l10n) => switch (this) {
    kazakhstan => l10n.countryKazakhstan,
    russia => l10n.countryRussia,
    unitedStates => l10n.countryUnitedStates,
    unitedKingdom => l10n.countryUnitedKingdom,
  };

  /// The carried-over flag image.
  AssetGenImage get flag => switch (this) {
    kazakhstan => Assets.icons.countryFlags.kazakhstan,
    russia => Assets.icons.countryFlags.russia,
    unitedStates => Assets.icons.countryFlags.unitedStates,
    unitedKingdom => Assets.icons.countryFlags.unitedKingdom,
  };

  static final RegExp _nonDigit = RegExp(r'\D');

  /// Splits typed, pasted or autofilled [input] into the prefix the person
  /// entered and the national digits after it (cut to [nationalLength]).
  ///
  /// Prefixes: the dial code with a plus (`+7`, also partly typed: `+`,
  /// `+4`); the trunk prefix (`8` for KZ and RU, `0` for GB), always a
  /// prefix when it leads; the dial code without a plus (`7`) when a
  /// separator follows it or more digits than a national number follow.
  /// So `8777123456` is the incomplete `777 123 456`, and `+7 777 123 45 67`
  /// or `7 777 123 45 67` typed key by key never keep the dial-code digit.
  ({String prefix, String national}) parseInput(String input) {
    final text = input.trimLeft();
    final digits = text.replaceAll(_nonDigit, '');
    var prefix = '';
    var national = digits;
    if (text.startsWith('+')) {
      if (digits.startsWith(_dialDigits)) {
        prefix = dialCode;
        national = digits.substring(_dialDigits.length);
      } else if (_dialDigits.startsWith(digits)) {
        prefix = '+$digits';
        national = '';
      }
    } else {
      final trunk = trunkPrefix;
      if (trunk != null && digits.startsWith(trunk)) {
        prefix = trunk;
        national = digits.substring(trunk.length);
      } else if (digits.startsWith(_dialDigits) &&
          (digits.length > nationalLength ||
              (text.length > _dialDigits.length &&
                  text.startsWith(_dialDigits) &&
                  _nonDigit.hasMatch(text[_dialDigits.length])))) {
        prefix = _dialDigits;
        national = digits.substring(_dialDigits.length);
      }
    }
    if (national.length > nationalLength) {
      national = national.substring(0, nationalLength);
    }
    return (prefix: prefix, national: national);
  }

  /// The national digits of [input]: `+7 777 123 45 67`, `87771234567` and
  /// `777 123 45 67` all give `7771234567` for Kazakhstan.
  String nationalDigits(String input) => parseInput(input).national;

  /// The national digits of [input] laid over [mask]; a partial number
  /// keeps the spaces up to its last digit.
  String formatNational(String input) => _applyMask(parseInput(input).national);

  /// [input] as the field shows it: the entered prefix, a space, then the
  /// masked national number (`8 777 123 45 67`, `+7 777 12`).
  String formatInput(String input) {
    final parsed = parseInput(input);
    final national = _applyMask(parsed.national);
    if (parsed.prefix.isEmpty) return national;
    // A plain dial code needs its separator to stay a prefix.
    if (national.isEmpty) {
      return parsed.prefix == _dialDigits ? '${parsed.prefix} ' : parsed.prefix;
    }
    return '${parsed.prefix} $national';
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

  /// E.164 value of [input]: `+77771234567`; empty without national digits.
  String toE164(String input) {
    final national = nationalDigits(input);
    return national.isEmpty ? '' : '$dialCode$national';
  }

  /// National digits of an E.164 [value] of this country, for example
  /// `7771234567` from `+77771234567`.
  String nationalOf(String value) => nationalDigits(value);

  /// Whether [value] (E.164 or national) holds a full national number.
  bool isComplete(String value) => nationalOf(value).length == nationalLength;
}
