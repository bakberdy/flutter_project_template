# client_auth

Sign-in, registration, phone verification, app update and maintenance notices, and the intent a signed-out person leaves behind when a wall sends them to sign-in.

Profile, sessions, account status and preferences do not belong to this module. The package exposes only localization delegates, DI registration and route contracts.

## Data sources

Every remote call is a Dart interface in `data/datasources/`. Each interface documents what a real implementation must send, return and throw. The module ships no implementation of them: the app registers its own (the module lists them in `clientAuthRemoteDataSources`, and the app refuses to start while one is missing); the mappers, repositories, use cases and screens stay. The Apple and Google identity providers are the SDK ones.

A build with `OIDC_ISSUER` signs people in through Keycloak instead
([`docs/keycloak.md`](../../docs/keycloak.md)): the `sign_in_with_browser`
feature opens Keycloak's page in the system browser, and the data sources of
the app's own sign-in (`clientAuthOwnSignInDataSources`) are not required. Its
data source, `BrowserAuthorizationDataSource`, is implemented here with
`flutter_appauth`; tests replace it with `FakeBrowserAuthorizationDataSource`.

For tests, `packages/client_test_support` holds an in-memory sample of each interface:

| Interface | Sample (tests only) |
| --- | --- |
| `AuthRemoteDataSource` | `SampleAuthDataSource` |
| `PhoneVerificationRemoteDataSource` | `SamplePhoneVerificationDataSource` |
| `RegistrationRemoteDataSource` | `SampleRegistrationDataSource` |
| `LegalDocumentsRemoteDataSource` | `SampleLegalDocumentsDataSource` |
| `LegalDocumentTextRemoteDataSource` | `SampleLegalDocumentTextDataSource` |
| `AppConfigRemoteDataSource` | `SampleAppConfigDataSource` |

A signed-in account of the samples is the `SampleIdentity` of `SampleWorld` (in `client_test_support`), which the profile and settings samples read too.

## What the samples do in tests

- Any valid phone number (E.164) works, with the code `123456`.
- A number with no account registers first and signs in afterwards.
- These numbers play the special cases:

  | Number | Result |
  | --- | --- |
  | `+15550000100` | signs in to an active account |
  | `+15550000101` | signs in; a new consent version is reported |
  | `+15550000102` | signs in to an account suspended for seven days |
  | `+15550000103` | signs in to a blocked account |
  | `+15550000104` | refused: the account waits for its deletion |
  | `+15550000105` | the code that is sent has already expired |
  | `+15550000106` | the SMS cannot be delivered |
  | `+15550000107` | owned by another account: verifying it offers to link |

- A wrong code costs one of three attempts; after that the code is unusable. Codes are limited per number and per device, and a new one can be requested after a delay.
- Registration asks for a name and the consents of `SampleConsentCatalog`. The catalog (consent list, required flags, document version) is the data source's answer; replace `SampleConsentCatalog.consents` to play another list.
- `SampleAppleIdentityProvider` and `SampleGoogleIdentityProvider` simulate Apple and Google sign-in with made-up credentials.

## Switches

Every sample has a `behavior` (`SampleCalls`, in `client_test_support`): a delay for all calls, and per operation a call count, `hold` / `release`, and `failNext`, `failNextOffline`, `failNextTimeout`. The operation names are constants on the sample (`SampleAuthDataSource.verifySmsCodeOp`). `SampleAppConfigDataSource` also has `state` and `config`, and the Apple provider has `available`, `cancelled` and `sdkFails`.
