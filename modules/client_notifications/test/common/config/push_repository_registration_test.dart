import 'package:client_notifications/src/common/config/di/client_notifications_di.module.dart';
import 'package:client_notifications/src/common/data/datasources/firebase_push_setup_data_source.dart';
import 'package:client_notifications/src/common/data/repositories/firebase_push_repository_impl.dart';
import 'package:client_notifications/src/common/data/repositories/unavailable_push_repository_impl.dart';
import 'package:client_notifications/src/common/domain/repositories/push_repository.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

void main() {
  Future<GetIt> build(MobileServices services) async {
    final sl = GetIt.asNewInstance();
    await ClientNotificationsPackageModule().init(
      SelectiveGetItHelper(sl, services.name, {
        PushRepository,
        FirebasePushSetupDataSource,
      }),
    );
    return sl;
  }

  test('a gms build pushes through Firebase Cloud Messaging', () async {
    final sl = await build(MobileServices.gms);

    expect(sl<PushRepository>(), isA<FirebasePushRepositoryImpl>());
  });

  test('a no-gms build has no push provider', () async {
    final sl = await build(MobileServices.noGms);

    expect(sl<PushRepository>(), isA<UnavailablePushRepositoryImpl>());
    expect(sl.isRegistered<FirebasePushSetupDataSource>(), isFalse);
  });
}
