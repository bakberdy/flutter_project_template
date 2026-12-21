import 'package:client_notifications/src/common/config/di/client_notifications_di.module.dart';
import 'package:client_notifications/src/common/data/gateways/firebase_push_gateway.dart';
import 'package:client_notifications/src/common/data/gateways/firebase_push_setup.dart';
import 'package:client_notifications/src/common/data/gateways/unavailable_push_gateway.dart';
import 'package:client_notifications/src/common/domain/gateways/push_gateway.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

void main() {
  Future<GetIt> build(MobileServices services) async {
    final sl = GetIt.asNewInstance();
    await ClientNotificationsPackageModule().init(
      SelectiveGetItHelper(sl, services.name, {
        PushGateway,
        FirebasePushSetup,
      }),
    );
    return sl;
  }

  test('a gms build pushes through Firebase Cloud Messaging', () async {
    final sl = await build(MobileServices.gms);

    expect(sl<PushGateway>(), isA<FirebasePushGateway>());
  });

  test('a no-gms build has no push provider', () async {
    final sl = await build(MobileServices.noGms);

    expect(sl<PushGateway>(), isA<UnavailablePushGateway>());
    expect(sl.isRegistered<FirebasePushSetup>(), isFalse);
  });
}
