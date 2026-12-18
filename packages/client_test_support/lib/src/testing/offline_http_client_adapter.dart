import 'dart:typed_data';

import 'package:client_test_support/src/testing/client_api_error.dart';
import 'package:dio/dio.dart';

/// The `HttpClientAdapter` of every `ApiClient` of the fake environment: it
/// fails at once with a connection error and never touches the network. A
/// data source without a fake therefore produces an offline failure instead
/// of hanging.
class OfflineHttpClientAdapter implements HttpClientAdapter {
  /// How many requests reached the adapter (each means a data source that
  /// has no fake yet).
  int requests = 0;

  /// The `METHOD path` of every request that reached the adapter.
  final List<String> paths = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    requests++;
    paths.add('${options.method} ${options.path}');
    return Future.error(
      fakeClientOfflineError(path: options.path, method: options.method),
    );
  }

  @override
  void close({bool force = false}) {}
}
