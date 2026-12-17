import 'package:client_preferences/src/common/presentation/extensions/client_preferences_context_x.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

/// Kazakhstan has one time zone, UTC+5, without summer time (BRQ-14 R2).
const _almatyOffset = Duration(hours: 5);

DateTime _almatyDay(DateTime value) {
  final local = value.toUtc().add(_almatyOffset);
  return DateTime.utc(local.year, local.month, local.day);
}

/// The whole days from today to [effectiveAt] in Almaty.
int daysUntilEffective(DateTime effectiveAt, {DateTime? now}) =>
    _almatyDay(effectiveAt)
        .difference(_almatyDay(now ?? DateTime.now()))
        .inDays;

extension LegalDocumentFormatX on BuildContext {
  /// The day in Almaty, for example «1 декабря 2026».
  String legalDate(DateTime value) {
    final locale = l10n.localeName;
    // The Russian long format ends with «г.», which the design leaves out.
    final format = locale == 'ru'
        ? DateFormat('d MMMM y', locale)
        : DateFormat.yMMMMd(locale);
    return format.format(_almatyDay(value));
  }

  /// The name of a document language in that language.
  String legalLanguageName(String languageCode) => switch (languageCode) {
    'kk' => l10n.languageKazakhNative,
    'ru' => l10n.languageRussianNative,
    'en' => l10n.languageEnglishNative,
    _ => languageCode,
  };
}
