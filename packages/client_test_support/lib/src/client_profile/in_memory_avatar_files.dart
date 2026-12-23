import 'package:client_test_support/src/client_profile/sample/sample_avatar_files.dart';

/// Keeps the picture of the sample account without serving it: a widget test
/// cannot wait for a server. Writes answer a new address each time.
class InMemoryAvatarFiles extends SampleAvatarFiles {
  /// The bytes of the picture now, null when there is none.
  List<int>? stored;

  int _counter = 0;

  @override
  Future<String> write(List<int> bytes) async {
    stored = bytes;
    return 'https://avatars.test/avatar-${++_counter}.jpg';
  }

  @override
  Future<void> delete() async => stored = null;
}
