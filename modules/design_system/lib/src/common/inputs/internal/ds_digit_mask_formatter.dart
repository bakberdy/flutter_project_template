import 'dart:math' as math;

import 'package:flutter/services.dart';

/// The mask of the typed dates and times: digits only, laid out by
/// [pattern], where every `#` is a digit and anything else is written by
/// the mask itself as soon as the digits before it are complete
/// (`##.##.####`, `##:##`).
///
/// Deleting a separator also deletes the digit next to it, so Backspace
/// never gets stuck on it. A separator typed after one digit of a pair
/// completes the pair with a zero ("9:" is "09:", "7.11.2026" pasted is
/// "07.11.2026"). A digit typed inside a complete text replaces the one
/// after the caret.
class DsDigitMaskFormatter extends TextInputFormatter {
  const DsDigitMaskFormatter(this.pattern);

  /// `ЧЧ:ММ`.
  static const String time = '##:##';

  /// `ДД.ММ`: a date without a year.
  static const String dayMonth = '##.##';

  /// `ДД.ММ.ГГГГ`.
  static const String date = '##.##.####';

  /// Two [date]s: the first and the last day of a period.
  static const String dateRange = '$date – $date';

  final String pattern;

  static const String _slot = '#';
  static final RegExp _digit = RegExp('[0-9]');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;
    final caret = newValue.selection.isValid
        ? newValue.selection.extentOffset
        : text.length;
    final oldSelection = oldValue.selection;
    final replaced = oldSelection.isValid
        ? oldSelection.end - oldSelection.start
        : 0;
    final deleting =
        text.length <= oldValue.text.length - math.max(replaced, 1);

    final digits = <String>[];
    // How many of the digits are before the caret.
    var before = 0;
    for (var i = 0; i < text.length; i++) {
      if (_digit.hasMatch(text[i])) {
        digits.add(text[i]);
        if (i < caret) before++;
      } else if (!deleting && _opensPair(digits.length - 1)) {
        digits.insert(digits.length - 1, '0');
        if (i <= caret) before++;
      }
    }

    final oldDigits = _digit.allMatches(oldValue.text).length;
    if (deleting && replaced == 0 && digits.length == oldDigits) {
      // Only a separator went: the digit next to it goes too, the one
      // before for Backspace and the one after for Delete.
      final forward =
          oldSelection.isValid && oldSelection.extentOffset == caret;
      if (forward && before < digits.length) {
        digits.removeAt(before);
      } else if (!forward && before > 0) {
        digits.removeAt(--before);
      }
    }

    final slots = _slot.allMatches(pattern).length;
    if (digits.length > slots) {
      final extra = digits.length - slots;
      digits.removeRange(before, math.min(before + extra, digits.length));
      if (digits.length > slots) digits.removeRange(slots, digits.length);
      before = math.min(before, slots);
    }
    return _layOut(digits, before, deleting: deleting);
  }

  /// Whether the digit at [index] is the first of a two-digit group.
  bool _opensPair(int index) {
    if (index < 0) return false;
    var start = 0;
    for (final group in pattern.split(RegExp('[^$_slot]+'))) {
      if (index == start) return group.length == 2;
      start += group.length;
    }
    return false;
  }

  TextEditingValue _layOut(
    List<String> digits,
    int before, {
    required bool deleting,
  }) {
    final text = StringBuffer();
    var used = 0;
    var offset = 0;
    for (var i = 0; i < pattern.length; i++) {
      final slot = pattern[i] == _slot;
      if (used == digits.length && (slot || deleting || digits.isEmpty)) break;
      text.write(slot ? digits[used++] : pattern[i]);
      // The caret goes after its digit, and after the separator the mask
      // wrote behind it.
      if (slot ? used == before : used == before && !deleting) {
        offset = text.length;
      }
    }
    return TextEditingValue(
      text: text.toString(),
      selection: TextSelection.collapsed(offset: offset),
    );
  }
}
