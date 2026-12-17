import 'dart:async';

import '../../../modules/shared/test/flutter_test_config.dart' as shared;

/// Runs every test file of `client_app` with the golden setup of `shared`
/// (the shell goldens of story 112.4): goldens are compared on Linux only,
/// skipped on other hosts, and `--update-goldens` is refused off Linux.
Future<void> testExecutable(FutureOr<void> Function() testMain) =>
    shared.testExecutable(testMain);
