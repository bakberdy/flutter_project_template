import 'package:client_notifications/src/common/domain/push_received_signal.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every fire reaches each listener', () async {
    final signal = PushReceivedSignal();
    var first = 0;
    var second = 0;
    signal.received.listen((_) => first++);
    signal.received.listen((_) => second++);

    signal
      ..fire()
      ..fire();

    expect((first, second), (2, 2));
    await signal.dispose();
  });
}
