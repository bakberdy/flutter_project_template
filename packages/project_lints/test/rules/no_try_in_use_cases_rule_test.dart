import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:project_lints/project_lints.dart';
import 'package:test/test.dart';

const _withTry = '''
Future<int> read() async {
  try {
    return 1;
  } on Object {
    return 0;
  }
}
''';

void main() {
  test('rejects try in a use case', () async {
    final harness = _UseCaseFileTest()..setUp();
    addTearDown(harness.tearDown);
    await harness.assertDiagnostics(_withTry, [harness.lint(29, 3)]);
  });

  test('allows try outside domain/usecases', () async {
    final harness = _DataFileTest()..setUp();
    addTearDown(harness.tearDown);
    await harness.assertNoDiagnostics(_withTry);
  });

  test('finds use case paths', () {
    expect(
      NoTryInUseCasesRule.isUseCaseFile(
        '/m/lib/src/features/x/domain/usecases/load_x_use_case.dart',
      ),
      isTrue,
    );
    expect(
      NoTryInUseCasesRule.isUseCaseFile(
        '/m/lib/src/features/x/data/repositories/x_repository_impl.dart',
      ),
      isFalse,
    );
  });
}

class _UseCaseFileTest extends AnalysisRuleTest {
  @override
  String get testFileName => 'src/x/domain/usecases/load_x_use_case.dart';

  @override
  void setUp() {
    rule = NoTryInUseCasesRule();
    super.setUp();
  }
}

class _DataFileTest extends AnalysisRuleTest {
  @override
  String get testFileName => 'src/x/data/repositories/x_repository_impl.dart';

  @override
  void setUp() {
    rule = NoTryInUseCasesRule();
    super.setUp();
  }
}
