import 'package:client_notifications/src/common/presentation/extensions/notification_failure_text_x.dart';
import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

void main() {
  testWidgets('names the action unless the failure says more', (tester) async {
    late BuildContext context;
    await tester.pumpWidget(
      Localizations(
        locale: const Locale('en'),
        delegates: const [
          SharedLocalizations.delegate,
          DefaultWidgetsLocalizations.delegate,
        ],
        child: Builder(
          builder: (value) {
            context = value;
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    await tester.pump();

    String text(Failure failure) =>
        failure.notificationActionMessage(context, action: 'Not saved');

    expect(
      text(const BackendFailure(source: 't', message: 'From the server')),
      'From the server',
    );
    expect(text(const BackendFailure(source: 't', message: ' ')), 'Not saved');
    expect(
      text(const NoConnectionFailure(source: 't')),
      'No internet connection',
    );
    expect(text(const RequestFailedFailure(source: 't')), 'Not saved');
  });
}
