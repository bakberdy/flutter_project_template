# client_preferences

The settings of the app: interface language, theme, consents and the legal documents. The module owns their persistence, navigation, localization, dependency injection and assets.

The public localization configuration is the single locale source of truth for the client app. Internal context extensions expose module localization and assets as `context.l10n` and `context.assets` only inside the package.

## What the module shows

- Language (system, ru, kk, en) and theme (system, light, dark). Both apply at once and are kept on the device, so they survive a restart.
- Consents. Which consents exist, their texts and their state come from the settings data source. A consent that is a condition of the account is shown as given and cannot be changed.
- Legal documents. The list and the pages are open without a signed-in user; the last downloaded copy is kept for reading without a connection. A page can be read in ru, kk or en.

## Data sources

Two data sources talk to a backend. Each is a Dart interface in `data/datasources/` that documents what an implementation must do, return and throw, and each has one implementation that answers from memory (`Sample...`, marked with `SampleDataSource` from `core`):

| Interface | Sample | What it answers |
| --- | --- | --- |
| `SettingsDataSource` | `SampleSettingsDataSource` | three consents (terms fixed, two optional and off), the chosen interface language |
| `LegalDocumentsDataSource` | `SampleDocumentsDataSource` | two placeholder documents in ru, kk and en |

When someone is signed in, the consents of `SettingsDataSource` are those of the signed-in `SampleIdentity` (`SampleWorld` in `core`), the same account the profile module shows; otherwise they are held locally. The module lists its interfaces in `clientPreferencesRemoteDataSources`.

A sample has `calls` (a `SampleCalls` of `core`) to delay answers, hold them, and make the next call fail with no connection, a timeout or an error answer.

To connect a backend, write an implementation of the interface, register it in the dependency injection of the app in place of the sample, and leave domain and presentation as they are. Failures are `ApiException`s of `core`; the repositories map them to failures.

`AcceptLanguageHeadersProvider` adds the interface language to the requests of the app's API client, for a backend that writes its texts in it.
