import 'package:client_home/gen/assets.gen.dart';
import 'package:client_home/gen/l10n/client_home_localizations.dart';
import 'package:client_home/src/common/presentation/extensions/client_home_context_x.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('exposes generated localization and assets', (tester) async {
    await tester.pumpWidget(
      Localizations(
        locale: const Locale('en'),
        delegates: const [
          DefaultWidgetsLocalizations.delegate,
          ClientHomeLocalizations.delegate,
        ],
        child: Builder(
          builder: (context) {
            expect(context.l10n, isA<ClientHomeLocalizations>());
            expect(context.assets, same(Assets.clientHome));
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  });
}
