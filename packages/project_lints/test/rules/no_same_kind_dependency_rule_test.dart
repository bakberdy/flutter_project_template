import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:project_lints/project_lints.dart';
import 'package:test/test.dart';

void main() {
  late _UseCaseTest useCase;
  late _RepositoryTest repository;
  late _DataSourceTest dataSource;
  late _BlocTest bloc;
  late _PlainTest plain;

  setUp(() {
    useCase = _UseCaseTest();
    repository = _RepositoryTest();
    dataSource = _DataSourceTest();
    bloc = _BlocTest();
    plain = _PlainTest();
    for (final harness in [useCase, repository, dataSource, bloc, plain]) {
      harness.setUp();
    }
  });

  tearDown(() async {
    for (final harness in [useCase, repository, dataSource, bloc, plain]) {
      await harness.tearDown();
    }
  });

  group('use case', () {
    test('allows a use case that takes a repository', () async {
      await useCase.assertNoDiagnostics('''
import 'package:test/src/features/x/domain/repositories/x_repository.dart';

class LoadXUseCase {
  LoadXUseCase(this._repository);

  final XRepository _repository;
}
''');
    });

    test('rejects a use case that takes a use case', () async {
      await useCase.assertDiagnostics(
        '''
import 'package:test/src/features/x/domain/usecases/other_use_case.dart';

class LoadXUseCase {
  LoadXUseCase(this._other);

  final OtherUseCase _other;
}
''',
        [useCase.lint(111, 11), useCase.lint(128, 26)],
      );
    });

    test('rejects a use case inside a type argument', () async {
      await useCase.assertDiagnostics(
        '''
import 'package:test/src/features/x/domain/usecases/other_use_case.dart';

class LoadXUseCase {
  final List<OtherUseCase> others = [];
}
''',
        [useCase.lint(98, 37)],
      );
    });
  });

  group('repository', () {
    test('allows a repository that takes a data source', () async {
      await repository.assertNoDiagnostics('''
import 'package:test/src/features/x/data/datasources/x_data_source.dart';

class XRepositoryImpl {
  XRepositoryImpl(this._source);

  final XDataSource _source;
}
''');
    });

    test('rejects a repository that takes a repository', () async {
      await repository.assertDiagnostics(
        '''
import 'package:test/src/features/x/domain/repositories/y_repository.dart';

class XRepositoryImpl {
  XRepositoryImpl(this._other);

  final YRepository _other;
}
''',
        [repository.lint(119, 11), repository.lint(136, 25)],
      );
    });
  });

  group('data source', () {
    test('rejects a data source that takes a data source', () async {
      await dataSource.assertDiagnostics(
        '''
import 'package:test/src/features/x/data/datasources/y_data_source.dart';

class XLocalDataSource {
  XLocalDataSource(this._other);

  final YDataSource _other;
}
''',
        [dataSource.lint(119, 11), dataSource.lint(136, 25)],
      );
    });
  });

  group('Bloc', () {
    test('allows a Bloc that takes a use case', () async {
      await bloc.assertNoDiagnostics('''
import 'package:test/src/features/x/domain/usecases/load_x_use_case.dart';

class Bloc<E, S> {}

class XBloc extends Bloc<Object, int> {
  XBloc(this._load);

  final LoadXUseCase _load;
}
''');
    });

    test('rejects a Bloc that takes a Bloc', () async {
      await bloc.assertDiagnostics(
        '''
class Bloc<E, S> {}

class YBloc extends Bloc<Object, int> {}

class XBloc extends Bloc<Object, int> {
  XBloc(this._other);

  final YBloc _other;
}
''',
        [bloc.lint(111, 11), bloc.lint(128, 19)],
      );
    });
  });

  test('ignores a class outside the four kinds', () async {
    await plain.assertNoDiagnostics('''
class A {}

class B {
  B(this.a);

  final A a;
}
''');
  });
}

class _PlainTest extends AnalysisRuleTest {
  @override
  String get testFileName => 'src/features/x/presentation/widgets/w.dart';

  @override
  void setUp() {
    rule = NoSameKindDependencyRule();
    super.setUp();
  }
}

abstract class _KindTest extends AnalysisRuleTest {
  @override
  void setUp() {
    rule = NoSameKindDependencyRule();
    super.setUp();
    newFile(
      '$testPackageLibPath/src/features/x/domain/usecases/other_use_case.dart',
      'class OtherUseCase {}',
    );
    newFile(
      '$testPackageLibPath/src/features/x/domain/usecases/load_x_use_case.dart',
      'class LoadXUseCase {}',
    );
    newFile(
      '$testPackageLibPath/src/features/x/domain/repositories/x_repository.dart',
      'abstract interface class XRepository {}',
    );
    newFile(
      '$testPackageLibPath/src/features/x/domain/repositories/y_repository.dart',
      'abstract interface class YRepository {}',
    );
    newFile(
      '$testPackageLibPath/src/features/x/data/datasources/x_data_source.dart',
      'abstract interface class XDataSource {}',
    );
    newFile(
      '$testPackageLibPath/src/features/x/data/datasources/y_data_source.dart',
      'abstract interface class YDataSource {}',
    );
  }
}

class _UseCaseTest extends _KindTest {
  @override
  String get testFileName =>
      'src/features/x/domain/usecases/load_x_use_case_under_test.dart';
}

class _RepositoryTest extends _KindTest {
  @override
  String get testFileName =>
      'src/features/x/data/repositories/x_repository_impl.dart';
}

class _DataSourceTest extends _KindTest {
  @override
  String get testFileName =>
      'src/features/x/data/datasources/x_local_data_source.dart';
}

class _BlocTest extends _KindTest {
  @override
  String get testFileName => 'src/features/x/presentation/blocs/x_bloc.dart';
}
