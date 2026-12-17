import 'package:client_notifications/gen/assets.gen.dart';
import 'package:client_notifications/gen/l10n/client_notifications_localizations.dart';
import 'package:flutter/widgets.dart';

extension ClientNotificationsContextX on BuildContext {
  ClientNotificationsLocalizations get l10n =>
      ClientNotificationsLocalizations.of(this);

  $AssetsClientNotificationsGen get assets => Assets.clientNotifications;
}
