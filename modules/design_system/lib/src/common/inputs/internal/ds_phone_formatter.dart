import 'package:design_system/src/common/inputs/phone/ds_country.dart';
import 'package:flutter/services.dart';

/// Keeps the phone input as the entered prefix (if any) and the national
/// number of [country] in its mask, see [DsCountry.parseInput].
///
/// A digit typed into a full national number is ignored. Deleting a mask
/// space deletes the digit before it. The caret keeps its place among the
/// digits.
class DsPhoneFormatter extends TextInputFormatter {
  DsPhoneFormatter(this.country);

  final DsCountry country;

  static final RegExp _significant = RegExp(r'[\d+]');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final oldParsed = country.parseInput(oldValue.text);
    final oldSignificant = _count(oldValue.text);
    var text = newValue.text;
    var caret = newValue.selection.isValid
        ? newValue.selection.extentOffset.clamp(0, text.length)
        : text.length;

    // One character typed into a full number: nothing to add.
    if (oldParsed.national.length >= country.nationalLength &&
        text.length == oldValue.text.length + 1 &&
        _count(text) == oldSignificant + 1) {
      return oldValue;
    }

    // Backspace over a mask space: delete the digit before it instead.
    if (text.length < oldValue.text.length &&
        _count(text) == oldSignificant &&
        caret > 0) {
      final before = text.substring(0, caret);
      final index = before.lastIndexOf(RegExp(r'\d'));
      if (index >= 0) {
        text = text.substring(0, index) + text.substring(index + 1);
        caret = index;
      }
    }

    final significantBefore = _count(text.substring(0, caret));
    final formatted = country.formatInput(text);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(
        offset: _offsetAfter(formatted, significantBefore),
      ),
    );
  }

  static int _count(String text) => _significant.allMatches(text).length;

  /// The offset just after the [count]-th digit or plus of [text]; the end
  /// when the text has no more.
  static int _offsetAfter(String text, int count) {
    if (count <= 0) return 0;
    var seen = 0;
    for (var index = 0; index < text.length; index++) {
      if (_significant.hasMatch(text[index])) {
        seen++;
        if (seen == count) {
          return seen == _count(text) ? text.length : index + 1;
        }
      }
    }
    return text.length;
  }
}
