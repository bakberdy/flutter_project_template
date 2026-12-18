# client_auth

Sign-in, registration, phone verification, app update and maintenance notices, and the intent a signed-out person leaves behind when a wall sends them to sign-in.

Profile, sessions, account status and preferences do not belong to this module. The package exposes only localization delegates, DI registration and route contracts.

## Data sources

Every remote call is a Dart interface in `data/datasources/`. Each interface documents what a real implementation must send, return and throw. The module ships one implementation per interface, a `Sample<Name>` class in the same folder. It is registered in the module's DI, so the app runs without a server. A real app replaces it with its own implementation of the interface; the mappers, repositories, use cases and screens stay.

| Interface | Sample |
| --- | --- |
| `AuthRemoteDataSource` | `SampleAuthDataSource` |
| `PhoneVerificationRemoteDataSource` | `SamplePhoneVerificationDataSource` |
| `RegistrationRemoteDataSource` | `SampleRegistrationDataSource` |
| `LegalDocumentsRemoteDataSource` | `SampleLegalDocumentsDataSource` |
| `LegalDocumentTextRemoteDataSource` | `SampleLegalDocumentTextDataSource` |
| `AppConfigRemoteDataSource` | `SampleAppConfigDataSource` |

A sample implements `SampleDataSource`, so a production build refuses to start while one is registered. The module lists its interfaces in `clientAuthRemoteDataSources`. A signed-in account is the `SampleIdentity` of `SampleWorld` (in `core`), which the profile and settings samples read too. The sample account table is in the root README, "Sample data".

## What the samples do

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
- Apple and Google sign-in are simulated with made-up credentials. The real identity providers stay available.

## Switches

Build defines:

- `SAMPLE_APP_STATE`: `normal` (default), `optionalUpdate`, `requiredUpdate`, `maintenanceSoon` or `maintenanceNow`. Maintenance times show in the device's time zone and language format.
- `SAMPLE_IDENTITY_PROVIDERS`: `simulated` (default) or `real`.

At run time and in tests, every sample has a `behavior` (`SampleCalls`, from `core`): a delay for all calls, and per operation a call count, `hold` / `release`, and `failNext`, `failNextOffline`, `failNextTimeout`. The operation names are constants on the sample (`SampleAuthDataSource.verifySmsCodeOp`). `SampleAppConfigDataSource` also has `state` and `config`, and the Apple provider has `available`, `cancelled` and `sdkFails`.

## Pending intent

`PendingIntent` remembers one destination (a main tab) or one action (a string `type` with an optional `argument`) while a signed-out person signs in. The app registers a handler per action type in `PendingActionRegistry`; the module resumes the intent after sign-in or registration and asks before running an action.
