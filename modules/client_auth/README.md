# client_auth

Sign-in through Keycloak, changing the password and the e-mail address there, app update and maintenance notices, and the intent a signed-out person leaves behind when a wall sends them to sign-in.

Profile, sessions, account status and preferences do not belong to this module. The package exposes only localization delegates, DI registration and route contracts.

## Sign-in

The `sign_in_with_browser` feature opens Keycloak's page in the system browser
([`docs/keycloak.md`](../../docs/keycloak.md)). The
`change_sign_in_detail` feature opens the pages for a new password and a new
e-mail address the same way; other modules open its screens by path
(`ClientAuthPaths.changePassword`, `ClientAuthPaths.changeEmail`).

Both use `BrowserAuthorizationDataSource` (in `common`), which is implemented
here with `flutter_appauth`; tests replace it with
`FakeBrowserAuthorizationDataSource`.

## Data sources

Every other remote call is a Dart interface in `data/datasources/`. Each
interface documents what a real implementation must send, return and throw.
The module ships no implementation of them: the app registers its own (the
module lists them in `clientAuthRemoteDataSources`, and the app refuses to
start while one is missing).

For tests, `packages/client_test_support` holds an in-memory sample:

| Interface | Sample (tests only) |
| --- | --- |
| `AppConfigRemoteDataSource` | `SampleAppConfigDataSource` |

A signed-in account of the samples is the `SampleIdentity` of `SampleWorld`
(in `client_test_support`), which the profile and settings samples read too.

## Switches

Every sample has a `behavior` (`SampleCalls`, in `client_test_support`): a
delay for all calls, and per operation a call count, `hold` / `release`, and
`failNext`, `failNextOffline`, `failNextTimeout`. The operation names are
constants on the sample. `SampleAppConfigDataSource` also has `state` and
`config`.
