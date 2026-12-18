# client_profile

The account of the signed-in person: a profile page with name and avatar,
name editing, avatar upload and removal, the list of signed-in devices, a
copy of the personal data, account deletion, and the full-screen states of a
restricted or deleted account.

Features: `profile` (account page and sign-out), `own_profile`,
`profile_editor`, `profile_photos`, `sessions`, `data_export`,
`delete_account`, `account_status`. Shared parts live in `src/common` and stay
internal unless exported.

## Data sources

Every remote data source is a Dart interface in a feature's
`data/datasources/`. Its comments say what a real implementation must do,
return and throw. Each interface has a `Sample<Name>` next to it that
implements it on an in-memory account (`SampleAccountState`, which follows the signed-in `SampleIdentity` of `SampleWorld` in `core`; the module lists its interfaces in `clientProfileRemoteDataSources`), so the module
runs without a server. Replace a sample by registering your own class under
the interface type.

Switches of the samples (core's `SampleCalls`): `delay`, `failNext`,
`failNextOffline`, `failNextTimeout`, `hold(operation)` /
`release(operation)` and `calls(operation)`. The avatar picture stays on the device
(`SampleAvatarFiles`).

The support contact on the restricted-account screen comes from the
`SUPPORT_CONTACT` define (an e-mail address, a web address or a phone
number); without it the entry is hidden.
