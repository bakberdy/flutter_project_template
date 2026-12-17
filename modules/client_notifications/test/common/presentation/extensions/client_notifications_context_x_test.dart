import 'package:client_notifications/gen/assets.gen.dart';
import 'package:client_notifications/gen/l10n/client_notifications_localizations.dart';
import 'package:client_notifications/src/common/presentation/extensions/client_notifications_context_x.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('exposes generated localization and assets', (tester) async {
    await tester.pumpWidget(
      Localizations(
        locale: const Locale('en'),
        delegates: const [
          DefaultWidgetsLocalizations.delegate,
          ClientNotificationsLocalizations.delegate,
        ],
        child: Builder(
          builder: (context) {
            expect(context.l10n, isA<ClientNotificationsLocalizations>());
            expect(context.assets, same(Assets.clientNotifications));
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  });
}
