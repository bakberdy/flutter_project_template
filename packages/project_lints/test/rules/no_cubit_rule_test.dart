import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:project_lints/project_lints.dart';
import 'package:test/test.dart';

void main() {
  test('rejects a class that extends Cubit', () async {
    final harness = _Test()..setUp();
    addTearDown(harness.tearDown);
    await harness.assertDiagnostics(
      '''
class Cubit<S> {}

class CounterCubit extends Cubit<int> {}
''',
      [harness.lint(46, 10)],
    );
  });

  test('rejects a class that extends a Cubit subclass', () async {
    final harness = _Test()..setUp();
    addTearDown(harness.tearDown);
    await harness.assertDiagnostics(
      '''
class Cubit<S> {}

class BaseCubit extends Cubit<int> {}

class CounterCubit extends BaseCubit {}
''',
      [harness.lint(43, 10), harness.lint(85, 9)],
    );
  });

  test('allows a Bloc', () async {
    final harness = _Test()..setUp();
    addTearDown(harness.tearDown);
    await harness.assertNoDiagnostics('''
class Bloc<E, S> {}

class CounterBloc extends Bloc<Object, int> {}
''');
  });
}

class _Test extends AnalysisRuleTest {
  @override
  String get testFileName => 'src/features/x/presentation/blocs/counter.dart';

  @override
  void setUp() {
    rule = NoCubitRule();
    super.setUp();
  }
}
