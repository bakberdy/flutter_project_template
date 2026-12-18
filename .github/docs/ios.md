# iOS CI/CD (step by step)

## Step 1 — `apps/client_app/ios/keys/.env` (local Fastlane)

Copy `apps/client_app/ios/keys/.env.example` → `apps/client_app/ios/keys/.env`. Paths are relative to `apps/client_app/ios/` unless absolute.

**Same names as GitHub for shared values** (the GitHub secret names are in [`secrets.md`](secrets.md)):


| Key                                            | Meaning                                 |
| ---------------------------------------------- | --------------------------------------- |
| `APP_STORE_CONNECT_API_KEY_PATH`               | Path to App Store Connect API `.p8`     |
| `APP_STORE_CONNECT_KEY_ID`                     | API key id                              |
| `APP_STORE_CONNECT_ISSUER_ID`                  | Issuer id                               |
| `IOS_TEAM_ID`                                  | Apple Developer Team ID                 |
| `IOS_BUILD_CERTIFICATE_PATH`                   | Distribution `.p12` path                |
| `IOS_BUILD_CERTIFICATE_PASSWORD`               | `.p12` password                         |
| `IOS_PROVISIONING_PROFILE_NAME_DEVELOPMENT`    | Exact profile name (development bundle) |
| `IOS_PROVISIONING_PROFILE_NAME_PRODUCTION`     | Exact profile name (production bundle)  |
| `IOS_BUILD_PROVISION_PROFILE_PATH_DEVELOPMENT` | Path to development `.mobileprovision`  |
| `IOS_BUILD_PROVISION_PROFILE_PATH_PRODUCTION`  | Path to production `.mobileprovision`   |


## Step 2 — App Store Connect API key

**App Store Connect → Users and Access → Integrations → App Store Connect API → Generate API Key.**

- Role: **App Manager** (or Admin).
- You get: `.p8` file → `APP_STORE_CONNECT_API_KEY_PATH` in `.env`, plus `APP_STORE_CONNECT_KEY_ID` and `APP_STORE_CONNECT_ISSUER_ID`.

## Step 3 — Distribution certificate (`.p12` + password)

1. **Keychain Access** → **Certificate Assistant** → **Request a Certificate From a Certificate Authority** → save the CSR to disk.
2. **developer.apple.com** → **Certificates** → add **Apple Distribution** → upload that CSR.
3. **Keychain** → **login** → find the new **Apple Distribution** cert → **Export** → set a password → save as `.p12` under `apps/client_app/ios/keys/`. Set `IOS_BUILD_CERTIFICATE_PATH` and `IOS_BUILD_CERTIFICATE_PASSWORD` in `.env` (and cert secrets in Step 6 for CI).

## Step 4 — Provisioning profiles (one per flavor)

**developer.apple.com** → **Profiles** → **Register a New Profile** → type **App Store** → pick each app ID (per flavor) → link the **Apple Distribution** cert from step 3 → download each `.mobileprovision`.

Use the profile **Name** exactly as in `IOS_PROVISIONING_PROFILE_NAME_`*; file paths in `IOS_BUILD_PROVISION_PROFILE_PATH_*`.

## Step 5 — Deploy locally (Fastlane + Makefile)

One-time: `cd apps/client_app/ios && bundle install`.

From **repo root**:

```bash
make client-ios-deploy-prod
# or: client-ios-deploy-dev
```

Runs `beta_production` / `beta_development` (IPA + TestFlight). Requires Step 1 `.env` and `CI` **unset** so Fastlane uses JSON for dart-defines .

## Step 6 — GitHub Actions secrets

**Repo → Settings → Secrets and variables → Actions → New repository secret.**


The secrets are listed, with their values, in the table of [`secrets.md`](secrets.md).

**Base64 for GitHub (macOS, run from repository root):** use the same paths as in `apps/client_app/ios/keys/.env` (`IOS_BUILD_PROVISION_PROFILE_PATH_`*, `IOS_BUILD_CERTIFICATE_PATH`), or the paths below if they match your files. Paste the clipboard output into the secret value (no quotes).

```bash
# Distribution .p12 → secret IOS_BUILD_CERTIFICATE_BASE64
base64 -i apps/client_app/ios/keys/cert.p12 | tr -d '\n' | pbcopy

# Development .mobileprovision → secret IOS_BUILD_PROVISION_PROFILE_BASE64_DEVELOPMENT
base64 -i apps/client_app/ios/keys/profiles/clientappdevelopmentprofile.mobileprovision | tr -d '\n' | pbcopy

# Production .mobileprovision → secret IOS_BUILD_PROVISION_PROFILE_BASE64_PRODUCTION
base64 -i apps/client_app/ios/keys/profiles/clientappproductionprofile.mobileprovision | tr -d '\n' | pbcopy
```

If your filenames differ, only change the path after `-i` (match `IOS_BUILD_PROVISION_PROFILE_PATH_DEVELOPMENT` etc.). On Linux, use `base64 -w0 file | xclip -selection clipboard` (or `wl-copy`) instead of `tr … | pbcopy`.

**Build config:** the `<FLAVOR>_<KEY>` secrets (the same JSON keys as `config/env/client/config.example.json`) are described in [`secrets.md`](secrets.md). A workflow run for a flavor needs that flavor's profile pair and build-config secrets, and every shared secret.

## Step 7 — CI: what runs and how

- **Workflow:** `.github/workflows/client-ios-deploy.yml` is reusable only from the Client release pipeline. It validates signing material, enforces the Swift Package Manager-only setup, builds the IPA, and uploads it to TestFlight.
- **Tag releases:** `.github/workflows/client-release.yml` triggers directly from `client-development-v<MAJOR.MINOR.PATCH>` or `client-production-v<MAJOR.MINOR.PATCH>`. The tag version must already match `apps/client_app/pubspec.yaml`.
- **Artifact:** on success, the job uploads `apps/client_app/build/ios/ipa/*.ipa` as `ios-<flavor>-ipa`.
- **Deployment environments:** Create the GitHub environments `client-development` and `client-production`. Put the flavor-specific secrets in the matching environment. Deployments cannot be started manually.

## Reference (quick)


| Flutter flavor | Bundle ID                             | Config JSON (local / `dart-define-from-file`) |
| -------------- | ------------------------------------- | --------------------------------------------- |
| `development`  | `<BRAND_BUNDLE_ID of brand.development.json>` | `config/env/client/config.development.json`          |
| `production`   | `<BRAND_BUNDLE_ID of brand.production.json>`             | `config/env/client/config.production.json`           |



| Fastlane lane      | Flavor      |
| ------------------ | ----------- |
| `beta_development` | development |
| `beta_production`  | production  |


**Dart / compile-time defines:** `Env` in `modules/core/lib/config/env.dart` reads values with `String/bool/int.fromEnvironment(...)`; code uses `Env.*` directly. **Local:** `config/*.json`. **CI:** secrets `<FLAVOR>_<KEY>` (see [`secrets.md`](secrets.md)). New key: add to `config.example.json`, `DART_DEFINE_KEYS` in `ios/fastlane/helpers.rb`, a field in `Env`, and the workflow `env` for the iOS job. **Brand:** `BrandConfig` reads `config/brand/brand.<flavor>.json` the same way; Fastlane and the workflow pass each of its keys as its own `--dart-define` (they are not secrets, so there are no secrets for them). Native values (app name, bundle id, deep-link hosts) are generated by `make config` and checked by `apply_config.dart --check`.

**Android CI:** [.github/docs/android.md](android.md)
