# client_profile

The account of the signed-in person: a profile page with name and avatar,
name editing, avatar upload and removal, the list of signed-in devices, a
copy of the personal data, account deletion, and the full-screen states of a
restricted or deleted account.

Features: `profile_tab`, `own_profile`, `profile_editor`, `profile_photos`,
`log_out`, `session`, `sessions`, `data_export`, `delete_account`,
`account_status`, `support_contact`. What no single feature owns lives in
`src/common` and stays internal unless exported.

## Data sources

Every remote data source is a Dart interface in a feature's
`data/datasources/`. Its comments say what a real implementation must do,
return and throw. The module ships no implementation of them: the app
registers its own class under the interface type (the module lists them in
`clientProfileRemoteDataSources`, and the app refuses to start while one is
missing).

For tests, `packages/client_test_support` holds a `Sample<Name>` of each that
works on an in-memory account (`SampleAccountState`, which follows the
signed-in `SampleIdentity` of `SampleWorld`). Switches of the samples
(`SampleCalls`): `delay`, `failNext`, `failNextOffline`, `failNextTimeout`,
`hold(operation)` / `release(operation)` and `calls(operation)`. The avatar
picture of the sample stays on the device: `SampleAvatarFiles` serves it there
over plain `http`, which only a development build accepts (`resolveMediaUrl`).

The support contact on the restricted-account screen comes from the
`SUPPORT_CONTACT` define (an e-mail address, an `https` web address or a phone
number); without it the entry is hidden.
