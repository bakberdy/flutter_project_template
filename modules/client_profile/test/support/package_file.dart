import 'dart:io';

const _workspacePath = 'modules/client_profile';

/// A file of this package, wherever the tests were started: in the package
/// directory, or from the workspace root
/// (`flutter test modules/client_profile`).
File clientProfileFile(String path) => File(
  Directory(_workspacePath).existsSync() ? '$_workspacePath/$path' : path,
);
