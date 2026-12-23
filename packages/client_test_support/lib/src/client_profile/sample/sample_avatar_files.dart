import 'dart:async';
import 'dart:io';
import 'dart:math';

/// Keeps the picture of the sample account in memory and serves it to this
/// device, as a local development server would, so a development build shows
/// it like the picture of any backend.
class SampleAvatarFiles {
  static final _random = Random.secure();

  HttpServer? _server;

  /// Replaces the stored picture and returns its address. A random name makes
  /// every address new, so an image cache never shows an old picture, and
  /// keeps other apps on the device from guessing it.
  Future<String> write(List<int> bytes) async {
    await delete();
    final name = List.generate(4, (_) => _random.nextInt(1 << 32)).join('-');
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) {
      final response = request.response;
      if (request.uri.path == '/$name') {
        response.add(bytes);
      } else {
        response.statusCode = HttpStatus.notFound;
      }
      unawaited(response.close());
    });
    _server = server;
    return 'http://${server.address.address}:${server.port}/$name';
  }

  /// Deletes the stored picture.
  Future<void> delete() async {
    await _server?.close(force: true);
    _server = null;
  }
}
