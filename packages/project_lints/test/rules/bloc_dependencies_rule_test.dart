import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:project_lints/project_lints.dart';
import 'package:test/test.dart';

void main() {
  late _Test harness;

  setUp(() => harness = _Test()..setUp());
  tearDown(() => harness.tearDown());

  test('allows a Bloc that depends on a use case', () async {
    await harness.assertNoDiagnostics('''
import 'package:test/src/features/x/domain/usecases/load_x_use_case.dart';

class Bloc<E, S> {}

class XBloc extends Bloc<Object, int> {
  XBloc(this._load);

  final LoadXUseCase _load;
}
''');
  });

  test('rejects a Bloc that depends on a repository', () async {
    await harness.assertDiagnostics(
      '''
import 'package:test/src/features/x/domain/repositories/x_repository.dart';

class Bloc<E, S> {}

class XBloc extends Bloc<Object, int> {
  XBloc(this._repository);

  final XRepository _repository;
}
''',
      [harness.lint(146, 16), harness.lint(168, 30)],
    );
  });

  test('rejects a Bloc that depends on a data source', () async {
    await harness.assertDiagnostics(
      '''
import 'package:test/src/features/x/data/datasources/x_data_source.dart';

class Bloc<E, S> {}

class XBloc extends Bloc<Object, int> {
  XBloc({required XDataSource source}) : _source = source;

  final XDataSource _source;
}
''',
      [harness.lint(145, 27), harness.lint(198, 26)],
    );
  });

  test('rejects analytics tracking in a Bloc', () async {
    await harness.assertDiagnostics(
      '''
class Bloc<E, S> {}

class Analytics {
  static void track(String name) {}
}

class XBloc extends Bloc<Object, int> {
  void load() => Analytics.track('x');
}
''',
      [harness.lint(135, 20)],
    );
  });

  test('ignores classes that are not Blocs', () async {
    await harness.assertNoDiagnostics('''
import 'package:test/src/features/x/domain/repositories/x_repository.dart';

class LoadXUseCase {
  LoadXUseCase(this._repository);

  final XRepository _repository;
}
''');
  });
}

class _Test extends AnalysisRuleTest {
  @override
  String get testFileName => 'src/features/x/presentation/blocs/x_bloc.dart';

  @override
  void setUp() {
    rule = BlocDependenciesRule();
    super.setUp();
    newFile(
      '$testPackageLibPath/src/features/x/domain/usecases/load_x_use_case.dart',
      'class LoadXUseCase {}',
    );
    newFile(
      '$testPackageLibPath/src/features/x/domain/repositories/x_repository.dart',
      'abstract interface class XRepository {}',
    );
    newFile(
      '$testPackageLibPath/src/features/x/data/datasources/x_data_source.dart',
      'abstract interface class XDataSource {}',
    );
  }
}
