# Secrets of the workflows

Every secret the workflows read, in one table. Add them under **Settings →
Secrets and variables → Actions**, to the GitHub environment of the flavor
(`client-development` or `client-production`) when the value differs per
flavor, otherwise to the repository. `<FLAVOR>` is `DEVELOPMENT` or
`PRODUCTION`. Pull request validation, the golden update and the dummy-brand
check need no secret.

| Secret | Used by | Value |
| --- | --- | --- |
| `APP_STORE_CONNECT_KEY_ID` | iOS delivery | App Store Connect API key id |
| `APP_STORE_CONNECT_ISSUER_ID` | iOS delivery | App Store Connect issuer id |
| `APP_STORE_CONNECT_API_KEY` | iOS delivery | The `.p8` PEM, or its base64 |
| `IOS_TEAM_ID` | iOS delivery | Apple Developer team id used for manual signing; overrides `BRAND_IOS_TEAM_ID` |
| `IOS_BUILD_CERTIFICATE_BASE64` | iOS delivery | Base64 of the Apple Distribution `.p12` |
| `IOS_BUILD_CERTIFICATE_PASSWORD` | iOS delivery | Password of the `.p12` |
| `IOS_BUILD_PROVISION_PROFILE_BASE64_<FLAVOR>` | iOS delivery | Base64 of the App Store `.mobileprovision` of the flavor |
| `IOS_PROVISIONING_PROFILE_NAME_<FLAVOR>` | iOS delivery | Exact name of that profile |
| `ANDROID_KEYSTORE_BASE64_<FLAVOR>` | Android delivery | Base64 of the upload `.jks` of the flavor |
| `ANDROID_KEYSTORE_PASSWORD_<FLAVOR>` | Android delivery | `storePassword` of the keystore |
| `ANDROID_KEY_ALIAS_<FLAVOR>` | Android delivery | `keyAlias` |
| `ANDROID_KEY_PASSWORD_<FLAVOR>` | Android delivery | `keyPassword` |
| `PLAY_STORE_SERVICE_ACCOUNT_JSON` | Android delivery | Full Google Play service account JSON |
| `<FLAVOR>_API_URL` | both | `API_URL` of `config/env/client/config.<flavor>.json` |
| `<FLAVOR>_ENABLE_LOGGING` | both | `ENABLE_LOGGING` of the same file |
| `<FLAVOR>_ENABLE_ANALYTICS` | both | `ENABLE_ANALYTICS` |
| `<FLAVOR>_ANALYTICS_API_KEY` | both | `ANALYTICS_API_KEY` |
| `<FLAVOR>_ENABLE_CRASHLYTICS` | both | `ENABLE_CRASHLYTICS` |

The `<FLAVOR>_<KEY>` secrets hold the values of the env file, because the
ignored `config.<flavor>.json` does not exist in CI; Fastlane passes each as a
`--dart-define` and fails naming the secret when one is empty. Brand values
are not secrets: they come from the committed `config/brand/brand.<flavor>.json`.

The Firebase keys of push are optional secrets: `<FLAVOR>_FIREBASE_API_KEY`,
`<FLAVOR>_FIREBASE_PROJECT_ID`, `<FLAVOR>_FIREBASE_MESSAGING_SENDER_ID` and
`<FLAVOR>_FIREBASE_ANDROID_APP_ID` (Android) or `<FLAVOR>_FIREBASE_IOS_APP_ID`
(iOS). The workflows pass each one that is set; without them push stays
unavailable.

`<FLAVOR>_OIDC_ISSUER` and `<FLAVOR>_OIDC_CLIENT_ID` are optional too: set them
and the build signs people in through that provider
([`docs/keycloak.md`](../../docs/keycloak.md)). Store builds pass `SERVICES=gms` themselves: Google Play and the
App Store get the build with Google services.

An env key the workflows do not pass is empty in a store build. To pass
another key, for example `GOOGLE_IOS_CLIENT_ID` and `GOOGLE_SERVER_CLIENT_ID`
for Google sign-in, add it to `config.example.json`, to `DART_DEFINE_KEYS` in
both `fastlane/helpers.rb` files and to the `env` block of both deploy
workflows, and add the matching `<FLAVOR>_<KEY>` secret.
