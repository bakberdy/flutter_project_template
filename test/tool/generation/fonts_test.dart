import 'dart:io';

import 'package:test/test.dart';

import '../../../tool/generation/src/fonts.dart';
import '../../../tool/generation/src/outputs.dart';
import '../support/workspace_fixture.dart';

const _source = 'config/design/fonts';
const _target = 'modules/design_system/assets/fonts';

void main() {
  late Directory workspace;
  late Directory root;

  setUpAll(() async {
    workspace = await workspaceRoot();
  });

  setUp(() {
    root = Directory.systemTemp.createTempSync('fonts_');
    copyPaths(workspace, root, [
      _source,
      _target,
      'modules/design_system/pubspec.yaml',
    ]);
  });

  tearDown(() => root.deleteSync(recursive: true));

  List<Output> generate() => fontOutputs(root, const []);

  List<Output> stale() => [
    for (final output in generate())
      if (!output.isCurrent(root)) output,
  ];

  File file(String path) => File('${root.path}/$path');

  test('the committed copies equal the sources', () {
    final outputs = fontOutputs(workspace, const []);

    expect(outputs, isNotEmpty);
    expect(outputs.every((output) => output.isCurrent(workspace)), isTrue);
  });

  test('copies every source file, keeping the relative path', () {
    final paths = generate().map((output) => output.path).toList();

    expect(paths, contains('$_target/Roboto/Roboto-Regular.ttf'));
    expect(paths, contains('$_target/Roboto/OFL.txt'));
    expect(stale(), isEmpty);
  });

  test('a missing copy is stale and writing restores it', () {
    file('$_target/Roboto/Roboto-Medium.ttf').deleteSync();

    final output = stale().single;
    expect(output.path, '$_target/Roboto/Roboto-Medium.ttf');
    output.write(root);
    expect(stale(), isEmpty);
  });

  test('a copy that differs from its source is stale', () {
    file('$_target/Roboto/Roboto-Regular.ttf').writeAsBytesSync([1, 2, 3]);

    final output = stale().single;
    expect(output.path, '$_target/Roboto/Roboto-Regular.ttf');
    output.write(root);
    expect(
      file('$_target/Roboto/Roboto-Regular.ttf').readAsBytesSync(),
      file('$_source/Roboto/Roboto-Regular.ttf').readAsBytesSync(),
    );
  });

  test('a new source file is copied', () {
    file('$_source/Roboto/Extra.ttf').writeAsBytesSync([9, 9]);

    final output = stale().single;
    expect(output.path, '$_target/Roboto/Extra.ttf');
    output.write(root);
    expect(file('$_target/Roboto/Extra.ttf').readAsBytesSync(), [9, 9]);
  });

  test('an extra copy without a source is stale and writing deletes it', () {
    file('$_target/Roboto/Old.ttf').writeAsBytesSync([1]);

    final output = stale().single;
    expect(output.path, '$_target/Roboto/Old.ttf');
    output.write(root);
    expect(file('$_target/Roboto/Old.ttf').existsSync(), isFalse);
    expect(stale(), isEmpty);
  });

  test('hidden files are not fonts', () {
    file('$_target/Roboto/.DS_Store').writeAsBytesSync([1]);
    file('$_source/Roboto/.DS_Store').writeAsBytesSync([2]);

    expect(stale(), isEmpty);
  });

  test('fails when the source folder is missing', () {
    Directory('${root.path}/$_source').deleteSync(recursive: true);

    expect(
      generate,
      throwsA(
        isA<ConfigException>().having(
          (e) => e.message,
          'message',
          contains('Missing directory $_source'),
        ),
      ),
    );
  });

  test('fails when the pubspec lists a font that has no source', () {
    file('$_source/Roboto/Roboto-Medium.ttf').deleteSync();

    expect(
      generate,
      throwsA(
        isA<ConfigException>().having(
          (e) => e.message,
          'message',
          allOf(
            contains('assets/fonts/Roboto/Roboto-Medium.ttf'),
            contains('does not exist'),
          ),
        ),
      ),
    );
  });
}
