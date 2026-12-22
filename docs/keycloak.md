# Sign in with Keycloak

Set `OIDC_ISSUER` and the app signs people in through a Keycloak realm: they
sign in or register on Keycloak's page in the system browser and come back
signed in. The app has no password form. Without `OIDC_ISSUER` the app shows
its own sign-in screens, and you implement their data sources.

## What a build with `OIDC_ISSUER` does

| Step | How |
| --- | --- |
| Sign in, create an account | Authorization code with PKCE (S256) in the system browser ([RFC 8252](https://www.rfc-editor.org/rfc/rfc8252)). "Create account" opens the registration page (`prompt=create`) |
| Server addresses | Read from the issuer's discovery document, so no server path is in the app |
| Session | The access and refresh tokens are kept in the secure storage, so the person stays signed in after a restart, without a connection too |
| Requests to your services | `protectedApiClient` sends the access token |
| Renewal | `core` renews the tokens when a request answers 401 |
| Ended session | Keycloak refuses the refresh with `invalid_grant`; the app shows its "Sign in" or "You were signed out" prompt |
| Sign out | The session ends in Keycloak, so the next sign-in asks for the password again |
| Current user | The realm's user info endpoint |

The current user is read from these claims:

| Claim | Field of `User` |
| --- | --- |
| `sub` | `id` |
| `name` | `displayName` |
| `email` | `email` |
| `phone_number_verified` | `isVerified`: a verified phone number, never a verified e-mail |
| `created_at` (milliseconds, optional) | `createdAt` |

Keycloak has no account status, so the user is always `active`: a disabled
account can neither sign in nor renew its tokens.

## What the app no longer shows

The app's own sign-in by phone, Apple and Google, its registration with
consents and its phone verification are not shown, and their data sources
(`clientAuthOwnSignInDataSources`) are not required. Their code stays in
`client_auth`.

So there is no `/sign-up` or `/phone-verification` page, and
`RequirePhoneVerification` cannot be completed. Verify phone numbers in
Keycloak (it reports `phone_number_verified`), or add a verification of your
own.

## What you still implement

Every other data source in `appRemoteDataSources`
([Connect your backend](connect-your-backend.md)) and an `ApiErrorInterpreter`
(`StatusApiErrorInterpreter`, status codes only, is a ready one). A product
that reads the current user or logs out in another way registers its own
`UserRemoteDataSource` and `SessionRefresher` instead of the Keycloak ones.

## Configuration

| Key in `config/env/client/config.<flavor>.json` | Value |
| --- | --- |
| `OIDC_ISSUER` | The realm, for example `https://id.example.com/realms/app`. Must be `https` except in a development build |
| `OIDC_CLIENT_ID` | The public client of the app, for example `mobile-app` |

The redirect address is the bundle id of the flavor as a scheme, in lower
case: `<bundle id>:/oauth2redirect` (`BRAND_BUNDLE_ID` of
`config/brand/brand.<flavor>.json`).

A release takes the two keys from the `<FLAVOR>_OIDC_ISSUER` and
`<FLAVOR>_OIDC_CLIENT_ID` secrets ([secrets](../.github/docs/secrets.md)).

## The realm

The client of the app needs:

- **Client authentication off** (a public client), **Standard flow** only and
  PKCE method **S256**.
- **Valid redirect URIs**: `<bundle id>:/oauth2redirect` of every flavor.
- The client scopes `openid`, `profile`, `email`, `phone` and
  `offline_access`. Keycloak gives the `offline_access` role to new users;
  a user imported without it cannot sign in.
- An audience mapper for every service the app calls, if the service checks
  the audience of the token.
- Optional: a "User Property" mapper of `createdTimestamp` to the claim
  `created_at` (type `long`, in the user info), for `User.createdAt`.

In the realm, **User registration** must be on for "Create account".

### How long people stay signed in

The app asks for `offline_access`, so the session is an offline session: it
ends after **30 days without use** (**Realm settings → Sessions → Offline
Session Idle**). Without it Keycloak's defaults end a session after 30 minutes
without use and 10 hours in all. The access token lives as long as "Access
Token Lifespan" says (5 minutes by default); the app renews it by itself.

To end one person's session, open **Sessions** in the admin console's menu and
choose **Revoke** on its row; a user's own Sessions tab does not list offline
sessions. The app notices at its next renewal, at the latest when its access
token expires, and says the session ended. A service that only checks the
token itself accepts it until then.

## Run it locally

You need a Keycloak with a realm set up as above. If you use the Go backend
template, its `keycloak/` folder starts one.

Put the addresses into `config/env/client/config.development.json`:

```json
"API_URL": "http://localhost:8082",
"OIDC_ISSUER": "http://localhost:8180/realms/app",
"OIDC_CLIENT_ID": "mobile-app"
```

The app still refuses to start while another data source is missing. Until your
backend implements them, run the development entry point
`apps/client_app/dev/sample_backend_main.dart`: Keycloak is real, and every
other data source answers with sample data. It never goes into a release.

**iOS simulator** (it reaches your computer as `localhost`):

```bash
make client-dev PLATFORM=ios TARGET=dev/sample_backend_main.dart
```

**Android emulator or device.** `localhost` on a device is the device itself,
so forward the ports of Keycloak and of your services first:

```bash
adb reverse tcp:8180 tcp:8180
```

```bash
adb reverse tcp:8082 tcp:8082
```

```bash
make client-dev TARGET=dev/sample_backend_main.dart
```

Add `SERVICES=no-gms` for the build without Google services.

Only development builds may use `http`: iOS allows it for local addresses
(a build phase of the Xcode project adds that to the built `Info.plist`), and
the Android `development` flavor allows cleartext traffic. A production build
refuses an `http` issuer.

## What can go wrong

| What the person did or what happened | What the app does |
| --- | --- |
| Closed the browser | Stays on the sign-in screen, no error |
| The device has no browser | Says so |
| No connection, or Keycloak is down | Says so; the person tries again |
| Keycloak refused the sign-in | Says so |
| The session ended | The session-end prompt |
