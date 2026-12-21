import 'package:client_home/gen/assets.gen.dart';
import 'package:client_home/gen/l10n/client_home_localizations.dart';
import 'package:flutter/widgets.dart';

extension ClientHomeContextX on BuildContext {
  ClientHomeLocalizations get l10n => ClientHomeLocalizations.of(this);

  $AssetsClientHomeGen get assets => Assets.clientHome;
}
