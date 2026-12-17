import 'dart:convert';
import 'dart:io';

/// Fails when an app or module ships an incomplete or non-compliant
/// localization (story 112.1 AC4, BRQ-14, NFR-10, project rule 4):
/// - every package with an `l10n.yaml` has an English template ARB and a
///   Russian and a Kazakh ARB with the same keys;
/// - no message (metadata descriptions are not messages) uses a word banned
///   by project rule 4 («проверено», «безопасно», "checked") or its forms.
///
/// Run from the workspace root: `dart run tool/validation/check_arb_completeness.dart`.
/// `--root <path>` scans another workspace (used by the tests).
void main(List<String> arguments) {
  final rootIndex = arguments.indexOf('--root');
  final root = rootIndex >= 0 && rootIndex + 1 < arguments.length
      ? Directory(arguments[rootIndex + 1])
      : Directory.current;

  final violations = arbViolations(root);
  if (violations.isEmpty) {
    stdout.writeln('ARB files are complete in en, ru and kk.');
    return;
  }

  stderr
    ..writeln('ARB problems found:')
    ..writeln(violations.map((violation) => '  $violation').join('\n'));
  exitCode = 1;
}

/// The languages every package ships.
const requiredLanguages = ['en', 'ru', 'kk'];

/// Project rule 4, with the word forms of each language. English also bans
/// "safe" / "safety", which carry the same promise (see the admin parity
/// test that already enforces this for the Web Admin).
final bannedWords = <String, RegExp>{
  'en': RegExp(r'\b(checked|safe|safely|safety)\b', caseSensitive: false),
  'ru': RegExp('(проверен|безопасн)', caseSensitive: false),
  'kk': RegExp('(тексерілген|тексерілді|қауіпсіз)', caseSensitive: false),
};

/// All violations in the workspace at [root], sorted.
List<String> arbViolations(Directory root) =>
    [...keyViolations(root), ...bannedWordViolations(root)]..sort();

/// Missing language files and keys missing from a language.
List<String> keyViolations(Directory root) {
  final violations = <String>[];
  for (final package in arbPackages(root)) {
    for (final language in requiredLanguages) {
      if (!package.messages.containsKey(language)) {
        violations.add('${package.path}: no $language ARB file');
      }
    }
    final template = package.messages['en'] ?? const <String, String>{};
    package.messages.forEach((language, messages) {
      if (language == 'en') return;
      for (final key in template.keys) {
        if (!messages.containsKey(key)) {
          violations.add('${package.path}: $language lacks "$key"');
        }
      }
      for (final key in messages.keys) {
        if (!template.containsKey(key)) {
          violations.add(
            '${package.path}: $language has "$key", which en does not',
          );
        }
      }
    });
  }
  return violations;
}

/// Messages that use a banned word.
List<String> bannedWordViolations(Directory root) {
  final violations = <String>[];
  for (final package in arbPackages(root)) {
    package.messages.forEach((language, messages) {
      final banned = bannedWords[language];
      if (banned == null) return;
      messages.forEach((key, text) {
        final match = banned.firstMatch(text);
        if (match != null) {
          violations.add(
            '${package.path}: $language "$key" uses "${match.group(0)}"',
          );
        }
      });
    });
  }
  return violations;
}

/// A package's messages per language.
class ArbPackage {
  const ArbPackage(this.path, this.messages);

  /// The package directory, relative to the workspace root.
  final String path;

  /// `language -> key -> message`, without `@` metadata.
  final Map<String, Map<String, String>> messages;
}

/// Every package under `apps/`, `modules/` and `packages/` that has an
/// `l10n.yaml`, with the ARB files of its `arb-dir`.
List<ArbPackage> arbPackages(Directory root) {
  final packages = <ArbPackage>[];
  for (final parent in const ['apps', 'modules', 'packages']) {
    final directory = Directory('${root.path}/$parent');
    if (!directory.existsSync()) continue;
    final children = directory.listSync().whereType<Directory>().toList()
      ..sort((a, b) => a.path.compareTo(b.path));
    for (final package in children) {
      final config = File('${package.path}/l10n.yaml');
      if (!config.existsSync()) continue;
      final arbDir = _arbDir(config.readAsStringSync());
      final name = package.path.split('/').last;
      packages.add(
        ArbPackage(
          '$parent/$name',
          _messages(Directory('${package.path}/$arbDir')),
        ),
      );
    }
  }
  return packages;
}

String _arbDir(String config) {
  final match = RegExp(
    r'^arb-dir:\s*(\S+?)/?\s*$',
    multiLine: true,
  ).firstMatch(config);
  return match?.group(1) ?? 'lib/l10n';
}

Map<String, Map<String, String>> _messages(Directory arbDir) {
  final result = <String, Map<String, String>>{};
  if (!arbDir.existsSync()) return result;
  final name = RegExp(r'_([a-z]{2})\.arb$');
  for (final file in arbDir.listSync().whereType<File>()) {
    final match = name.firstMatch(file.path);
    final language = match?.group(1);
    if (language == null) continue;
    final json = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    result[language] = {
      for (final entry in json.entries)
        if (!entry.key.startsWith('@') && entry.value is String)
          entry.key: entry.value as String,
    };
  }
  return result;
}
