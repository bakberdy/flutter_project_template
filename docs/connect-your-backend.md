# Connect your backend

The template ships no backend and no sample data: every remote data source is
an interface, and the app refuses to start until each one has an
implementation. This guide moves one feature to a real server, then lists what
is left. The pattern is the same for every other data source.

## What `core` expects from your app

`core` has a Dio-based client (`ApiClient`) and no knowledge of any server: no
path, no field name, no error code. The app supplies what depends on the server
through three interfaces.

| Interface | Your job | Without your own |
| --- | --- | --- |
| `ApiErrorInterpreter` | Read an error answer: the typed `Failure` for a screen, why a session ended, whether the account is restricted or waits for its deletion, whether the service is unavailable. Return `null` for the request that reads the current user, so a refused answer cannot report itself again. | The app does not start. `StatusApiErrorInterpreter` (status code only) is a ready one to register while you write yours. |
| `SessionRefresher` | Renew the tokens: post the refresh token with the `Dio` you are given and return the new pair (and the account state the answer carries). Name the account of an access token: `core` sends a request again only with a token of the same account. | The Keycloak one is registered. |
| `ApiRequestHeadersProvider` | Add request headers (language, client version, anything your server wants). Add it to the list of header providers in `apps/client_app/lib/di/app_api_module.dart`. | `AcceptLanguageHeadersProvider` only |

Sign-in goes through Keycloak, and the template answers token renewal and the
current user from it, so it brings its own `SessionRefresher`: see
[Sign in with Keycloak](keycloak.md). Register your own only if your product
renews tokens in another way.

Register your implementations as singletons for the interface, in the app (or a
module of yours): with an `@Singleton(as: ...)` annotation in a package the
app's `@InjectableInit` includes, or in `configureDependencies` after the
modules, as the example does.

## The worked example: the app configuration

The `client_auth` module asks "must the app be updated, is maintenance
planned?" through `AppConfigRemoteDataSource`. The example is
`HttpAppConfigRemoteDataSource`:

1. **The implementation**
   (`modules/client_auth/lib/src/common/data/datasources/http_app_config_remote_data_source.dart`)
   calls `GET /app-config` with the public `ApiClient`, reads the JSON of its
   doc comment into `AppConfigModel` and throws `FormatException` for an answer
   it cannot read. The repository above it already turns `ApiException` and
   `FormatException` into typed failures. Change `fromJson` and `path` to your
   server.
2. **The registration** (`apps/client_app/lib/di/connect_backend_example.dart`)
   puts it in the container:

   ```dart
   await useHttpAppConfig(sl);
   ```

   Add that line after the modules in `apps/client_app/lib/di/di.dart`, before
   `ensureRemoteDataSourcesRegistered`, and put your address into `API_URL` of
   `config/env/client/config.<flavor>.json`.
3. **The test**
   (`apps/client_app/test/di/connect_backend_example_test.dart`) runs the
   registered data source against a stub HTTP server: the answer is read, both
   blocks are optional, an unreadable answer is a format error and a refused
   request is an `ApiException`. Copy it for your own data sources.

Both files are marked as the example in their doc comments. Delete them when
you have your own data sources.

## What is left

`appRemoteDataSources` in `apps/client_app/lib/di/di.dart` lists every data
source interface of `core`, `shared` (`sharedRemoteDataSources`: the current
user, answered by Keycloak) and the modules. For each one the template does not
answer itself: write the implementation (the interface documents what to send,
return and throw), register it, and add a test like the one above. At start `ensureRemoteDataSourcesRegistered` throws
`MissingRemoteDataSourceError`, naming every interface that has no
implementation yet, so the app runs only once the list is complete.

## Push and Google services

Push is not a data source: `client_notifications` ships its push repository, Firebase
Cloud Messaging in a `gms` build and none in a `no-gms` build (the `SERVICES`
define). Your backend receives the token through `PushTokenDataSource` and
sends pushes with the data keys of
[`modules/client_notifications/docs/push.md`](../modules/client_notifications/docs/push.md),
which also lists the `FIREBASE_*` env keys to fill in.

## Samples in tests

The in-memory samples of every data source live in
`packages/client_test_support`, a dev dependency that shipped code never
imports. `ClientFakeEnvironment` registers them, so widget and app tests run
without a server. They behave as one world (`SampleWorld`): the account that
is signed in is the profile account, its consents are the settings consents, and
deleting it ends the session. Keep your own implementations consistent with
each other the same way your server does.
