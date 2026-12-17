import 'dart:io';
import 'dart:isolate';

import 'package:test/test.dart';
import 'package:yaml/yaml.dart';

/// An operation that answers with more than one 2xx status (for example 201
/// for a new case and 200 for the existing one) must not be called through a
/// client generated in the default `first_success` mode: swagger_parser
/// accepts only the lowest 2xx there, so Dio turns the other success into an
/// error (QA C-02). Such an operation goes into its own slice generated with
/// `response_mode: all_statuses`, or its generated method stays unused.
void main() {
  late Directory workspace;

  setUpAll(() async {
    workspace = await _workspaceRoot();
  });

  test(
    'no first_success client method with several 2xx statuses is called',
    () {
      expect(violations(workspace), isEmpty);
    },
  );

  test('the invitation spam report is generated in all_statuses mode', () {
    final inputs = _inputs(
      Directory('${workspace.path}/modules/client_events'),
    );
    final spam = inputs.singleWhere(
      (input) => input.schema.endsWith('invitation_spam_report.yaml'),
    );
    expect(spam.allStatuses, isTrue);
    expect(
      _multiSuccess(spam.schemaFile).map((op) => op.operationId),
      ['reports_create_invitation_spam_report'],
    );
  });

  group('fixtures', () {
    late Directory fixture;

    setUp(() {
      fixture = Directory.systemTemp.createTempSync('multi_success_');
    });

    tearDown(() => fixture.deleteSync(recursive: true));

    void module({required bool allStatuses, required bool called}) {
      Directory('${fixture.path}/modules/client_x/openapi')
          .createSync(recursive: true);
      Directory('${fixture.path}/modules/client_x/lib/src')
          .createSync(recursive: true);
      File('${fixture.path}/modules/client_x/swagger_parser.yaml')
          .writeAsStringSync(
            '''
swagger_parser:
  inputs:
    a:
      schema_path: openapi/a.yaml
      output_directory: lib/src/data/api
${allStatuses ? '      generation:\n        response_mode: all_statuses\n' : ''}''',
          );
      File('${fixture.path}/modules/client_x/openapi/a.yaml')
          .writeAsStringSync('''
paths:
  /v1/things:
    post:
      operationId: things_create_thing
      responses:
        '201': {description: created}
        '200': {description: existing}
''');
      File('${fixture.path}/modules/client_x/lib/src/use.dart')
          .writeAsStringSync(
            called
                ? 'final x = api.things.thingsCreateThing();\n'
                : 'final x = 1;\n',
          );
    }

    test('a call of a first_success method with two 2xx is reported', () {
      module(allStatuses: false, called: true);

      expect(violations(fixture), hasLength(1));
    });

    test('an all_statuses slice or an unused method is accepted', () {
      module(allStatuses: true, called: true);
      expect(violations(fixture), isEmpty);

      module(allStatuses: false, called: false);
      expect(violations(fixture), isEmpty);
    });
  });
}

class _Input {
  _Input(this.module, this.schema, this.output, this.allStatuses);

  final Directory module;
  final String schema;
  final String output;
  final bool allStatuses;

  File get schemaFile => File('${module.path}/$schema');
}

class _Operation {
  _Operation(this.operationId, this.path);

  final String operationId;
  final String path;

  String get method => operationId.replaceAllMapped(
    RegExp('_([a-z0-9])'),
    (match) => (match[1] ?? '').toUpperCase(),
  );
}

/// Lines such as `<module>: <method> (<schema>)` for each call of a
/// multi-success operation through a first_success client.
List<String> violations(Directory workspace) {
  final result = <String>[];
  final modules = Directory('${workspace.path}/modules');
  for (final module in modules.listSync().whereType<Directory>()) {
    for (final input in _inputs(module)) {
      if (input.allStatuses || !input.schemaFile.existsSync()) continue;
      for (final op in _multiSuccess(input.schemaFile)) {
        final call = RegExp('\\.${op.method}\\(');
        final generated = '${module.path}/${input.output}/';
        for (final file
            in Directory('${module.path}/lib')
                .listSync(recursive: true)
                .whereType<File>()
                .where((f) => f.path.endsWith('.dart'))) {
          if (file.path.startsWith(generated)) continue;
          if (call.hasMatch(file.readAsStringSync())) {
            result.add('${file.path}: ${op.method} has several 2xx');
          }
        }
      }
    }
  }
  return result;
}

List<_Input> _inputs(Directory module) {
  final config = File('${module.path}/swagger_parser.yaml');
  if (!config.existsSync()) return const [];
  final root = loadYaml(config.readAsStringSync()) as YamlMap;
  final parser = root['swagger_parser'] as YamlMap?;
  final inputs = parser?['inputs'] as YamlMap?;
  if (inputs == null) return const [];
  final shared = parser?['generation'] as YamlMap?;
  return [
    for (final entry in inputs.values.cast<YamlMap>())
      _Input(
        module,
        entry['schema_path'] as String,
        entry['output_directory'] as String,
        ((entry['generation'] as YamlMap?)?['response_mode'] ??
                shared?['response_mode']) ==
            'all_statuses',
      ),
  ];
}

List<_Operation> _multiSuccess(File schema) {
  final root = loadYaml(schema.readAsStringSync()) as YamlMap;
  final paths = root['paths'] as YamlMap? ?? YamlMap();
  return [
    for (final path in paths.entries)
      for (final item in (path.value as YamlMap).entries)
        if (item.value is YamlMap &&
            (item.value as YamlMap)['responses'] is YamlMap &&
            ((item.value as YamlMap)['responses'] as YamlMap).keys
                    .where((code) => RegExp(r'^2\d\d$').hasMatch('$code'))
                    .length >
                1)
          _Operation(
            (item.value as YamlMap)['operationId'] as String,
            '${path.key}',
          ),
  ];
}

Future<Directory> _workspaceRoot() async {
  final config = await Isolate.packageConfig;
  var dir = config == null
      ? Directory.current.absolute
      : File.fromUri(config).parent;
  while (true) {
    final pubspec = File('${dir.path}/pubspec.yaml');
    if (pubspec.existsSync() &&
        RegExp(
          '^workspace:',
          multiLine: true,
        ).hasMatch(pubspec.readAsStringSync())) {
      return dir;
    }
    final parent = dir.parent;
    if (parent.path == dir.path) {
      throw StateError('Workspace root not found');
    }
    dir = parent;
  }
}
