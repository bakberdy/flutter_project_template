import 'package:client_auth/client_auth.dart';
import 'package:client_auth/src/features/auth/domain/failures/phone_already_verified_failure.dart';
import 'package:client_auth/src/features/auth/presentation/extensions/auth_failure_text_x.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

void main() {
  testWidgets('PHONE_ALREADY_VERIFIED has its own text', (tester) async {
    late String message;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: const [
          ...GlobalMaterialLocalizations.delegates,
          SharedLocalizations.delegate,
          ClientAuthLocalizations.delegate,
        ],
        supportedLocales: ClientAuthLocalizations.supportedLocales,
        home: Builder(
          builder: (context) {
            message = const PhoneAlreadyVerifiedFailure(source: 'test')
                .authMessage(context);
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(message, 'This number is already verified');
  });
}
