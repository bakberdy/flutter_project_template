import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:project_lints/project_lints.dart';
import 'package:test/test.dart';

const _contract = '''
class Either<L, R> {}

class Failure {}

typedef FutureEither<T> = Future<Either<Failure, T>>;
typedef StreamEither<T> = Stream<Either<Failure, T>>;

abstract interface class ThingRepository {
  FutureEither<int> read();
  Either<Failure, int> get cached;
  StreamEither<int> watch();
  Future<Either<Failure, int>> spelledOut();
  Future<void> write();
  bool get isReady;
  Stream<int> changes();
}

class Helper {
  Future<void> run() async {}
}
''';

const _inMemory = '''
class Either<L, R> {}

class Failure {}

typedef FutureEither<T> = Future<Either<Failure, T>>;

abstract interface class HeldRepository {
  int? get current;
  Stream<int?> get changes;
  void hold(int value);
}

abstract interface class MixedRepository {
  int? get current;
  void hold(int value);
  Future<void> write();
  Stream<int> changes();
}
''';

void main() {
  test(
    'exempts in-memory members and a repository with none asynchronous',
    () async {
      final harness = _ContractFileTest()..setUp();
      addTearDown(harness.tearDown);
      await harness.assertDiagnostics(_inMemory, [
        harness.lint(_inMemory.indexOf('write'), 5),
        harness.lint(_inMemory.lastIndexOf('changes'), 7),
      ]);
    },
  );

  test('reports members that do not return Either', () async {
    final harness = _ContractFileTest()..setUp();
    addTearDown(harness.tearDown);
    await harness.assertDiagnostics(_contract, [
      harness.lint(_contract.indexOf('write'), 5),
      harness.lint(_contract.indexOf('changes'), 7),
    ]);
  });

  test('ignores files outside contract directories', () async {
    final harness = _DataFileTest()..setUp();
    addTearDown(harness.tearDown);
    await harness.assertNoDiagnostics(_contract);
  });

  test('finds contract paths', () {
    bool isContract(String path) => EitherContractsRule.isContractFile(path);
    expect(isContract('/m/lib/src/f/domain/repositories/a.dart'), isTrue);
    expect(isContract('/m/lib/src/f/domain/gateways/a.dart'), isTrue);
    expect(isContract('/m/lib/src/domain/a_sync.dart'), isTrue);
    expect(isContract('/m/lib/src/repositories/guest/a_store.dart'), isTrue);
    expect(isContract('/m/lib/src/f/domain/usecases/a.dart'), isFalse);
    expect(isContract('/m/lib/src/f/domain/entities/a.dart'), isFalse);
    expect(isContract('/m/lib/src/f/data/repositories/a.dart'), isFalse);
  });
}

class _ContractFileTest extends AnalysisRuleTest {
  @override
  String get testFileName => 'src/x/domain/repositories/thing_repository.dart';

  @override
  void setUp() {
    rule = EitherContractsRule();
    super.setUp();
  }
}

class _DataFileTest extends AnalysisRuleTest {
  @override
  String get testFileName => 'src/x/data/repositories/thing_repository.dart';

  @override
  void setUp() {
    rule = EitherContractsRule();
    super.setUp();
  }
}
