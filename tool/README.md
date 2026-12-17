# Repository tools

Repository automation is split by responsibility:

- `scripts/` contains Bash scripts that only orchestrate commands
  sequentially.
- `validation/` contains Dart validation tools.
- `generation/` contains Dart tools that create or transform repository files.

Use `snake_case` for both shell and Dart filenames.

`validation/run_changed_tests.dart` runs tests only in changed testable
packages. Pass the comparison revision with `--base <git-revision>`.

`generation/apply_config.dart` (`make config`) writes every native file that
holds a brand value from `config/brand/brand.<flavor>.json`, and nothing else:

- `config/brand/client/<flavor>/app_identity.xcconfig` per flavor (app name,
  bundle id and the iOS-only keys; the reversed Google client id comes from
  `GOOGLE_IOS_CLIENT_ID` of `config/env/client/config.<flavor>.json`, and a
  missing env file gives a placeholder under the brand organization);
- the iOS permission texts (`Info.plist`, `InfoPlist.strings` in en, ru, kk);
- the deep-link hosts (Android manifest, iOS entitlements);
- the admin web files (`index.html`, `manifest.json`, the default
  notification title of `firebase-messaging-sw.js`, the two maskable icons
  copied from `config/brand/admin/`, and the rounded icons and favicon
  derived from them);
- the design-system palette values (`ds_palette.g.dart`, from the `Schemes`
  group of `config/design/Light.tokens.json` and `Dark.tokens.json`; the
  palette class itself is hand-written);
- the font copies in `modules/design_system/assets/fonts/`, from
  `config/design/fonts/` (a package cannot bundle fonts from outside its
  folder; a missing or extra copy is stale).

It is idempotent: a second run changes nothing, and a PNG counts as current
when its pixels match. `--check` writes nothing, lists the stale files and
exits 1; CI runs it and run and build targets of the `Makefile` warn on it.
It fails when a brand key and an `Env` key share a name, when the brand files
hold different keys, or when a native file lost the line it patches. Its
parts live in `generation/src/` and are listed in `apply_config.dart`. It
also fails on a missing, renamed or extra palette variable, an unknown token
group or an unreadable color. The generated files are never edited by hand.

`make check` runs `apply_config.dart --check` and every validator below.

`scripts/run_all_tests.sh` and `validation/run_changed_tests.dart` pass the
production brand file to every `flutter test` (`BRAND_FILE=<path>` and
`--brand-file <path>` pick another one). `run_changed_tests.dart` also runs every package with golden images that depends, directly or through other packages, on a changed one (a change in `design_system`, `core` or `config/brand` reaches `shared` and `client_app`), because a golden image is where such a change shows.

Every script has a test in `test/tool/`.

`validation/check_arb_completeness.dart` (run by `make check`) fails when a
package with an `l10n.yaml` lacks an en, ru or kk ARB file, when ru or kk lacks
a key of the English template (or has an extra one), or when a message uses a
word banned by project rule 4 («проверено», «безопасно», "checked" and their
forms). The release build and deploy targets in the `Makefile` run `make check`
first.

`validation/check_brand.dart` (run by `make check`) finds every brand word in
the tracked files outside `config/` and `test/fixtures/brand/`. The words are
derived from `config/brand/brand.production.json` (`--brand-file <path>` picks
another file, such as the dummy brand): the distinctive parts of the app names,
the organization, the bundle id and the hosts, lower-case. Generic parts
(`app`, `www`, `kz`, `mobile`, `admin`, ...) never become words. Matching is
case-insensitive and finds a word inside identifiers (`<Brand>Button`,
`<brand>_button`), file and folder names, strings, comments, ARB messages and
`@description` metadata, native files, workflows, docs and tests. The Kazakh
word «кезін» is Cyrillic and never matches.

The check fails (exit 1) on any brand word and on any allow-list entry that
matches nothing, so the list cannot rot. It prints counts by category (class prefix and
identifiers, file names, strings and URLs, ARB, comments, native, workflows,
docs, tests, generated code) and by package, the first 25 findings (`--details`
lists all) and how to fix them: take the value from `BrandConfig` and put it into
`config/brand/`, or, only for a name that exists outside this repository, add an
allow-list entry with a reason. There is no report mode. Files that
`apply_config.dart` writes hold brand values by design: the check asks the
generator for its output list and ignores the brand values on a line of those
files, but still reports any other brand word there (a comment). Generated
Dart code is its own category: names disappear when the generator runs again
after a rename, and values copied from a source (a `servers.url` of an OpenAPI
contract, an ARB message, an asset path) are listed with the source file,
because they can only be fixed there. Binary files and lock files are skipped.

The allow-list `config/brand/allow_list.json` (read by the check, never part of
the scan because it sits in `config/`) names the few brand words that cannot
move because something outside this repository holds them: the backend
contract (`modules/*/openapi/`, the Dart clients generated from it and the
`kezin_staff_refresh` cookie; the backend is out of scope, D1) and real
repository, organization and deployment names. It has two kinds of entry, each
with a required `reason`: `strings` (an exact string, optionally only in one
exact file `path`) and `paths` (one exact file; no pattern, no folder). A
string entry blanks that string out of the line, so any other brand word on
the same line is still reported. What the list covers is printed as "Allowed"
with its own count, and an entry that matches nothing is listed so it can be
removed. Add an entry only for a name an outside system depends on, as
narrow as possible.

### Dummy brand

The Pull Request Validation job "Dummy Brand" (`.github/workflows/dummy-brand-check.yml`)
proves that the brand lives in `config/` only. In a clean checkout it copies
`test/fixtures/brand/config/brand/` over `config/brand/` (both flavors, neutral
logos and admin icons), runs `make DART=dart config client-identity`, runs
`check_brand` with the real brand's words over the sources, builds the admin web
app and the client Android debug APK, and then runs
`check_brand --built <dir> [--ignore <suffix>] [--expect <text>]` over the web
build and the unpacked APK. `--built` reads every file as ASCII and UTF-16 text runs (binary files included),
applies the allow-list strings (an entry bound to a source file also covers the
web file copied from it) and fails on any other hit. `--build-root <dir>` blanks
the checkout path, which compiled code embeds, out of the text. `--expect`
fails unless the dummy name is in the output. `--forbid-images <dir>` fails when
an image (1 KB or larger) of the build is byte for byte identical to an image of
the real brand (the job saves them from `HEAD` before the dummy brand is
applied); `--ignore <suffix>` skips files. The APK is a release build, so the
compiled Dart code (`libapp.so`) is scanned; it needs no secrets because
Gradle signs with the debug key when there is no `key.properties`. The job runs only when the
scope job sees a change in `config/`, `tool/`, `test/fixtures/brand/`, the
Makefile, `pubspec.*`, `.github/`, `apps/`, `modules/shared/` or an
`android/`, `ios/` or `web/` folder; the gate accepts the skip only then.
To run the steps locally, copy the fixture over `config/brand/`, run
`make config client-identity`, build, and restore with
`git checkout config apps && git clean -fd apps config`.
