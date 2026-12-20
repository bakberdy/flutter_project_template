import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:project_lints/project_lints.dart';
import 'package:test/test.dart';

void main() {
  late _CrossFeatureImportRuleTest testHarness;

  setUp(() {
    testHarness = _CrossFeatureImportRuleTest()..setUp();
  });
  tearDown(() => testHarness.tearDown());

  test(
    'allows an import from the same feature',
    () => testHarness.allowsImportFromSameFeature(),
  );
  test(
    'allows presentation to import the domain file of a dependency',
    () => testHarness.allowsPresentationToImportDomainFile(),
  );
  test(
    'allows presentation to import the presentation file of a dependency',
    () => testHarness.allowsPresentationToImportPresentationFile(),
  );
  test(
    'rejects an import from an undeclared feature',
    () => testHarness.rejectsUndeclaredFeature(),
  );
  test(
    'rejects a relative import from an undeclared feature',
    () => testHarness.rejectsRelativeImportFromUndeclaredFeature(),
  );
  test(
    'rejects a deep import from a declared feature',
    () => testHarness.rejectsDeepImport(),
  );
  test(
    'rejects domain importing the presentation file',
    () => testHarness.rejectsDomainImportingPresentationFile(),
  );
  test(
    'rejects data importing any feature',
    () => testHarness.rejectsDataImport(),
  );
}

class _CrossFeatureImportRuleTest extends AnalysisRuleTest {
  String _testFile = 'src/features/sign_in/presentation/screen.dart';

  @override
  String get testFileName => _testFile;

  @override
  void setUp() {
    rule = CrossFeatureImportRule(policyResolver: (_) => _policy());
    super.setUp();
    newFile(
      '$testPackageLibPath/src/features/sign_in/profile.dart',
      'class Profile {}',
    );
    newFile(
      '$testPackageLibPath/src/features/sessions/session.dart',
      'class Session {}',
    );
    newFile(
      '$testPackageLibPath/src/features/sign_in_with_otp/domain/'
          'sign_in_with_otp_domain.dart',
      'class Otp {}',
    );
    newFile(
      '$testPackageLibPath/src/features/sign_in_with_otp/domain/usecases/'
          'verify.dart',
      'class Verify {}',
    );
    newFile(
      '$testPackageLibPath/src/features/sign_in_with_otp/presentation/'
          'sign_in_with_otp_presentation.dart',
      'class OtpForm {}',
    );
  }

  Future<void> allowsImportFromSameFeature() async {
    await assertNoDiagnostics('''
import 'package:test/src/features/sign_in/profile.dart';

Profile? value;
''');
  }

  Future<void> allowsPresentationToImportDomainFile() async {
    await assertNoDiagnostics('''
import 'package:test/src/features/sign_in_with_otp/domain/sign_in_with_otp_domain.dart';

Otp? value;
''');
  }

  Future<void> allowsPresentationToImportPresentationFile() async {
    await assertNoDiagnostics('''
import '../../sign_in_with_otp/presentation/sign_in_with_otp_presentation.dart';

OtpForm? value;
''');
  }

  Future<void> rejectsUndeclaredFeature() async {
    await assertDiagnostics(
      '''
import 'package:test/src/features/sessions/session.dart';

Session? value;
''',
      [
        lint(7, 49, messageContainsAll: ['sign_in', 'not a declared']),
      ],
    );
  }

  Future<void> rejectsRelativeImportFromUndeclaredFeature() async {
    await assertDiagnostics(
      '''
import '../../sessions/session.dart';

Session? value;
''',
      [
        lint(7, 29, messageContainsAll: ['sign_in', 'sessions']),
      ],
    );
  }

  Future<void> rejectsDeepImport() async {
    await assertDiagnostics(
      '''
import 'package:test/src/features/sign_in_with_otp/domain/usecases/verify.dart';

Verify? value;
''',
      [
        lint(7, 72, messageContainsAll: ['only the layer files']),
      ],
    );
  }

  Future<void> rejectsDomainImportingPresentationFile() async {
    _testFile = 'src/features/sign_in/domain/use_case.dart';
    await assertDiagnostics(
      '''
import 'package:test/src/features/sign_in_with_otp/presentation/sign_in_with_otp_presentation.dart';

OtpForm? value;
''',
      [
        lint(7, 92, messageContainsAll: ['domain layer cannot']),
      ],
    );
  }

  Future<void> rejectsDataImport() async {
    _testFile = 'src/features/sign_in/data/repository.dart';
    await assertDiagnostics(
      '''
import 'package:test/src/features/sign_in_with_otp/domain/sign_in_with_otp_domain.dart';

Otp? value;
''',
      [
        lint(7, 80, messageContainsAll: ['data layer cannot']),
      ],
    );
  }
}

ArchitecturePolicy _policy() {
  const groups = <String, GroupConfig>{
    'features': GroupConfig(name: 'features', modules: ['test']),
  };
  const modules = <String, ModuleConfig>{
    'test': ModuleConfig(
      name: 'test',
      path: 'test',
      allowedGroups: [],
      features: {
        'sign_in': ['sign_in_with_otp'],
        'sign_in_with_otp': [],
        'sessions': [],
      },
    ),
  };
  return ArchitecturePolicy(
    repositoryRoot: '/home',
    config: const ArchitectureConfig(
      version: 1,
      groups: groups,
      modules: modules,
      rules: RulesConfig(
        dependencies: DependencyRulesConfig(enabled: true),
        importsEnabled: true,
        relativeImportsEnabled: false,
        circularDependenciesEnabled: false,
      ),
    ),
  );
}
