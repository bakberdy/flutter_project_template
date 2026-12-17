import 'package:flutter_test/flutter_test.dart';

import '../../support/package_assets.dart';

void main() {
  // The type scale uses Roboto 400, 500 and 600; a missing weight would fall
  // back to a synthesised one without any error.
  test('pubspec declares Roboto 400, 500 and 600 and the files exist', () {
    final declared = <int, String>{
      for (final match in RegExp(
        r'-\s*asset:\s*(\S+)\s+weight:\s*(\d+)',
      ).allMatches(packageFile('pubspec.yaml').readAsStringSync()))
        int.parse(match.group(2) ?? ''): match.group(1) ?? '',
    };

    expect(declared, {
      400: 'assets/fonts/Roboto/Roboto-Regular.ttf',
      500: 'assets/fonts/Roboto/Roboto-Medium.ttf',
      600: 'assets/fonts/Roboto/Roboto-SemiBold.ttf',
    });
    for (final asset in declared.values) {
      expect(packageFile(asset).existsSync(), isTrue, reason: asset);
    }
  });

  test('the Roboto weights belong to the Roboto family', () {
    final pubspec = packageFile('pubspec.yaml').readAsStringSync();

    expect(pubspec, contains('- family: Roboto\n      fonts:'));
  });
}
