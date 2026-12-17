import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'support/golden_comparator.dart';

/// Runs every test file of `shared` with [GoldenComparator], so golden
/// files stay next to their test.
///
/// Goldens are generated and compared on Linux only, the CI platform: text
/// and anti-aliasing render differently on macOS and Windows, so a golden
/// from one host never matches another. On other hosts golden checks pass
/// without comparing, and `--update-goldens` is refused so no non-Linux
/// image is written. Regenerate goldens with the `Update Goldens` GitHub
/// workflow (see `.github/workflows/update-goldens.yml`).
///
/// Goldens use the flutter_test default font (glyphs are boxes); Roboto is
/// deliberately not loaded.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  final comparator = goldenFileComparator;
  if (comparator is LocalFileComparator) {
    final testFile = comparator.basedir.resolve('golden_test.dart');
    if (Platform.isLinux) {
      goldenFileComparator = GoldenComparator(testFile);
    } else if (autoUpdateGoldenFiles) {
      throw StateError(
        'Goldens are generated on Linux only. Run the "Update Goldens" '
        'GitHub workflow on your branch instead of --update-goldens.',
      );
    } else {
      goldenFileComparator = SkippedGoldenComparator(testFile);
    }
  }
  await testMain();
}

/// Passes every golden check without comparing, on hosts other than Linux.
class SkippedGoldenComparator extends LocalFileComparator {
  SkippedGoldenComparator(super.testFile);

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async => true;

  @override
  Future<void> update(Uri golden, Uint8List imageBytes) =>
      throw StateError('Goldens are generated on Linux only.');
}
