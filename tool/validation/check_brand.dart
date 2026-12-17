import 'dart:convert';
import 'dart:io';

import '../generation/apply_config.dart' show generateOutputs;
import '../generation/src/brand_files.dart' show loadBrandFiles;
import '../generation/src/outputs.dart' show ConfigException;

const _usage = '''
Fail when a brand word appears in the tracked files outside config/.

Usage:
  dart run tool/validation/check_brand.dart [options]

The brand words come from the brand file (the app names, the organization,
the bundle id and the hosts), not from this script. Matching is
case-insensitive and finds a word inside identifiers, file names, strings,
comments, ARB messages, native files, workflows and docs. Any word found, and
any allow-list entry that matches nothing, makes the check exit 1.

The allow-list `config/brand/allow_list.json` names the few brand words that
cannot move because something outside this repository holds them (the backend
contract and its generated clients, real repository and deployment names).
Every entry states its reason and is an exact file path or an exact string;
what it covers is counted as "allowed", never as a finding.

Options:
  --details            List every occurrence (file, line, category). Without
                       it a failing run lists the first 25.
  --brand-file <path>  Brand file to take the words from. Defaults to
                       config/brand/brand.production.json.
  --built <dir>        Scan a build output instead of the sources: every file
                       under <dir> (an unpacked APK, a web build), binary
                       files included, as text runs in ASCII and UTF-16. The
                       allow-list strings apply (an entry bound to a source
                       file also covers the web file copied from it); a hit
                       fails. Repeatable.
  --ignore <suffix>    With --built: skip the files whose path ends with
                       <suffix>, such as /kernel_blob.bin, the debug Dart
                       snapshot that embeds the source text and the absolute
                       path of the checkout; the source scan covers it.
                       Repeatable.
  --forbid-images <dir>
                       With --built: fail when an image file of the build
                       (png, jpg, webp, ico, 1 KB or larger) is byte for byte
                       identical to an image under <dir>, a copy of the real
                       brand's icons, logos and splash images. Images carry no
                       searchable word, so this finds a leftover picture.
                       Repeatable.
  --build-root <dir>   With --built: the folder the build ran in. Its path is
                       blanked out of the text, because compiled code embeds
                       the absolute path of the checkout (a runner's checkout
                       folder carries the repository name), which names where
                       the build ran and not the app. Repeatable.
  --expect <text>      With --built: fail unless <text> appears in the output
                       (for example the name of the dummy brand). Repeatable.
  --root <path>        Repository root. Defaults to auto-detection.
  -h, --help           Show this help.
''';

/// Paths that hold brand values by design and are never scanned.
const _excludedPrefixes = ['config/', 'test/fixtures/brand/'];

/// The allow-list: `config/brand/allow_list.json`.
const _allowListPath = 'config/brand/allow_list.json';

/// One allowed exact string (`value`), optionally only in one exact file
/// (`path`), with the reason it cannot change.
final class AllowedString {
  AllowedString({required this.value, required this.reason, this.path});

  final String value;
  final String reason;
  final String? path;
  int uses = 0;
}

/// One allowed file (`path`, exact): every brand word in it is allowed.
final class AllowedPath {
  AllowedPath({required this.path, required this.reason});

  final String path;
  final String reason;
  int uses = 0;
}

final class AllowList {
  AllowList({this.strings = const [], this.paths = const []});

  final List<AllowedString> strings;
  final List<AllowedPath> paths;

  bool get isEmpty => strings.isEmpty && paths.isEmpty;

  /// Reads the list; a missing file is an empty list. Throws a
  /// [FormatException] naming the problem for anything else that is wrong:
  /// an entry without a reason, a glob or an empty value.
  static AllowList read(File file) {
    if (!file.existsSync()) return AllowList();
    final Object? decoded;
    try {
      decoded = jsonDecode(file.readAsStringSync());
    } on FormatException {
      throw FormatException('Allow-list is not valid JSON: ${file.path}');
    }
    if (decoded is! Map) {
      throw FormatException('Allow-list is not a JSON object: ${file.path}');
    }
    for (final key in decoded.keys) {
      if (key != 'strings' && key != 'paths') {
        throw FormatException('Allow-list has an unknown key "$key".');
      }
    }
    String text(Object? entry, String key, String where) {
      final value = entry is Map ? entry[key] : null;
      if (value is! String || value.trim().isEmpty) {
        throw FormatException('Allow-list $where needs a non-empty "$key".');
      }
      return value;
    }

    final strings = <AllowedString>[];
    for (final (index, entry)
        in ((decoded['strings'] as List?) ?? []).indexed) {
      final where = 'strings[$index]';
      final path = entry is Map ? entry['path'] : null;
      strings.add(
        AllowedString(
          value: text(entry, 'value', where),
          reason: text(entry, 'reason', where),
          path: path == null ? null : text(entry, 'path', where),
        ),
      );
    }
    final paths = <AllowedPath>[];
    for (final (index, entry) in ((decoded['paths'] as List?) ?? []).indexed) {
      final where = 'paths[$index]';
      final path = text(entry, 'path', where);
      if (RegExp(r'[*?\[\]{}]').hasMatch(path) || path.endsWith('/')) {
        throw FormatException(
          'Allow-list $where must be an exact file path, not a pattern or a '
          'folder: $path',
        );
      }
      paths.add(AllowedPath(path: path, reason: text(entry, 'reason', where)));
    }
    return AllowList(strings: strings, paths: paths);
  }
}

/// Parts of the brand values that are not distinctive: a word like `app` in
/// `app.acme` or `kz` in `acme.kz` must never become a brand word.
const _genericParts = {
  'admin',
  'api',
  'app',
  'apps',
  'brand',
  'client',
  'com',
  'config',
  'dev',
  'development',
  'html',
  'http',
  'https',
  'invalid',
  'io',
  'localhost',
  'mobile',
  'net',
  'org',
  'prod',
  'production',
  'staging',
  'test',
  'web',
  'www',
};

/// The brand keys the words are taken from.
const _nameKeys = ['BRAND_APP_NAME', 'BRAND_ADMIN_APP_NAME'];
const _dottedKeys = [
  'BRAND_ORGANIZATION',
  'BRAND_BUNDLE_ID',
  'BRAND_WEB_URL',
  'BRAND_DEEP_LINK_HOSTS',
];

/// The values of these keys are plain text values (not file paths).
const _valueKeys = [..._nameKeys, ..._dottedKeys];

enum BrandCategory {
  identifier('class prefix and identifiers', 'ident'),
  fileName('file names', 'file'),
  string('strings and URLs', 'str'),
  arb('ARB', 'arb'),
  comment('comments', 'cmt'),
  native('native', 'native'),
  workflow('workflows, Fastlane, scripts', 'wf'),
  doc('docs', 'docs'),
  test('tests', 'test'),
  generated('generated code', 'gen');

  const BrandCategory(this.label, this.short);

  final String label;
  final String short;
}

/// One brand word found in a file name or in a line of a file.
final class Occurrence {
  Occurrence({
    required this.path,
    required this.line,
    required this.column,
    required this.category,
    required this.text,
    required this.token,
    this.isValue = false,
  });

  final String path;

  /// 1-based line, or 0 for a match in the file name.
  final int line;
  final int column;
  final BrandCategory category;
  final String text;

  /// The identifier, URL or word the match sits in.
  final String token;

  /// For generated code: the match sits in a string (a value copied from a
  /// contract or an ARB file) and not in an identifier.
  final bool isValue;

  String get package => packageOf(path);
}

/// The package of a repository-relative path: `apps/<x>`, `modules/<x>`,
/// `packages/<x>`, else the first folder, else `(root)`.
String packageOf(String path) {
  final segments = path.split('/');
  if (segments.length < 2) return '(root)';
  const containers = {'apps', 'modules', 'packages'};
  if (containers.contains(segments.first) && segments.length > 2) {
    return '${segments[0]}/${segments[1]}';
  }
  return segments.first;
}

/// The brand words of [values] (a brand file): the distinctive parts of the
/// app names, the organization, the bundle id and the hosts, lower-case.
/// Generic parts (`app`, `www`, `kz`, ...) and parts under three letters are
/// dropped.
Set<String> deriveBrandWords(Map<String, String> values) {
  final words = <String>{};
  void add(String part) {
    final word = part.toLowerCase();
    if (word.length < 3 || _genericParts.contains(word)) return;
    words.add(word);
  }

  for (final key in _nameKeys) {
    (values[key] ?? '').split(RegExp('[^A-Za-z0-9]+')).forEach(add);
  }
  for (final key in _dottedKeys) {
    var value = values[key] ?? '';
    value = value.replaceAll(RegExp('^[a-z]+://'), '');
    value.split(RegExp('[^A-Za-z0-9]+')).forEach(add);
  }
  return words;
}

Future<void> main(List<String> arguments) async {
  exitCode = checkBrand(arguments, out: stdout, err: stderr);
}

/// Runs the check and returns the exit code: 0 when no brand word is found
/// and every allow-list entry is used, 1 when a word is found, an entry is
/// unused or the brand file is unusable, 64 on a usage error.
int checkBrand(
  List<String> arguments, {
  required StringSink out,
  required StringSink err,
}) {
  var details = false;
  final builtDirs = <String>[];
  final expected = <String>[];
  final ignored = <String>[];
  final forbiddenImages = <String>[];
  final buildRoots = <String>[];
  String? brandPath;
  String? rootPath;
  for (var i = 0; i < arguments.length; i++) {
    switch (arguments[i]) {
      case '--details':
        details = true;
      case '--built':
        if (i + 1 >= arguments.length) {
          return _usageError(err, 'Missing value after --built.');
        }
        builtDirs.add(arguments[++i]);
      case '--ignore':
        if (i + 1 >= arguments.length) {
          return _usageError(err, 'Missing value after --ignore.');
        }
        ignored.add(arguments[++i]);
      case '--build-root':
        if (i + 1 >= arguments.length) {
          return _usageError(err, 'Missing value after --build-root.');
        }
        buildRoots.add(Directory(arguments[++i]).absolute.path);
      case '--forbid-images':
        if (i + 1 >= arguments.length) {
          return _usageError(err, 'Missing value after --forbid-images.');
        }
        forbiddenImages.add(arguments[++i]);
      case '--expect':
        if (i + 1 >= arguments.length) {
          return _usageError(err, 'Missing value after --expect.');
        }
        expected.add(arguments[++i]);
      case '--brand-file':
        if (i + 1 >= arguments.length) {
          return _usageError(err, 'Missing value after --brand-file.');
        }
        brandPath = arguments[++i];
      case '--root':
        if (i + 1 >= arguments.length) {
          return _usageError(err, 'Missing value after --root.');
        }
        rootPath = arguments[++i];
      case '-h' || '--help':
        out.write(_usage);
        return 0;
      default:
        return _usageError(err, 'Unknown argument: ${arguments[i]}');
    }
  }

  final Directory root;
  if (rootPath != null) {
    root = Directory(rootPath).absolute;
  } else {
    final found = _findRepositoryRoot();
    if (found == null) {
      return _usageError(err, 'Could not find the repository root.');
    }
    root = found;
  }

  final brandFile = brandPath == null
      ? File('${root.path}/config/brand/brand.production.json')
      : File(brandPath).absolute;
  final Map<String, String> brandValues;
  try {
    brandValues = _readBrandValues(brandFile);
  } on FormatException catch (error) {
    err.writeln('check_brand: ${error.message}');
    return 1;
  }
  final words = deriveBrandWords(brandValues);
  if (words.isEmpty) {
    err.writeln('check_brand: no brand word derived from ${brandFile.path}.');
    return 1;
  }

  final AllowList allowList;
  try {
    allowList = AllowList.read(File('${root.path}/$_allowListPath'));
  } on FormatException catch (error) {
    err.writeln('check_brand: ${error.message}');
    return 1;
  }

  if ((expected.isNotEmpty ||
          ignored.isNotEmpty ||
          forbiddenImages.isNotEmpty ||
          buildRoots.isNotEmpty) &&
      builtDirs.isEmpty) {
    return _usageError(
      err,
      '--expect, --ignore, --forbid-images and --build-root need --built.',
    );
  }
  if (builtDirs.isNotEmpty) {
    return _checkBuilt(
      builtDirs,
      expected,
      ignored,
      forbiddenImages,
      buildRoots,
      words: words,
      allowList: allowList,
      out: out,
      err: err,
    );
  }

  final tracked = _trackedFiles(root);
  if (tracked == null) {
    err.writeln('check_brand: `git ls-files` failed in ${root.path}.');
    return 1;
  }

  final scanner = _Scanner(
    root: root,
    words: words,
    owned: _generatorOwned(root, brandValues),
    allowList: allowList,
  );
  final result = scanner.scan(tracked);

  _printSummary(
    out,
    words: words,
    brandFile: brandFile,
    root: root,
    result: result,
    scanner: scanner,
  );
  if (details) _printDetails(out, result.occurrences);

  final unused = _unusedEntries(scanner.allowList);
  if (result.occurrences.isEmpty && unused.isEmpty) return 0;

  if (!details && result.occurrences.isNotEmpty) {
    _printDetails(
      out,
      result.occurrences.take(_listedFindings).toList(),
      omitted: result.occurrences.length - _listedFindings,
    );
  }
  if (result.occurrences.isNotEmpty) {
    err
      ..writeln(
        'check_brand: ${result.occurrences.length} brand word(s) found '
        'outside config/ (brand words: ${(words.toList()..sort()).join(', ')}).',
      )
      ..writeln(_howToFix);
  }
  if (unused.isNotEmpty) {
    err.writeln(
      'check_brand: ${unused.length} allow-list '
      '${unused.length == 1 ? 'entry' : 'entries'} '
      'in $_allowListPath match nothing. Delete '
      '${unused.length == 1 ? 'it' : 'them'} so the list cannot rot: '
      '${unused.join(', ')}.',
    );
  }
  return 1;
}

/// How many findings a failing run lists without `--details`.
const _listedFindings = 25;

const _howToFix = '''
How to fix a brand word outside config/:
  1. A name, URL, address or text the app shows or sends: read it from
     BrandConfig (config/brand/lib), and add the key to
     config/brand/brand.<flavor>.json and BrandConfig if it is missing.
  2. A localized message: write the placeholder from BrandConfig, not the
     name (decision D35); the brand-free strings are in the ARB files.
  3. A native file, an icon or an admin web file: it is written by
     `make config` from the brand files; fix the source in config/.
  4. A class, file or folder name: rename it without the brand word.
  5. Only a name that exists outside this repository (the backend contract and
     the clients generated from it, a real repository or deployment name): add
     an entry with a reason to config/brand/allow_list.json, as narrow as
     possible (an exact string, in one exact file when it can be).''';

List<String> _unusedEntries(AllowList list) => [
  for (final entry in list.strings)
    if (entry.uses == 0) 'string "${entry.value}"',
  for (final entry in list.paths)
    if (entry.uses == 0) 'path ${entry.path}',
];

/// Scans build outputs (an unpacked APK, a web build) for the brand words.
///
/// Every file is read as bytes and cut into text runs of at least four
/// printable characters, in ASCII (which covers UTF-8 and the Dart snapshot
/// strings) and in UTF-16 little endian (Android binary XML and resource
/// tables). The allow-list strings are blanked out of a run; a brand word in
/// what is left is a finding. File names are checked too.
int _checkBuilt(
  List<String> directories,
  List<String> expected,
  List<String> ignored,
  List<String> forbiddenImages,
  List<String> buildRoots, {
  required Set<String> words,
  required AllowList allowList,
  required StringSink out,
  required StringSink err,
}) {
  final pattern = RegExp(
    words.map(RegExp.escape).join('|'),
    caseSensitive: false,
  );
  final findings = <String>[];
  final found = <String>{};
  var files = 0;
  var allowed = 0;
  final forbidden = <int, List<List<int>>>{};
  for (final directory in forbiddenImages) {
    final dir = Directory(directory);
    if (!dir.existsSync()) {
      err.writeln(
        'check_brand: --forbid-images folder does not exist: $directory',
      );
      return 1;
    }
    for (final entity in dir.listSync(recursive: true, followLinks: false)) {
      if (entity is! File || !_isImage(entity.path)) continue;
      final bytes = entity.readAsBytesSync();
      if (bytes.length >= _minImageBytes) {
        forbidden.putIfAbsent(bytes.length, () => []).add(bytes);
      }
    }
  }

  for (final directory in directories) {
    final dir = Directory(directory);
    if (!dir.existsSync()) {
      err.writeln('check_brand: --built folder does not exist: $directory');
      return 1;
    }
    for (final entity in dir.listSync(recursive: true, followLinks: false)) {
      if (entity is! File) continue;
      final name = entity.path.substring(dir.path.length);
      if (ignored.any(name.endsWith)) continue;
      files++;
      if (_isImage(name)) {
        final bytes = entity.readAsBytesSync();
        final same = forbidden[bytes.length] ?? const <List<int>>[];
        if (same.any((candidate) => _sameBytes(candidate, bytes))) {
          findings.add(
            "$name  (image identical to one of the real brand's images)",
          );
        }
      }
      if (pattern.hasMatch(name)) findings.add('$name  (file name)');
      // An entry bound to a source file also covers the build output file
      // that copies it unchanged (a web file under `web/`).
      final entries = [
        for (final entry in allowList.strings)
          if (entry.path == null || '/${entry.path}'.endsWith(name)) entry,
      ];
      for (final run in _textRuns(entity.readAsBytesSync())) {
        for (final text in expected) {
          if (run.contains(text)) found.add(text);
        }
        var rest = run;
        for (final buildRoot in buildRoots) {
          rest = rest.replaceAll(buildRoot, ' ' * buildRoot.length);
        }
        for (final entry in entries) {
          if (!rest.contains(entry.value)) continue;
          rest = rest.replaceAll(entry.value, ' ' * entry.value.length);
          entry.uses++;
          allowed++;
        }
        final match = pattern.firstMatch(rest);
        if (match == null) continue;
        final from = match.start > 40 ? match.start - 40 : 0;
        final to = match.end + 40 < run.length ? match.end + 40 : run.length;
        findings.add('$name  ...${run.substring(from, to)}...');
      }
    }
  }

  out
    ..writeln('Brand words: ${(words.toList()..sort()).join(', ')}')
    ..writeln(
      'Scanned $files built file(s); $allowed run(s) covered by the '
      'allow-list.',
    );
  final missing = [
    for (final text in expected)
      if (!found.contains(text)) text,
  ];
  for (final text in expected) {
    if (found.contains(text)) out.writeln('Found expected text: "$text"');
  }
  if (findings.isEmpty && missing.isEmpty) {
    out.writeln('No brand word in the built output.');
    return 0;
  }
  final unique = findings.toSet().toList();
  for (final finding in unique.take(_listedFindings)) {
    out.writeln(finding);
  }
  if (unique.length > _listedFindings) {
    out.writeln('... ${unique.length - _listedFindings} more');
  }
  if (unique.isNotEmpty) {
    err.writeln(
      'check_brand: ${unique.length} brand word hit(s) in the built output. '
      'Find the source that put the word there (a file outside config/, a '
      'dependency, a generated file) and fix it at the source; add an '
      'allow-list entry only for a string an outside system dictates.',
    );
  }
  for (final text in missing) {
    err.writeln(
      'check_brand: the expected text "$text" is not in the built output; '
      'the brand did not reach the build.',
    );
  }
  return 1;
}

const _minImageBytes = 1024;

bool _isImage(String path) => RegExp(
  r'\.(png|jpe?g|webp|ico)$',
  caseSensitive: false,
).hasMatch(path);

bool _sameBytes(List<int> first, List<int> second) {
  if (first.length != second.length) return false;
  for (var i = 0; i < first.length; i++) {
    if (first[i] != second[i]) return false;
  }
  return true;
}

/// Printable text runs of [bytes], ASCII and UTF-16LE, at least four long.
Iterable<String> _textRuns(List<int> bytes) sync* {
  bool printable(int b) => (b >= 0x20 && b < 0x7f) || b == 0x09;
  var start = -1;
  for (var i = 0; i <= bytes.length; i++) {
    if (i < bytes.length && printable(bytes[i])) {
      if (start < 0) start = i;
      continue;
    }
    if (start >= 0 && i - start >= 4) {
      yield String.fromCharCodes(bytes.sublist(start, i));
    }
    start = -1;
  }
  // UTF-16LE: a printable byte followed by a zero byte, repeated.
  final buffer = StringBuffer();
  var i = 0;
  while (i + 1 < bytes.length) {
    if (printable(bytes[i]) && bytes[i + 1] == 0) {
      buffer.writeCharCode(bytes[i]);
      i += 2;
      continue;
    }
    if (buffer.length >= 4) yield buffer.toString();
    i += buffer.isEmpty ? 1 : 2;
    buffer.clear();
  }
  if (buffer.length >= 4) yield buffer.toString();
}

Map<String, String> _readBrandValues(File file) {
  if (!file.existsSync()) {
    throw FormatException('Brand file not found: ${file.path}');
  }
  final Object? decoded;
  try {
    decoded = jsonDecode(file.readAsStringSync());
  } on FormatException {
    throw FormatException('Brand file is not valid JSON: ${file.path}');
  }
  if (decoded is! Map) {
    throw FormatException('Brand file is not a JSON object: ${file.path}');
  }
  return {
    for (final entry in decoded.entries)
      if (entry.value is String) '${entry.key}': entry.value as String,
  };
}

List<String>? _trackedFiles(Directory root) {
  final result = Process.runSync(
    'git',
    ['-C', root.path, 'ls-files', '-z'],
    stdoutEncoding: utf8,
  );
  if (result.exitCode != 0) return null;
  return [
    for (final path in (result.stdout as String).split('\u0000'))
      if (path.isNotEmpty) path,
  ];
}

/// The files `apply_config.dart` writes, with the brand values it puts into
/// them. The generator exposes its output list, so no list is kept here. An
/// occurrence inside one of these values is the generator's by design; any
/// other brand word in the same file (a comment, a stray string) is still
/// reported.
final class _GeneratorOwned {
  _GeneratorOwned(this.paths, this.values);

  final Set<String> paths;

  /// Brand values of every flavor in `config/brand/`, longest first. The
  /// words of another brand file (`--brand-file`) are never owned: a word of
  /// the old brand left in a generated file is a finding.
  final List<String> values;
}

_GeneratorOwned _generatorOwned(Directory root, Map<String, String> selected) {
  final paths = <String>{};
  final values = <String>{};
  void addValues(Map<String, String> source) {
    for (final key in _valueKeys) {
      final value = source[key];
      if (value == null || value.isEmpty) continue;
      values.add(value);
      if (key == 'BRAND_DEEP_LINK_HOSTS') {
        values.addAll(
          value.split(',').map((host) => host.trim()).where((h) => h != ''),
        );
      }
    }
  }

  try {
    for (final output in generateOutputs(root)) {
      paths.add(output.path);
    }
    for (final brand in loadBrandFiles(root)) {
      addValues(brand.values);
    }
  } on Object catch (error) {
    if (error is! ConfigException && error is! FileSystemException) rethrow;
    // The generator inputs are unusable here (a test repository, a broken
    // brand file); `apply_config.dart --check` reports that. Nothing is
    // treated as generator-owned then.
    paths.clear();
    addValues(selected);
  }
  final sorted = values.toList()
    ..sort((first, second) => second.length.compareTo(first.length));
  return _GeneratorOwned(paths, sorted);
}

final class _ScanResult {
  _ScanResult(
    this.occurrences,
    this.scannedFiles,
    this.skippedFiles,
    this.allowedOccurrences,
    this.allowedFiles,
  );

  final List<Occurrence> occurrences;

  /// Brand words the allow-list covers, and the files they sit in.
  final int allowedOccurrences;
  final int allowedFiles;
  final int scannedFiles;
  final int skippedFiles;
}

const _skippedNames = {'pubspec.lock', 'Package.resolved', 'Podfile.lock'};

const _generatedSuffixes = [
  '.g.dart',
  '.freezed.dart',
  '.gr.dart',
  '.config.dart',
  '.gen.dart',
  '.mocks.dart',
];

const _nativeFolders = {'ios', 'android', 'macos', 'linux', 'windows'};
const _slashCommentExtensions = {
  'dart',
  'kt',
  'kts',
  'java',
  'swift',
  'js',
  'ts',
  'gradle',
  'm',
  'h',
};
const _hashCommentExtensions = {
  'yaml',
  'yml',
  'sh',
  'rb',
  'py',
  'toml',
  'properties',
  'gitignore',
};

final class _Scanner {
  _Scanner({
    required this.root,
    required this.words,
    required this.owned,
    required this.allowList,
  }) : _pattern = RegExp(
         words.map(RegExp.escape).join('|'),
         caseSensitive: false,
       ),
       _ownedPattern = owned.values.isEmpty
           ? null
           : RegExp(
               owned.values.map(RegExp.escape).join('|'),
               caseSensitive: false,
             );

  final Directory root;
  final Set<String> words;
  final _GeneratorOwned owned;
  final AllowList allowList;
  final RegExp _pattern;
  final RegExp? _ownedPattern;

  List<String> _tracked = const [];
  int _allowedCount = 0;
  final _contentCache = <String, String?>{};

  _ScanResult scan(List<String> tracked) {
    _tracked = tracked;
    final occurrences = <Occurrence>[];
    var scanned = 0;
    var skipped = 0;
    _allowedCount = 0;
    final allowedFiles = <String>{};
    final allowedPaths = {
      for (final entry in allowList.paths) entry.path: entry,
    };
    for (final path in tracked) {
      if (_excludedPrefixes.any(path.startsWith)) continue;

      final allowedPath = allowedPaths[path];
      if (allowedPath != null) {
        final text = _readText(path);
        final count =
            _pattern.allMatches(path).length +
            (text == null ? 0 : _pattern.allMatches(text).length);
        allowedPath.uses++;
        if (count > 0) {
          _allowedCount += count;
          allowedFiles.add(path);
        }
        continue;
      }

      for (final match in _pattern.allMatches(path)) {
        occurrences.add(
          Occurrence(
            path: path,
            line: 0,
            column: match.start + 1,
            category: BrandCategory.fileName,
            text: path,
            token: _tokenAt(path, match),
          ),
        );
      }

      final name = path.split('/').last;
      if (_skippedNames.contains(name) || name.endsWith('.lock')) {
        skipped++;
        continue;
      }
      final text = _readText(path);
      if (text == null) {
        skipped++;
        continue;
      }
      scanned++;
      final before = _allowedCount;
      _scanContent(path, text, occurrences);
      if (_allowedCount > before) allowedFiles.add(path);
    }
    return _ScanResult(
      occurrences,
      scanned,
      skipped,
      _allowedCount,
      allowedFiles.length,
    );
  }

  String? _readText(String path) {
    final file = File('${root.path}/$path');
    if (!file.existsSync()) return null;
    final bytes = file.readAsBytesSync();
    final head = bytes.length > 8000 ? 8000 : bytes.length;
    for (var i = 0; i < head; i++) {
      if (bytes[i] == 0) return null;
    }
    return utf8.decode(bytes, allowMalformed: true);
  }

  void _scanContent(String path, String text, List<Occurrence> sink) {
    if (!_pattern.hasMatch(text)) return;
    final lines = const LineSplitter().convert(text);
    final fileCategory = _fileCategory(path, lines);
    final isOwned = owned.paths.contains(path);
    final extension = _extension(path);
    final lexer =
        fileCategory == null || fileCategory == BrandCategory.generated
        ? _Lexer(
            slashComments: _slashCommentExtensions.contains(extension),
            hashComments: _hashCommentExtensions.contains(extension),
            tripleStrings: extension == 'dart' || extension == 'py',
          )
        : null;
    final isDart = extension == 'dart';
    final importLine = RegExp(r'^\s*(import|export|part)\b');

    for (var index = 0; index < lines.length; index++) {
      var line = lines[index];
      // The lexer must see the original line to keep its state.
      final kinds = lexer?.lex(line);
      line = _blankAllowed(path, line);
      if (isOwned && _ownedPattern != null && !_looksLikeComment(line)) {
        line = line.replaceAllMapped(
          _ownedPattern,
          (match) => ' ' * match[0].toString().length,
        );
      }
      for (final match in _pattern.allMatches(line)) {
        final BrandCategory category;
        if (fileCategory != null) {
          category = fileCategory;
        } else {
          final token = _tokenAt(line, match);
          final kind = kinds?[match.start] ?? _Kind.code;
          if (kind == _Kind.comment) {
            category = BrandCategory.comment;
          } else if (kind == _Kind.string &&
              !(isDart && importLine.hasMatch(line))) {
            category = BrandCategory.string;
          } else if (token.contains('://')) {
            category = BrandCategory.string;
          } else {
            category = BrandCategory.identifier;
          }
        }
        sink.add(
          Occurrence(
            path: path,
            line: index + 1,
            column: match.start + 1,
            category: category,
            text: lines[index].trim(),
            token: _tokenAt(lines[index], match),
            isValue:
                category == BrandCategory.generated &&
                (kinds?[match.start] ?? _Kind.code) != _Kind.code &&
                !(isDart && importLine.hasMatch(line)),
          ),
        );
      }
    }
  }

  /// [line] with every allowed exact string of [path] blanked out, so the
  /// brand words inside it are not matched; any other brand word on the line
  /// stays and is reported.
  String _blankAllowed(String path, String line) {
    var result = line;
    for (final entry in allowList.strings) {
      if (entry.path != null && entry.path != path) continue;
      if (!result.contains(entry.value)) continue;
      result = result.replaceAllMapped(entry.value, (match) {
        _allowedCount += _pattern.allMatches(match[0].toString()).length;
        entry.uses++;
        return ' ' * match[0].toString().length;
      });
    }
    return result;
  }

  /// The category a whole file falls into, or null for source code whose
  /// matches are classified one by one.
  BrandCategory? _fileCategory(String path, List<String> lines) {
    final segments = path.split('/');
    final name = segments.last;
    final extension = _extension(path);

    if (segments.contains('gen') ||
        _generatedSuffixes.any(name.endsWith) ||
        name == '.swagger_parser.lock' ||
        (extension == 'dart' && _hasGeneratedHeader(lines))) {
      return BrandCategory.generated;
    }
    if (extension == 'arb') return BrandCategory.arb;
    if (extension == 'md' || extension == 'mdx' || extension == 'txt') {
      return BrandCategory.doc;
    }
    if (path.startsWith('.github/') ||
        path.startsWith('.vscode/') ||
        path.startsWith('.idea/') ||
        segments.contains('fastlane') ||
        const {
          'Makefile',
          'Fastfile',
          'Appfile',
          'Gemfile',
          'Dangerfile',
        }.contains(name) ||
        extension == 'sh') {
      return BrandCategory.workflow;
    }
    if (segments.any(_nativeFolders.contains) ||
        (path.startsWith('apps/') &&
            segments.length > 3 &&
            segments[2] == 'web')) {
      return BrandCategory.native;
    }
    if (path.startsWith('docs/')) {
      return BrandCategory.doc;
    }
    if (segments.contains('test') ||
        segments.contains('integration_test') ||
        name.endsWith('_test.dart')) {
      return BrandCategory.test;
    }
    return null;
  }

  bool _hasGeneratedHeader(List<String> lines) {
    final head = lines.take(6).join('\n');
    return head.contains('GENERATED CODE') ||
        head.contains('DO NOT MODIFY') ||
        head.contains('Generated by') ||
        head.contains('Do not edit');
  }

  /// The identifier, URL or word around [match] in [line].
  String _tokenAt(String line, Match match) {
    bool isTokenChar(String char) =>
        RegExp(r'[A-Za-z0-9_\-./:%?=&#@~+]').hasMatch(char);
    var start = match.start;
    var end = match.end;
    while (start > 0 && isTokenChar(line[start - 1])) {
      start--;
    }
    while (end < line.length && isTokenChar(line[end])) {
      end++;
    }
    return line.substring(start, end).replaceAll(RegExp(r'[.:/\-]+$'), '');
  }

  /// Where a value in generated code comes from: the files of the same
  /// package that are not generated and hold the same token (a contract, an
  /// ARB file) or whose path holds it (an asset).
  List<String> sourcesOf(String package, String token) {
    final found = <String>[];
    final prefix = package == '(root)' ? '' : '$package/';
    for (final path in _tracked) {
      if (!path.startsWith(prefix) ||
          _excludedPrefixes.any(path.startsWith) ||
          path.split('/').contains('gen')) {
        continue;
      }
      final extension = _extension(path);
      if (extension == 'dart' || extension == 'lock') continue;
      final needle = token.endsWith('/*')
          ? token.substring(0, token.length - 1)
          : token;
      if (path.contains(needle)) {
        found.add(path);
        continue;
      }
      final text = _contentCache.putIfAbsent(path, () => _readText(path));
      if (text == null) continue;
      final index = text.indexOf(needle);
      if (index < 0) continue;
      final line = '\n'.allMatches(text.substring(0, index)).length + 1;
      found.add('$path:$line');
    }
    return found;
  }
}

/// A line of a native file that starts or holds a comment. The generator
/// writes values, never comments, so a brand word in a comment is not its own
/// even when it equals a brand value. (A line in the middle of a multi-line
/// comment is not recognized.)
bool _looksLikeComment(String line) {
  final trimmed = line.trimLeft();
  return trimmed.startsWith('//') ||
      trimmed.startsWith('#') ||
      trimmed.startsWith('/*') ||
      trimmed.startsWith('*') ||
      line.contains('<!--');
}

String _extension(String path) {
  final name = path.split('/').last;
  final dot = name.lastIndexOf('.');
  return dot < 0 ? name : name.substring(dot + 1).toLowerCase();
}

enum _Kind { code, comment, string }

/// A small line lexer that tells code, comment and string apart for the
/// languages of the repository. It keeps block comments and triple-quoted
/// strings across lines.
final class _Lexer {
  _Lexer({
    required this.slashComments,
    required this.hashComments,
    required this.tripleStrings,
  });

  final bool slashComments;
  final bool hashComments;
  final bool tripleStrings;

  bool _inBlock = false;
  String? _inTriple;
  bool _tripleRaw = false;

  List<_Kind> lex(String line) {
    final length = line.length;
    final kinds = List.filled(length, _Kind.code);
    void mark(int from, int to, _Kind kind) {
      for (var i = from; i < to && i < length; i++) {
        kinds[i] = kind;
      }
    }

    var i = 0;
    while (i < length) {
      if (_inBlock) {
        if (line.startsWith('*/', i)) {
          mark(i, i + 2, _Kind.comment);
          i += 2;
          _inBlock = false;
        } else {
          kinds[i++] = _Kind.comment;
        }
        continue;
      }
      final triple = _inTriple;
      if (triple != null) {
        if (line.startsWith(triple, i)) {
          mark(i, i + 3, _Kind.string);
          i += 3;
          _inTriple = null;
        } else if (line[i] == r'\' && !_tripleRaw) {
          mark(i, i + 2, _Kind.string);
          i += 2;
        } else {
          kinds[i++] = _Kind.string;
        }
        continue;
      }
      final char = line[i];
      if (slashComments && line.startsWith('//', i)) {
        mark(i, length, _Kind.comment);
        break;
      }
      if (slashComments && line.startsWith('/*', i)) {
        mark(i, i + 2, _Kind.comment);
        i += 2;
        _inBlock = true;
        continue;
      }
      if (hashComments && char == '#' && (i == 0 || line[i - 1] == ' ')) {
        mark(i, length, _Kind.comment);
        break;
      }
      if (char == "'" || char == '"') {
        final raw =
            i > 0 &&
            line[i - 1] == 'r' &&
            (i < 2 || !RegExp(r'\w').hasMatch(line[i - 2]));
        if (tripleStrings && line.startsWith(char * 3, i)) {
          _inTriple = char * 3;
          _tripleRaw = raw;
          mark(i, i + 3, _Kind.string);
          i += 3;
          continue;
        }
        kinds[i++] = _Kind.string;
        while (i < length) {
          final inner = line[i];
          kinds[i] = _Kind.string;
          if (inner == r'\' && !raw) {
            mark(i, i + 2, _Kind.string);
            i += 2;
            continue;
          }
          i++;
          if (inner == char) break;
        }
        continue;
      }
      i++;
    }
    return kinds;
  }
}

void _printSummary(
  StringSink out, {
  required Set<String> words,
  required File brandFile,
  required Directory root,
  required _ScanResult result,
  required _Scanner scanner,
}) {
  final occurrences = result.occurrences;
  final brandPath = brandFile.path.startsWith('${root.path}/')
      ? brandFile.path.substring(root.path.length + 1)
      : brandFile.path;

  out
    ..writeln(
      'Brand words (from $brandPath): ${(words.toList()..sort()).join(', ')}',
    )
    ..writeln(
      'Scanned ${result.scannedFiles} tracked text files '
      '(${result.skippedFiles} binary or lock files skipped; config/ and '
      'test/fixtures/brand/ excluded).',
    )
    ..writeln(
      'Allowed (${scanner.allowList.strings.length} string and '
      '${scanner.allowList.paths.length} path entries of $_allowListPath): '
      '${result.allowedOccurrences} brand word(s) in '
      '${result.allowedFiles} file(s).',
    )
    ..writeln();

  if (occurrences.isEmpty) {
    out.writeln('No brand word found outside config/.');
    return;
  }

  final byCategory = <BrandCategory, int>{};
  final byPackage = <String, Map<BrandCategory, int>>{};
  final filesByCategory = <BrandCategory, Set<String>>{};
  for (final occurrence in occurrences) {
    byCategory.update(occurrence.category, (n) => n + 1, ifAbsent: () => 1);
    byPackage
        .putIfAbsent(occurrence.package, () => {})
        .update(occurrence.category, (n) => n + 1, ifAbsent: () => 1);
    filesByCategory
        .putIfAbsent(occurrence.category, () => {})
        .add(occurrence.path);
  }

  out.writeln('By category (occurrences, files):');
  for (final category in BrandCategory.values) {
    final count = byCategory[category];
    if (count == null) continue;
    out.writeln(
      '  ${category.label.padRight(32)}${'$count'.padLeft(7)}'
      '${'${filesByCategory[category]?.length ?? 0}'.padLeft(7)}',
    );
  }
  out.writeln(
    '  ${'total'.padRight(32)}${'${occurrences.length}'.padLeft(7)}'
    '${'${occurrences.map((o) => o.path).toSet().length}'.padLeft(7)}',
  );

  final shown = BrandCategory.values
      .where(byCategory.containsKey)
      .toList(growable: false);
  final packages = byPackage.keys.toList()..sort();
  final width = packages.fold<int>(7, (w, p) => p.length > w ? p.length : w);
  out
    ..writeln()
    ..writeln('By package (occurrences per category):')
    ..writeln(
      '  ${'package'.padRight(width)}${'total'.padLeft(8)}'
      '${shown.map((c) => c.short.padLeft(8)).join()}',
    );
  for (final package in packages) {
    final row = byPackage[package] ?? const <BrandCategory, int>{};
    final total = row.values.fold<int>(0, (a, b) => a + b);
    out.writeln(
      '  ${package.padRight(width)}${'$total'.padLeft(8)}'
      '${shown.map((c) => '${row[c] ?? '-'}'.padLeft(8)).join()}',
    );
  }

  final generated = occurrences
      .where((o) => o.category == BrandCategory.generated)
      .toList();
  final generatedValues = generated.where((o) => o.isValue).toList();
  final generatedNames = generated.length - generatedValues.length;
  if (generated.isNotEmpty) {
    out
      ..writeln()
      ..writeln(
        'Generated code: $generatedNames identifier occurrence(s) come from '
        'hand-written names and disappear when the generator runs again after '
        'the rename; ${generatedValues.length} value(s) are copied from a '
        'source and can only be fixed there:',
      );
    final groups = <String, _GeneratedGroup>{};
    for (final occurrence in generatedValues) {
      final token = _groupToken(occurrence.token);
      final key = '${occurrence.package}\u0000$token';
      final group = groups.putIfAbsent(
        key,
        () => _GeneratedGroup(occurrence.package, token),
      );
      group.count++;
      group.files.add(occurrence.path);
    }
    final ordered = groups.values.toList()
      ..sort((a, b) => b.count.compareTo(a.count));
    for (final group in ordered.take(40)) {
      final isFolder = group.token.endsWith('/*');
      final sources = isFolder
          ? <String>[]
          : scanner.sourcesOf(group.package, group.token);
      final shownSources = sources.take(3).join(', ');
      final more = sources.length > 3 ? ' (+${sources.length - 3} more)' : '';
      out.writeln(
        '  ${group.package}: ${group.token}  x${group.count} in '
        '${group.files.length} file(s) <- '
        '${isFolder
            ? 'the asset files of that folder'
            : sources.isEmpty
            ? 'source not found'
            : '$shownSources$more'}',
      );
    }
    if (ordered.length > 40) {
      out.writeln('  ... ${ordered.length - 40} more values (see --details)');
    }
  }
}

/// An asset path is grouped with its folder (`assets/icons/acme/*`), so one
/// folder is one value.
String _groupToken(String token) {
  if (token.contains('://') || !token.contains('/')) return token;
  return '${token.substring(0, token.lastIndexOf('/'))}/*';
}

final class _GeneratedGroup {
  _GeneratedGroup(this.package, this.token);

  final String package;
  final String token;
  int count = 0;
  final Set<String> files = {};
}

void _printDetails(
  StringSink out,
  List<Occurrence> occurrences, {
  int omitted = 0,
}) {
  out
    ..writeln()
    ..writeln('Occurrences (file:line:column [category] text):');
  for (final occurrence in occurrences) {
    final text = occurrence.text.length > 120
        ? '${occurrence.text.substring(0, 117)}...'
        : occurrence.text;
    out.writeln(
      '${occurrence.path}:${occurrence.line}:${occurrence.column} '
      '[${occurrence.category.short}] $text',
    );
  }
  if (omitted > 0) {
    out.writeln('... $omitted more (run with --details to list all)');
  }
}

Directory? _findRepositoryRoot() {
  var current = Directory.current.absolute;
  while (true) {
    if (File('${current.path}/pubspec.yaml').existsSync() &&
        Directory('${current.path}/config/brand').existsSync()) {
      return current;
    }
    final parent = current.parent;
    if (parent.path == current.path) return null;
    current = parent;
  }
}

int _usageError(StringSink err, String message) {
  err
    ..writeln(message)
    ..write(_usage);
  return 64;
}
