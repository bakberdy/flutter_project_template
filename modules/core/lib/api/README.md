# core/api

Self-contained HTTP module. External dependencies: **Dio**, **synchronized**, **equatable** and **talker** (the request log).
No knowledge of `Env` or any feature layer. Only `TokenStorageImpl` uses `injectable` (its annotations) and the two storages of `core`.

---

## Folder structure

```
api/
  api.dart                      ← single import point for the rest of the app
  README.md
  client/
    api_client.dart             ← ApiClient
    api_client_factory.dart     ← ApiClientFactory (creates the clients)
    api_config.dart             ← ApiConfig (value object)
    api_request_headers_provider.dart ← headers for every request
  errors/
    api_error_interpreter.dart  ← ApiErrorInterpreter (reads an error answer)
    status_api_error_interpreter.dart ← by the HTTP status alone
  models/
    account_state_report.dart   ← restricted, or to be deleted
    api_cancel_token.dart       ← ApiCancelToken
    api_exception.dart          ← ApiException hierarchy
    api_form_data.dart          ← multipart body
    api_options.dart            ← per-request options
    api_progress_callback.dart  ← typedef ApiProgressCallback
    api_report.dart             ← ApiReport (what a client reports)
    api_request.dart            ← ApiRequest (attached to every response)
    api_response.dart           ← ApiResponse<T>
    session_end_reason.dart     ← why a session ended
  session/
    session_refresher.dart      ← SessionRefresher (renews the tokens, names their account)
  storage/
    token_storage.dart          ← TokenStorage (abstract interface)
    token_storage_impl.dart     ← TokenStorageImpl (SecureStorage)
  internal/                     ← never import from outside api/
    api_report_interceptor.dart
    auth_interceptor.dart
    auth_token_refresher.dart
    extensions.dart
```

---

## Import

Outside of `core/api/` always import through the barrel:

```dart
import 'package:core/api/api.dart';
```

Never import from `internal/` directly.

---

## `ApiConfig`

All fields except `baseUrl` are optional:

```dart
final config = ApiConfig(
  baseUrl: 'https://api.example.com/v1',

  connectTimeout: Duration(seconds: 30), // default
  receiveTimeout: Duration(seconds: 30), // default
  sendTimeout:    Duration(seconds: 30), // default

  defaultHeaders: {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  },
);
```

---

## `ApiClient`

```dart
final protectedApi = apiClientFactory.createProtected(config: config);
final publicApi = apiClientFactory.createPublic(config: config);
```

Multiple independent clients are supported:

```dart
final mainApi = apiClientFactory.createProtected(config: mainConfig);
final cdnApi = apiClientFactory.createPublic(config: cdnConfig);
```

---

## A refused access token

A protected client answers a 401 by renewing the tokens and sends the request
again. When another operation replaced the tokens meanwhile, it sends the
request with the stored access token instead, and only when
`SessionRefresher.accountOf` names the same account for both. Otherwise the
request fails with its own 401, the stored tokens stay and no ended session is
reported.

The new token can expire too before the request is sent, for example while the
app is suspended, so a second 401 is answered like the first one. A request is
sent three times at most, a form (`ApiFormData`) each time with all its fields
and files.

The session ends when a renewal is refused, or when the third sending is
refused although its token was just renewed. A connection problem or a server
failure during a renewal does not end it.

---

## `ApiClient.reports`

`ApiClient.reports` tells the app what the API layer finds out: the session
ended, the account is restricted or waits for its deletion, the service is
unavailable. A report nobody listens to is lost, so listen to every client you
create. A refused request that was sent without a token is reported as an ended
session too, every time: only the app knows whether anyone was signed in. A
restriction (a 403) belongs to the account its request was sent for: it is not
reported when `SessionRefresher.accountOf` names another one for the stored
access token.

```dart
final subscription = protectedApi.reports.listen((report) {
  switch (report) {
    case SessionEndedReport(:final reason): // the tokens are gone
    case AccountStateApiReport(:final report): // restricted, or to be deleted
    case ServiceUnavailableReport(): // planned maintenance
  }
});
```

---

## Making requests

Every method returns `ApiResponse<T>` and throws an `ApiException` subclass on failure — never a raw `DioException`.

```dart
// GET
final res = await api.get<Json>('/trips');

// GET with query parameters
final res = await api.get<Json>(
  '/trips',
  queryParameters: {'page': 1, 'limit': 20},
);

// POST
final res = await api.post<Json>('/trips', data: body);

// PUT / PATCH / DELETE
final res = await api.put<Json>('/trips/1',  data: body);
final res = await api.patch<Json>('/trips/1', data: patch);
final res = await api.delete<void>('/trips/1');

// HEAD
final res = await api.head('/trips/1');
```

### `ApiResponse<T>`

```dart
res.data          // T? — decoded response body
res.statusCode    // int
res.statusMessage // String?
res.headers       // Map<String, String>
res.request       // ApiRequest? — echoes back the original request
res.isSuccessful  // true when 200–299
```

---

## `ApiCancelToken`

Create one token per request (or per screen) and cancel it when no longer needed.

```dart
final cancel = ApiCancelToken();

// pass to any method
final res = await api.get(
  '/trips',
  cancelToken: cancel,
);

// cancel from anywhere (e.g. dispose / bloc close)
cancel.cancel('user left screen');

// check state if needed
if (cancel.isCancelled) { ... }
```

Cancelled requests throw `ApiCancelledException` — catch it separately if you want to suppress the error:

```dart
try {
  final res = await api.get('/trips', cancelToken: cancel);
} on ApiCancelledException {
  // request was cancelled — usually safe to ignore
} on ApiException catch (e) {
  // other errors
}
```

---

## `ApiOptions` — per-request overrides

```dart
// file upload with progress
await api.post(
  '/media',
  data: formData,
  options: ApiOptions(
    contentType: 'multipart/form-data',
    sendTimeout: Duration(minutes: 5),
  ),
  onSendProgress: (sent, total) {
    final percent = (sent / total * 100).toStringAsFixed(1);
    print('Upload: $percent%');
  },
);

// custom headers for a single request
await api.get(
  '/protected',
  options: ApiOptions(
    headers: {'X-Api-Key': secret},
  ),
);

// disable redirect following
await api.get(
  '/redirect-check',
  options: ApiOptions(followRedirects: false),
);
```

`ApiOptions` fields:

| Field | Type | Default |
|---|---|---|
| `headers` | `Map<String, dynamic>?` | — |
| `contentType` | `String?` | — |
| `sendTimeout` | `Duration?` | from `ApiConfig` |
| `receiveTimeout` | `Duration?` | from `ApiConfig` |
| `extra` | `Map<String, dynamic>?` | — |
| `followRedirects` | `bool` | `true` |
| `maxRedirects` | `int` | `5` |

---

## File download

```dart
await api.download(
  '/reports/annual.pdf',
  '/storage/emulated/0/Download/annual.pdf',
  cancelToken: cancel,
  onReceiveProgress: (received, total) {
    if (total > 0) print('${(received / total * 100).toInt()}%');
  },
);
```

---

## `ApiException` hierarchy

Every exception has three fields:

```dart
e.message    // String — human-readable description
e.statusCode // int?  — HTTP status, null for network/timeout/cancel errors
e.data       // dynamic — raw response body from the server (null if not available)
```

| Type | `statusCode` | When thrown |
|---|---|---|
| `ApiNetworkException` | `null` | No connectivity / socket error |
| `ApiTimeoutException` | `null` | Connect / send / receive timeout |
| `ApiUnauthorizedException` | `401` | Refresh token rejected or missing after retry |
| `ApiRequestException` | `400` / `422` | Bad request or validation failure |
| `ApiServerException` | `403` / `404` / `429` / `5xx` | Server-side error |
| `ApiCancelledException` | `null` | Request cancelled via `ApiCancelToken` |
| `ApiUnknownException` | `null` | Anything else |

### Reading field-level validation errors from `data`

When the server returns a 400 or 422 with a structured body, the full raw body is available on `e.data`:

```dart
// server responds with:
// { "message": "Validation failed", "errors": { "email": ["is invalid"], "password": ["is too short"] } }

try {
  await api.post('/auth/register', data: body);
} on ApiRequestException catch (e) {
  final errors = (e.data as Json?)?['errors'] as Json?;

  final emailError    = (errors?['email']    as List?)?.first as String?;
  final passwordError = (errors?['password'] as List?)?.first as String?;
}
```

`data` is typed `dynamic` because response bodies vary by API. Cast safely before use.

---

## Error handling in a repository

```dart
Future<Either<Failure, List<Trip>>> getTrips() async {
  try {
    final res = await _dataSource.getTrips();
    return Right(res);
  } on Exception catch (e) {
    // ExceptionHandler maps ApiException subtypes → Failure
    return Left(ExceptionHandler.handle(e));
  }
}
```

---

## `TokenStorage`

The interface lives inside the api module. `TokenStorageImpl` is the built-in implementation backed by the `SecureStorage` of `core`. Keys stored:

| Key | Value |
|---|---|
| `auth_token` | access token |
| `refresh_token` | refresh token |
| `token_expiry` | expiry (cleared on `clearTokens`) |

Each is a `SecureValue`: a token the device refuses to delete counts as absent, and every start tries to delete it again.

To use a different storage backend, implement `TokenStorage` and register it in DI.

---

## DI wiring (injectable / get_it)

```dart
@module
abstract class AppModule {
  @lazySingleton
  FlutterSecureStorage get flutterSecureStorage => const FlutterSecureStorage();

  // TokenStorageImpl is registered automatically via @Singleton(as: TokenStorage)

  @lazySingleton
  ApiConfig get apiConfig => ApiConfig(baseUrl: Env.api.url);

  // One lock for everything that saves or clears the tokens.
  @lazySingleton
  Lock get sessionLock => Lock();

  @lazySingleton
  ApiClientFactory apiClientFactory(
    TokenStorage tokenStorage,
    Talker talker,
    SessionRefresher refresher,
    Lock sessionLock,
    ApiErrorInterpreter errors,
    List<ApiRequestHeadersProvider> headersProviders,
  ) => ApiClientFactory(
    tokenStorage: tokenStorage,
    talker: talker,
    refresher: refresher,
    sessionLock: sessionLock,
    errors: errors,
    headersProviders: () => headersProviders,
  );

  @lazySingleton
  @Named('protectedApiClient')
  ApiClient protectedApiClient(
    ApiConfig config,
    ApiClientFactory factory,
  ) =>
      factory.createProtected(config: config);

  @lazySingleton
  @Named('publicApiClient')
  ApiClient publicApiClient(
    ApiConfig config,
    ApiClientFactory factory,
  ) =>
      factory.createPublic(config: config);
}
```
