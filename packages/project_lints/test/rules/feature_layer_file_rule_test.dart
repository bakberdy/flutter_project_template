import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:project_lints/project_lints.dart';
import 'package:test/test.dart';

void main() {
  group('domain layer file', () {
    late _Test harness;

    setUp(
      () => harness = _Test('src/features/otp/domain/otp_domain.dart')..setUp(),
    );
    tearDown(() => harness.tearDown());

    test('allows use cases and entities exported with show', () async {
      await harness.assertNoDiagnostics('''
export 'usecases/verify_use_case.dart' show VerifyUseCase;
export 'package:test/src/features/otp/domain/entities/code.dart' show Code;
''');
    });

    test('rejects an export without show', () async {
      await harness.assertDiagnostics(
        "export 'usecases/verify_use_case.dart';\n",
        [
          harness.lint(0, 39, messageContainsAll: ['show']),
        ],
      );
    });

    test('rejects an export of a repository', () async {
      await harness.assertDiagnostics(
        "export 'repositories/otp_repository.dart' show OtpRepository;\n",
        [
          harness.lint(7, 34, messageContainsAll: ['may export only']),
        ],
      );
    });

    test('rejects an export from another feature', () async {
      await harness.assertDiagnostics(
        "export '../../other/domain/entities/thing.dart' show Thing;\n",
        [
          harness.lint(7, 40, messageContainsAll: ['may export only']),
        ],
      );
    });

    test('rejects a declaration', () async {
      await harness.assertDiagnostics('class Extra {}\n', [
        harness.lint(0, 14, messageContainsAll: ['only exports']),
      ]);
    });
  });

  group('presentation layer file', () {
    late _Test harness;

    setUp(
      () => harness = _Test(
        'src/features/otp/presentation/otp_presentation.dart',
      )..setUp(),
    );
    tearDown(() => harness.tearDown());

    test('allows a widget', () async {
      await harness.assertNoDiagnostics(
        "export 'widgets/otp_form.dart' show OtpForm;\n",
      );
    });

    test('rejects a Bloc', () async {
      await harness.assertDiagnostics(
        "export 'blocs/otp_bloc.dart' show OtpBloc;\n",
        [
          harness.lint(7, 21, messageContainsAll: ['widgets']),
        ],
      );
    });
  });

  group('feature barrel', () {
    late _Test harness;

    setUp(() => harness = _Test('src/features/otp/otp.dart')..setUp());
    tearDown(() => harness.tearDown());

    test('is rejected', () async {
      await harness.assertDiagnostics(
        "export 'domain/otp_domain.dart' show VerifyUseCase;\n",
        [
          harness.lint(0, 51, messageContainsAll: ['whole-feature barrel']),
        ],
      );
    });
  });

  test('ignores other files', () {
    expect(
      FeatureLayerFileRule.featureFile(
        '/m/lib/src/features/otp/domain/usecases/verify_use_case.dart',
      ),
      isNull,
    );
  });
}

class _Test extends AnalysisRuleTest {
  _Test(this._file);

  final String _file;

  @override
  String get testFileName => _file;

  @override
  void setUp() {
    rule = FeatureLayerFileRule();
    super.setUp();
    const feature = 'src/features/otp';
    for (final (path, content) in [
      ('domain/usecases/verify_use_case.dart', 'class VerifyUseCase {}'),
      ('domain/entities/code.dart', 'class Code {}'),
      ('domain/repositories/otp_repository.dart', 'class OtpRepository {}'),
      ('domain/otp_domain.dart', "export 'usecases/verify_use_case.dart';"),
      ('presentation/widgets/otp_form.dart', 'class OtpForm {}'),
      ('presentation/blocs/otp_bloc.dart', 'class OtpBloc {}'),
    ]) {
      newFile('$testPackageLibPath/$feature/$path', content);
    }
    newFile(
      '$testPackageLibPath/src/features/other/domain/entities/thing.dart',
      'class Thing {}',
    );
  }
}
