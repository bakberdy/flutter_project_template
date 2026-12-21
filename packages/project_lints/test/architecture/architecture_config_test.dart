import 'package:project_lints/project_lints.dart';
import 'package:test/test.dart';

void main() {
  group('ArchitectureConfigParser', () {
    test('rejects an unknown group in allow.groups', () {
      final result = ArchitectureConfigParser().parse(
        _architecture(allowedGroups: ['missing']),
      );

      expect(result.config, isNull);
      expect(
        result.violations.map((violation) => violation.message),
        contains('Unknown group "missing".'),
      );
    });

    test('rejects an unknown module inside a group', () {
      final result = ArchitectureConfigParser().parse(
        _architecture(groupModules: ['core', 'missing']),
      );

      expect(result.config, isNull);
      expect(
        result.violations.map((violation) => violation.message),
        contains('Unknown module "missing".'),
      );
    });

    test('reports malformed YAML', () {
      final result = ArchitectureConfigParser().parse('version: [');

      expect(result.config, isNull);
      expect(result.violations, hasLength(1));
      expect(result.violations.single.message, startsWith('Invalid YAML:'));
    });

    test('reads a module feature map', () {
      final result = ArchitectureConfigParser().parse(
        _architecture(
          features: '''
    features:
      sign_in_with_provider: []
      sign_in_with_password:
      sign_in: [sign_in_with_provider, sign_in_with_password]
''',
        ),
      );

      expect(result.violations, isEmpty);
      expect(result.config?.modules['core']?.features, {
        'sign_in': ['sign_in_with_provider', 'sign_in_with_password'],
        'sign_in_with_password': <String>[],
        'sign_in_with_provider': <String>[],
      });
    });

    test('defaults to no features', () {
      final result = ArchitectureConfigParser().parse(_architecture());

      expect(result.config?.modules['core']?.features, isEmpty);
    });

    test('rejects an unknown feature dependency', () {
      final result = ArchitectureConfigParser().parse(
        _architecture(
          features: '''
    features:
      sign_in: [missing]
''',
        ),
      );

      expect(result.config, isNull);
      expect(
        result.violations.map((violation) => violation.message),
        contains('Unknown feature "missing".'),
      );
    });

    test('rejects a feature that depends on itself', () {
      final result = ArchitectureConfigParser().parse(
        _architecture(
          features: '''
    features:
      sign_in: [sign_in]
''',
        ),
      );

      expect(
        result.violations.map((violation) => violation.message),
        contains('A feature cannot depend on itself.'),
      );
    });

    test('rejects a loop between features', () {
      final result = ArchitectureConfigParser().parse(
        _architecture(
          features: '''
    features:
      first: [second]
      second: [third]
      third: [first]
''',
        ),
      );

      expect(result.config, isNull);
      expect(
        result.violations.map((violation) => violation.message),
        contains(
          'Feature dependencies form a loop: '
          'first -> second -> third -> first.',
        ),
      );
    });
  });
}

String _architecture({
  List<String> groupModules = const ['core'],
  List<String> allowedGroups = const [],
  String features = '',
}) {
  final groupModuleYaml = groupModules
      .map((module) => '    - $module')
      .join('\n');
  final allowedGroupYaml = allowedGroups.isEmpty
      ? '      groups: []'
      : '      groups:\n'
            '${allowedGroups.map((group) => '        - $group').join('\n')}';
  return '''
version: 1
groups:
  core:
$groupModuleYaml
modules:
  core:
    path: modules/core
    allow:
$allowedGroupYaml
$features
rules:
  dependencies:
    enabled: true
  imports:
    enabled: true
  relative_imports:
    enabled: false
  circular_dependencies:
    enabled: false
''';
}
