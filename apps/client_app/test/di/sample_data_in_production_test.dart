import 'dart:io';

import 'package:client_app/di/di.dart';
import 'package:client_auth/client_auth.dart';
import 'package:client_notifications/client_notifications.dart';
import 'package:client_preferences/client_preferences.dart';
import 'package:client_profile/client_profile.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart' show GetItHelper;
import 'package:shared_preferences/shared_preferences.dart';

/// The template answers every remote data source from memory. A production
/// build must not start like that unless the configuration says so, and the
/// list of data sources the guard looks at must hold every sample there is.
void main() {
  late GetIt container;

  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    // The in-memory implementation of the plugin.
    SharedPreferences.setMockInitialValues(<String, Object>{});
    container = GetIt.asNewInstance();
    final helper = GetItHelper(container);
    await CorePackageModule().init(helper);
    await ClientAuthPackageModule().init(helper);
    await ClientProfilePackageModule().init(helper);
    await ClientPreferencesPackageModule().init(helper);
    await ClientNotificationsPackageModule().init(helper);
  });

  tearDown(() => container.reset());

  void guard({required bool production, required bool allowed}) =>
      ensureNoSampleDataInProduction(
        container,
        remoteDataSources: appRemoteDataSources,
        isProduction: production,
        allowSampleData: allowed,
      );

  test('a production build with a sample data source fails at once, and says '
      'how to go on', () {
    expect(
      () => guard(production: true, allowed: false),
      throwsA(
        isA<SampleDataInProductionError>().having(
          (e) => e.toString(),
          'message',
          allOf(contains('ALLOW_SAMPLE_DATA'), contains('Sample')),
        ),
      ),
    );
  });

  test('a production build that allows sample data starts', () {
    expect(() => guard(production: true, allowed: true), returnsNormally);
  });

  test('a build that is not production starts with sample data', () {
    expect(() => guard(production: false, allowed: false), returnsNormally);
  });

  test('a production build with its own data sources starts', () async {
    // What a real backend does: every sample is replaced.
    for (final type in appRemoteDataSources) {
      if (container.isRegistered<Object>(type: type)) {
        await container.unregister<Object>(
          instance: container<Object>(type: type),
        );
      }
    }
    expect(() => guard(production: true, allowed: false), returnsNormally);
  });

  test('the list holds every sample data source of the modules', () {
    final listed = {
      for (final type in appRemoteDataSources)
        if (container.isRegistered<Object>(type: type))
          container<Object>(type: type).runtimeType.toString(),
    };
    final declared = _sampleClassesUnder(_modulesDirectory());

    expect(declared, isNotEmpty);
    expect(
      declared.difference(listed),
      isEmpty,
      reason:
          'A sample data source is missing from the data-source list of its '
          'module (`<module>_data_sources.dart`), so the production guard '
          'would not see it.',
    );
  });
}

/// The names of the classes under [root] that implement `SampleDataSource`,
/// read from the source files of the modules.
Set<String> _sampleClassesUnder(Directory root) {
  final declaration = RegExp(
    r'class\s+(\w+)[^{]*?\bimplements\b[^{]*?\bSampleDataSource\b',
    dotAll: true,
  );
  return {
    for (final entity in root.listSync(recursive: true))
      if (entity is File &&
          entity.path.endsWith('.dart') &&
          entity.path.contains('/lib/') &&
          !entity.path.contains('/test/') &&
          !entity.path.contains('modules/core/') &&
          !entity.path.endsWith('.g.dart') &&
          !entity.path.endsWith('.module.dart'))
        for (final match in declaration.allMatches(entity.readAsStringSync()))
          '${match[1]}',
  };
}

/// The `modules` folder of the repository, found from the folder the tests
/// run in (the package or the repository root).
Directory _modulesDirectory() {
  var dir = Directory.current.absolute;
  while (!Directory('${dir.path}/modules/core').existsSync()) {
    final parent = dir.parent;
    if (parent.path == dir.path) throw StateError('No modules folder found.');
    dir = parent;
  }
  return Directory('${dir.path}/modules');
}
