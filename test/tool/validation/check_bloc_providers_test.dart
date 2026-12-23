import 'dart:io';

import 'package:test/test.dart';

import '../../../tool/validation/check_bloc_providers.dart';

void main() {
  late Directory repository;

  setUp(() {
    repository = Directory.systemTemp.createTempSync('check_bloc_providers_');
  });

  tearDown(() => repository.deleteSync(recursive: true));

  void write(String path, String contents) {
    File('${repository.path}/$path')
      ..createSync(recursive: true)
      ..writeAsStringSync(contents);
  }

  const screen =
      'modules/client_x/lib/src/features/a/presentation/screens/a_screen.dart';

  test('allows a screen to create its own Bloc', () {
    write(screen, 'BlocProvider(create: (_) => ABloc(), child: View());\n');

    expect(blocProviderViolations(repository), isEmpty);
  });

  test('allows a widget, a tab route and BlocProvider.value', () {
    write(
      'modules/client_x/lib/src/features/a/presentation/widgets/a_widget.dart',
      'BlocProvider<ABloc>(create: (_) => ABloc(), child: View());\n',
    );
    write(
      'modules/client_x/lib/src/common/config/router/a_tab_router.dart',
      'BlocProvider(create: (_) => TabBloc(), child: View());\n',
    );
    write(
      'modules/client_x/lib/src/common/presentation/helpers/sheet.dart',
      'BlocProvider.value(value: bloc, child: View());\n',
    );

    expect(blocProviderViolations(repository), isEmpty);
  });

  test('allows a scope to provide the Blocs above the app', () {
    for (final bloc in appLevelBlocs) {
      write(
        'apps/client_app/lib/src/${bloc.toLowerCase()}_scope.dart',
        'MultiBlocProvider(providers: [\n'
            '  BlocProvider(create: (_) => $bloc()),\n'
            '], child: child);\n',
      );
    }

    expect(blocProviderViolations(repository), isEmpty);
  });

  test('allows the scope of a module to provide its Bloc above the app', () {
    write(
      'modules/client_x/lib/src/features/a/presentation/widgets/a_scope.dart',
      'BlocProvider(create: (_) => NotificationBadgeBloc(), child: child);\n',
    );

    expect(blocProviderViolations(repository), isEmpty);
  });

  test('rejects another Bloc provided by a scope or the app', () {
    write(
      'modules/client_x/lib/src/features/a/presentation/widgets/a_scope.dart',
      'BlocProvider(create: (_) => ABloc(), child: child);\n',
    );
    write(
      'apps/client_app/lib/src/app.dart',
      'BlocProvider<BBloc>(create: (_) => sl(), child: child);\n',
    );

    const app = 'apps/client_app/lib/src/app.dart';
    const scope =
        'modules/client_x/lib/src/features/a/presentation/widgets/a_scope.dart';
    final notAllowed =
        'is provided by a scope or the app but is not one of '
        '${appLevelBlocs.join(', ')}';
    expect(
      blocProviderViolations(repository),
      [
        '$app: BBloc $notAllowed',
        '$scope: ABloc $notAllowed',
      ],
    );
  });

  test('holds BlocProvider.value in a scope to the same list', () {
    const scope = 'apps/client_app/lib/src/a_scope.dart';
    write(
      scope,
      'BlocProvider<UserBloc>.value(value: a, child: c);\n'
      'BlocProvider<ABloc>.value(value: b, child: c);\n'
      'BlocProvider.value(value: unnamed, child: c);\n',
    );

    final notAllowed =
        'is provided by a scope or the app but is not one of '
        '${appLevelBlocs.join(', ')}';
    expect(blocProviderViolations(repository), ['$scope: ABloc $notAllowed']);
  });

  test('rejects an app-level Bloc created outside its scope', () {
    write(screen, 'BlocProvider(create: (_) => UserBloc(), child: View());\n');

    expect(blocProviderViolations(repository), [
      '$screen: UserBloc is an app-level Bloc and must be created by its scope',
    ]);
  });

  test('rejects a Bloc provided outside a screen, widget or tab route', () {
    const path = 'modules/client_x/lib/src/common/config/router/a_router.dart';
    write(path, 'BlocProvider(create: (_) => ABloc(), child: child);\n');

    expect(blocProviderViolations(repository), [
      '$path: ABloc is provided outside a screen, a widget or a tab route',
    ]);
  });

  test('ignores comments, generated files and test folders', () {
    write(
      'modules/client_x/lib/src/common/a.dart',
      '// BlocProvider(create: (_) => ABloc())\n',
    );
    write(
      'modules/client_x/lib/src/common/a.g.dart',
      'BlocProvider(create: (_) => ABloc());\n',
    );
    write(
      'modules/client_x/test/a_test.dart',
      'BlocProvider(create: (_) => ABloc());\n',
    );

    expect(blocProviderViolations(repository), isEmpty);
  });
}
