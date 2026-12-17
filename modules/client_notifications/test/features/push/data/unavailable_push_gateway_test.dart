import 'package:client_notifications/src/features/push/data/gateways/unavailable_push_gateway.dart';
import 'package:client_notifications/src/features/push/domain/failures/push_unavailable_failure.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final gateway = UnavailablePushGateway();

  test('the permission cannot be read or asked', () async {
    final read = await gateway.permission();
    final asked = await gateway.requestPermission();

    expect(read.fold((f) => f, (_) => null), isA<PushUnavailableFailure>());
    expect(asked.fold((f) => f, (_) => null), isA<PushUnavailableFailure>());
  });

  test('there is no token and nothing to delete', () async {
    expect(await gateway.token(), const Right<Object, String?>(null));
    expect(await gateway.deleteToken(), const Right<Object, Unit>(unit));
  });

  test('no push ever arrives', () async {
    expect(await gateway.tokenRefreshes.isEmpty, isTrue);
    expect(await gateway.foregroundMessages.isEmpty, isTrue);
    expect(await gateway.openedMessages.isEmpty, isTrue);
    expect(await gateway.actionTaps.isEmpty, isTrue);
    expect(await gateway.initialMessage(), const Right<Object, Object?>(null));
  });
}
