import 'dart:async';

import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

/// A `GetItHelper` that registers only the [types] it is given, as a build
/// of the given environment would: a test runs a module's generated `init`
/// with it to see which implementation that build gets, without starting
/// the rest of the module.
///
/// ```dart
/// final sl = GetIt.asNewInstance();
/// await ClientNotificationsPackageModule().init(
///   SelectiveGetItHelper(sl, MobileServices.noGms.name, {PushRepository}),
/// );
/// expect(sl<PushRepository>(), isA<UnavailablePushRepositoryImpl>());
/// ```
class SelectiveGetItHelper extends GetItHelper {
  SelectiveGetItHelper(super.getIt, String super.environment, this.types);

  /// The types registered; every other registration is skipped.
  final Set<Type> types;

  bool _skips<T>() => !types.contains(T);

  @override
  void singleton<T extends Object>(
    FactoryFunc<T> factoryFunc, {
    String? instanceName,
    bool? signalsReady,
    Set<String>? registerFor,
    DisposingFunc<T>? dispose,
  }) {
    if (_skips<T>()) return;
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
    if (_skips<T>()) return;
    super.lazySingleton<T>(
      factoryFunc,
      instanceName: instanceName,
      registerFor: registerFor,
      dispose: dispose,
    );
  }

  @override
  Future<void> lazySingletonAsync<T extends Object>(
    FactoryFuncAsync<T> factoryFunc, {
    String? instanceName,
    bool preResolve = false,
    Set<String>? registerFor,
    DisposingFunc<T>? dispose,
  }) {
    if (_skips<T>()) return Future<void>.value();
    return super.lazySingletonAsync<T>(
      factoryFunc,
      instanceName: instanceName,
      preResolve: preResolve,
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
    if (_skips<T>()) return;
    super.factory<T>(
      factoryFunc,
      instanceName: instanceName,
      registerFor: registerFor,
    );
  }

  @override
  void factoryParam<T extends Object, P1, P2>(
    FactoryFuncParam<T, P1, P2> factoryFunc, {
    String? instanceName,
    Set<String>? registerFor,
  }) {
    if (_skips<T>()) return;
    super.factoryParam<T, P1, P2>(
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
    if (_skips<T>()) return Future<void>.value();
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
