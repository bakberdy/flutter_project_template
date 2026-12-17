# Design tokens and fonts

`Light.tokens.json` and `Dark.tokens.json` are Figma's variable export (Material 3
collection, one file per mode). Only these two modes are stored; the other modes
of the export (contrast levels and color themes) are not used.

The `Schemes` group holds the 51 colors of the design-system palette (the 49
Material roles plus `Brand` and `On Brand`). `State Layers`, `Extended Colors`
and `Add-ons` are not read. A missing, renamed or extra variable in `Schemes`,
an unknown new group or an unreadable value fails `make config`, naming it.

The files are source data and are not edited by hand: re-export from Figma and
replace them, then run `make config`. It writes
`modules/design_system/lib/src/foundation/tokens/kezin_palette.g.dart` (the
`light` and `dark` values of `KezinPalette`). Never edit a hex value in Dart.
The JSON does not ship in the app.

`Dark.tokens.json` currently carries a provisional correction of `Brand`
(`#B69DF8`) and `On Brand` (`#181818`), the pair the code uses for contrast on
dark surfaces. The same two values must be set in the Dark mode of the Figma
file; otherwise the next export reverts them.

## Fonts

`fonts/` holds the font files (and their licenses), one folder per family.
A Flutter package cannot bundle a font from outside its own folder, so
`make config` copies every file to `modules/design_system/assets/fonts/`, which
the `fonts:` block of the design-system `pubspec.yaml` points at. The copies are
committed (a fresh clone builds without running the generator) and
`apply_config.dart --check` reports a stale, missing or extra copy. Add or
replace a font file here, never in the package.

Changing the font family is a hand edit of the `fonts:` block of the pubspec and
of the type scale; the generator fails if the pubspec lists a file that has no
source here.
