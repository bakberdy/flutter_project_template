# Connect your backend

The template runs on in-memory sample data. This guide moves one feature to a
real server, then lists what is left. The pattern is the same for every other
data source.

## What `core` expects from your app

`core` has a Dio-based client (`ApiClient`) and no knowledge of any server: no
path, no field name, no error code. The app supplies what depends on the server
through three interfaces; the template registers a sample of each.

| Interface | Your job | Template sample |
| --- | --- | --- |
| `ApiErrorInterpreter` | Read an error answer: the typed `Failure` for a screen, why a session ended, whether the account is restricted or waits for its deletion, whether the service is unavailable. Return `null` for the request that reads the current user, so a refused answer cannot report itself again. | `SampleApiErrorInterpreter` (camelCase envelope of `SampleCalls.backendError`), `StatusApiErrorInterpreter` when none is registered (status code only) |
| `SessionRefresher` | Renew the tokens: post the refresh token with the `Dio` you are given and return the new pair (and the account state the answer carries). | `SampleSessionRefresher` |
| `ApiRequestHeadersProvider` | Add request headers (language, client version, anything your server wants). Register it on `ApiClientFactory` in `configureDependencies`. | `AcceptLanguageHeadersProvider` only |

Register your implementations as singletons for the interface, in the app (or a
module of yours), and delete the samples' registration: a sample is registered
by its `@Singleton(as: ...)` annotation, so the clean way is to stop listing
the sample's package or to replace the registration after `sl.init()` as the
example does.

## The worked example: the app configuration

The `client_auth` module asks "must the app be updated, is maintenance
planned?" through `AppConfigRemoteDataSource`. The example is
`HttpAppConfigRemoteDataSource`:

1. **The implementation**
   (`modules/client_auth/lib/src/features/app_update/data/datasources/http_app_config_remote_data_source.dart`)
   calls `GET /app-config` with the public `ApiClient`, reads the JSON of its
   doc comment into `AppConfigModel` and throws `FormatException` for an answer
   it cannot read. The repository above it already turns `ApiException` and
   `FormatException` into typed failures. Change `fromJson` and `path` to your
   server.
2. **The registration** (`apps/client_app/lib/di/connect_backend_example.dart`)
   replaces the sample in the container:

   ```dart
   await useHttpAppConfig(sl);
   ```

   Add that line after `sl.init()` in `apps/client_app/lib/di/di.dart`, and put
   your address into `API_URL` of `config/env/client/config.<flavor>.json`.
3. **The test**
   (`apps/client_app/test/di/connect_backend_example_test.dart`) runs the
   registered data source against a stub HTTP server: the answer is read, both
   blocks are optional, an unreadable answer is a format error and a refused
   request is an `ApiException`. Copy it for your own data sources.

Both files are marked as the example in their doc comments. Delete them when
you have your own data sources.

## The DummyJSON demo backend

The app can run against the public demo server <https://dummyjson.com>, so the
whole path (sign-in, token refresh, current user, profile) works on a real
API. Put the address into `API_URL` of `config/env/client/config.<flavor>.json`:

```json
{ "API_URL": "https://dummyjson.com" }
```

With a real `API_URL` (not empty, not `YOUR_API_URL`) `configureDependencies`
calls `useDummyJson` (`apps/client_app/lib/di/use_dummy_json.dart`), which
replaces these samples:

| What | Replaced by |
| --- | --- |
| `ApiErrorInterpreter` | `DummyJsonApiErrorInterpreter`: reads `{"message": ...}`; a refused sign-in gets the code `INVALID_CREDENTIALS` |
| `SessionRefresher` | `DummyJsonSessionRefresher`: `POST /auth/refresh` |
| `PasswordAuthRemoteDataSource` | `HttpPasswordAuthRemoteDataSource`: `POST /auth/login` |
| `OwnProfileRemoteDataSource`, `UserProfileRemoteDataSource` | `GET /auth/me` |
| `ProfileEditorRemoteDataSource` | `GET /auth/me`, `PUT /users/{id}` |

Sign in from the phone screen with "Sign in with password". The server's test
users are listed at <https://dummyjson.com/users> (for example `emilys` /
`emilyspass`). Without a backend the same screen accepts `sample` / `sample`.

Limits of the demo server:

- It has no phone codes, Apple or Google sign-in, registration, notifications,
  settings, sessions, photos, data export or account deletion. Those stay on
  their samples, so a production build still needs `ALLOW_SAMPLE_DATA`.
- `PUT /users/{id}` is answered but not stored. The profile editor keeps the
  saved name in memory (`BackendUserReader`) until the app restarts.
- It has no account status, phone verification or creation date: the account is
  active with a verified phone.

A repository is a singleton created at `init` over the sample, so replacing a
data source after `init` also registers the repository again (see
`useHttpPasswordAuth` and `useHttpProfile`), and must happen before anything
resolves it.

## What is left

`appRemoteDataSources` in `apps/client_app/lib/di/di.dart` lists every data
source interface that still has a sample. For each: write the implementation
(the interface documents what to send, return and throw), register it in place
of the sample, add a test like the one above. When the list holds no sample,
a production build starts without `ALLOW_SAMPLE_DATA`. A production build that
still finds one refuses to start and names it.

## The sample world

While samples remain, they behave as one world (`SampleWorld` in `core`): the
account that signs in is the profile account, its consents are the settings
consents, and deleting it ends the session. Once you replace one data source,
that source no longer reads the world: keep your replacements consistent with
each other (the same account, the same consents), the way your server does.
