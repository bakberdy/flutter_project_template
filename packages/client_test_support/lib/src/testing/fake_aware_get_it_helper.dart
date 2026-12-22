import 'dart:async';

import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

/// The `GetItHelper` the fake environment runs every module with: a module
/// registration whose type already has a fake in the container is skipped.
///
/// The client modules register their repositories as eager singletons, so
/// a data source swapped after the module started would never reach the
/// repository that already holds the real one. The fakes are therefore
/// registered first (`registerClient<Module>Fakes`) and the modules start
/// after, around them.
class FakeAwareGetItHelper extends GetItHelper {
  FakeAwareGetItHelper(
    super.getIt, [
    super.environment,
    super.environmentFilter,
  ]);

  bool _taken<T extends Object>(String? instanceName) =>
      getIt.isRegistered<T>(instanceName: instanceName);

  @override
  void singleton<T extends Object>(
    FactoryFunc<T> factoryFunc, {
    String? instanceName,
    bool? signalsReady,
    Set<String>? registerFor,
    DisposingFunc<T>? dispose,
  }) {
    if (_taken<T>(instanceName)) return;
    super.singleton<T>(
      factoryFunc,
      instanceName: instanceName,
      signalsReady: signalsReady,
      registerFor: registerFor,
      dispose: dispose,
    );
  }

  @override
  void lazySingleton<T extends Object>(
    FactoryFunc<T> factoryFunc, {
    String? instanceName,
    Set<String>? registerFor,
    DisposingFunc<T>? dispose,
  }) {
    if (_taken<T>(instanceName)) return;
    super.lazySingleton<T>(
      factoryFunc,
      instanceName: instanceName,
      registerFor: registerFor,
      dispose: dispose,
    );
  }

  @override
  void factory<T extends Object>(
    FactoryFunc<T> factoryFunc, {
    String? instanceName,
    Set<String>? registerFor,
  }) {
    if (_taken<T>(instanceName)) return;
    super.factory<T>(
      factoryFunc,
      instanceName: instanceName,
      registerFor: registerFor,
    );
  }

  @override
  Future<void> singletonAsync<T extends Object>(
    FactoryFuncAsync<T> factoryFunc, {
    String? instanceName,
    bool? signalsReady,
    bool preResolve = false,
    Iterable<Type>? dependsOn,
    Set<String>? registerFor,
    DisposingFunc<T>? dispose,
  }) {
    if (_taken<T>(instanceName)) return Future<void>.value();
    return super.singletonAsync<T>(
      factoryFunc,
      instanceName: instanceName,
      signalsReady: signalsReady,
      preResolve: preResolve,
      dependsOn: dependsOn,
      registerFor: registerFor,
      dispose: dispose,
    );
  }
}

/// Registers [fake] as the implementation of [T] in [sl], for the module
/// that registers a real [T] afterwards to skip it. Use it in a
/// `registerClient<Module>Fakes` function:
///
/// ```dart
/// await registerFake<NotificationSettingsRemoteDataSource>(
///   sl,
///   FakeNotificationSettingsRemoteDataSource(),
/// );
/// ```
Future<void> registerFake<T extends Object>(
  GetIt sl,
  T fake, {
  String? instanceName,
}) async {
  if (sl.isRegistered<T>(instanceName: instanceName)) {
    await sl.unregister<T>(instanceName: instanceName);
  }
  sl.registerSingleton<T>(fake, instanceName: instanceName);
}
