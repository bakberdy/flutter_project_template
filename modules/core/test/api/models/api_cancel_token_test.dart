import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'cancels every request it was passed to, with the first reason',
    () async {
      final token = ApiCancelToken();
      final requests = [token.toCancelToken(), token.toCancelToken()];
      expect(token.isCancelled, isFalse);

      token
        ..cancel('left the page')
        ..cancel('again');

      expect(token.isCancelled, isTrue);
      for (final request in requests) {
        expect((await request.whenCancel).error, 'left the page');
      }
    },
  );

  test('a request made after the cancellation is cancelled too', () {
    final token = ApiCancelToken()..cancel();

    expect(token.toCancelToken().isCancelled, isTrue);
  });
}
