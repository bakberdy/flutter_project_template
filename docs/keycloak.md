# Sign in with Keycloak

The app signs people in through a Keycloak realm, and in no other way: they
sign in or register on Keycloak's page in the system browser and come back
signed in. The app has no password form. It does not start without
`OIDC_ISSUER`.

## What the app does

| Step | How |
| --- | --- |
| Sign in, create an account | Authorization code with PKCE (S256) in the system browser ([RFC 8252](https://www.rfc-editor.org/rfc/rfc8252)). "Create account" opens the registration page (`prompt=create`) |
| Server addresses | Read from the issuer's discovery document, so no server path is in the app |
| Change password | The same sign-in with `kc_action`: Keycloak asks for the password, then shows its own page ([below](#change-the-password)) |
| Session | The access and refresh tokens are kept in the secure storage, so the person stays signed in after a restart, without a connection too |
| Requests to your services | `protectedApiClient` sends the access token |
| Renewal | `core` renews the tokens when a request answers 401 and sends the request again, twice at most and only with a token of the account it was first sent for (the `sub` of the two access tokens) |
| Ended session | Keycloak refuses the refresh with `invalid_grant`, or your service still refuses a token that was just renewed; the app shows its "Sign in" or "You were signed out" prompt |
| Sign out | The app waits for a running renewal, ends the session in Keycloak with the last refresh token and clears the device whatever Keycloak answers. The next sign-in asks for the password again |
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

## Change the password

The Profile tab has an entry for it. It opens a page of the app
(`ClientAuthPaths.changePassword`) that says what happens next, and its button
opens Keycloak's page in the browser: a sign-in with
`kc_action=UPDATE_PASSWORD`, which leads back to the app. The app has no form
for a password.

What the app does with the answer:

- **The new tokens replace the stored ones**, after "Cancel" too. If the person
  ticked "Sign out from other devices", the old ones no longer work. The app
  then ends the replaced session in Keycloak, and a renewal waits until the new
  tokens are stored.
- **The tokens of another account are never stored.** The person signs in
  before the page opens and may do it with any account, so the app compares the
  `sub` with the current user. It ends the other session, stays signed in and
  says that the other account was changed.

The e-mail address can't be changed in the app. Your staff do that in Keycloak's
admin console, and the app shows the new address once it loads the user again.

## Phone verification

The app has no page that verifies a phone number. `User.isVerified` mirrors the
claim `phone_number_verified`, so verify phone numbers in Keycloak, or add a
verification of your own.

## What you still implement

Every other data source in `appRemoteDataSources`
([Connect your backend](connect-your-backend.md)) and an `ApiErrorInterpreter`
(`StatusApiErrorInterpreter`, status codes only, is a ready one). A product
that reads the current user or logs out in another way registers its own
`UserRemoteDataSource` and `SessionRefresher` instead of the Keycloak ones. The
`id` of its user stays the `sub` of the tokens: the app compares the two before
it keeps the session of a changed password, and refuses it when they differ.

- `UserRemoteDataSource.logOut` gets the refresh token. It is called a second
  time when a renewal replaced that token meanwhile; the device holds no access
  token any more then.
- `SessionRefresher.accountOf` names the account of an access token. When it
  answers null, a request that finds another access token stored than its own
  fails with its 401 and is not sent again: of several requests in flight when
  the token expires, only the first is.

## Configuration

| Key in `config/env/client/config.<flavor>.json` | Value |
| --- | --- |
| `OIDC_ISSUER` | The realm, for example `https://id.example.com/realms/app`. Must be `https` except in a development build |
| `OIDC_CLIENT_ID` | The public client of the app, for example `mobile-app` |

The redirect address is the bundle id of the flavor as a scheme, in lower
case: `<bundle id>:/oauth2redirect` (`BRAND_BUNDLE_ID` of
`config/brand/brand.<flavor>.json`).

The app refuses to start without `OIDC_ISSUER`.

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
- The `sub` claim in the access token. The default client scope `basic` adds it;
  keep that scope on the client. If the client gets lightweight access tokens,
  turn on **Add to lightweight access token** in the scope's `sub` mapper.
- An audience mapper for every service the app calls, if the service checks
  the audience of the token.
- Optional: a "User Property" mapper of `createdTimestamp` to the claim
  `created_at` (type `long`, in the user info), for `User.createdAt`.

"Create account" and "Change password" also need the following; a new realm has
none of it:

- **Realm settings → Login**: **User registration**; **Verify email**, so that
  nobody gets an account with the address of someone else; and **Forgot
  password**, for a person who does not remember the old one: the page for a new
  password asks for it first.
- **Realm settings → Email**: a mail server and a sender address.
- In the settings of the action **Update Password** (**Authentication → Required
  actions**), the **Maximum Age of Authentication** `0`: Keycloak then asks for
  the password every time. By default it does not ask within 5 minutes of a
  sign-in in the same browser.

### Switch the other pages off

In a new realm, whoever knows a password can change more than the app shows, for
example the e-mail address. Switch that off, so that a stolen password is not
enough to take over an account:

- **Authentication → Required actions**: leave only **Verify Email**, **Update
  Password**, **Verify Profile** and **Update User Locale** enabled.
- **Clients → account**: **Enabled** off. This closes Keycloak's own account
  pages and their API.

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
| Closed the browser | Stays on the page that opened it, no error |
| The device has no browser | Says so |
| No connection, or Keycloak is down | Says so; the person tries again |
| Keycloak refused the sign-in | Says so |
| Opened the link of the registration in another window of the same browser | Signs the person in. The window that the app opened may end with `temporarily_unavailable` or with the answer to an older request, which is never accepted: the app then asks once more, without `prompt=create`, and Keycloak answers without a page |
| Opened that link in another browser or on another device. On iOS this is always so: Safari does not share the session of the app's window | Hears nothing of it. The person closes the window and signs in with the new password |
| Closed the app's page and only then opened that link, in the same browser | Comes to the front, still signed out and without an error, because the answer belongs to a request that has ended. "Sign in" then needs no page; "Create account" would open an empty form |
| Did not set the first password before Keycloak's page expired (5 minutes by default) | Hears nothing of it. The address is confirmed: the person chooses "Sign in" and then "Forgot Password?" |
| Chose "Forgot Password?" and opened the link in the same browser | Takes the answer from the window of the link: signs the person in, or says that the password was changed |
| Opened the link of "Forgot Password?" in another browser, on iOS always | Hears nothing of it. The password is changed: the person signs in with it on the app's page, or closes that page if a new password was all they wanted |
| Signed in with another account to change the password | Says that the other account was changed; the session of the app stays |
| The realm does not offer the page (`kc_action_status=error`) | Says that the change was not made |
| The session ended | The session-end prompt |
