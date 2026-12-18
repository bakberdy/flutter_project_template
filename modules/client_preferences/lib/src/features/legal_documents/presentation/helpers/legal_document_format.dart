import 'package:client_preferences/src/common/presentation/extensions/client_preferences_context_x.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

extension LegalDocumentFormatX on BuildContext {
  /// The day in the device's time zone, in the interface language, for
  /// example "1 January 2026".
  String legalDate(DateTime value) =>
      DateFormat.yMMMMd(l10n.localeName).format(value.toLocal());

  /// The name of a document language in that language.
  String legalLanguageName(String languageCode) => switch (languageCode) {
    'kk' => l10n.languageKazakhNative,
    'ru' => l10n.languageRussianNative,
    'en' => l10n.languageEnglishNative,
    _ => languageCode,
  };
}
