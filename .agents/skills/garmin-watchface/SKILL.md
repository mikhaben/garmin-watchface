---
name: garmin-watchface
description: >-
  Work on this repository's Garmin Connect IQ watch faces for the fēnix 6 family: changing a face's
  layout, colours, fonts, data or on-watch settings, adding a new face under faces/, running it in the
  simulator, or installing it on the watch. Load it before the first command or file read in this
  repository. Not for other Garmin app types or watches outside the fēnix 6 family.
---

# Garmin watch faces

Faces here must look like the design the user approved, fit the fēnix 6 hardware, and cost no more
battery than a native Garmin face. The user wears a fēnix 6X Pro and sideloads every face; nothing is
published to the Connect IQ Store. A change is done when it builds for all five targets and the
simulator shows the intended result on fenix6xpro.

## Scope and authority

- Edit anything in this repository.
- The user's watch is a shared physical device: run `make install` only when the user asks in this
  conversation.
- Never upload to Garmin, create a store or beta listing, or add a phone companion app unless the user
  asks for it.
- Never commit, print or regenerate the developer key at `~/.garmin-ciq/developer_key.der`; every
  build of these faces is signed with it.

Read [docs and findings](references/connect-iq.md) before using a Connect IQ API, data source,
settings mechanism or tool this file does not cover, or when a build or the simulator contradicts it.
It holds the official doc links, API levels per data source, power and settings findings, and the
reference faces studied for this project.

## Hard limits

| Device ID | Screen | Watch-face memory |
| --- | --- | --- |
| fenix6xpro | 280×280 | 128 KB |
| fenix6, fenix6pro | 260×260 | 112 KB |
| fenix6s, fenix6spro | 240×240 | 96 KB |

- All five are round 64-colour memory-in-pixel screens on Connect IQ API 3.4, with buttons and no touch.
- Colour constants come from the 0x00/0x55/0xAA/0xFF per-channel grid.
  Any other value snaps to the nearest grid colour on the watch.
- Pixel colour does not change power on these screens; redraw frequency and the backlight do.

## How it looks on the real screen

The simulator shows colours and edges cleaner than the watch does. The user's verdicts on the real
fēnix 6X Pro decide; these held so far:

- The screen reflects room light through weak colour filters. Any channel at 0x55 or 0xAA is a partly
  lit pixel, so pastels such as 0xFFAAAA read as tinted white. Strong colours keep each channel at
  0x00 or 0xFF; yellow, green, cyan, magenta and red look most saturated.
  From a 16-colour swatch on the wrist the user kept 0xFFFF00, 0x00FF00, 0x00FFFF, 0xFF00FF,
  0xFF0000, 0xAA00FF and 0xFFFFFF, and dropped lime, spring green, aqua, azure, hot pink, rose,
  orange and amber.
- A colour looks far more vivid as digits on black than as a full-screen field.
- Antialiased fonts smear into a blurry halo. Generate fonts pixel-sharp: 1-bit with hinting at the
  exact screen size, which `tools/make_font.py` does.
- Stacked numbers need equal-width digits (`--tabular`), or a line with a narrow "1" reads smaller
  than the line below it.
- When a colour or rendering question can only be settled by eye, prefer a temporary mode inside the
  face being built over a separate test face. After unplugging, the watch moves a sideloaded `.prg`
  into storage that MTP cannot see, so the computer can no longer delete it; the user then has to
  remove it on the watch or through Garmin Connect or Garmin Express.
- API 3.4 has no curved or rotated text, no Complications, no graphics pool or
  `Graphics.createBufferedBitmap`, and no on-device watch-face editor.
  Offer an upright layout instead of building around a missing API.
- Fonts and bitmaps load into the face's own heap. Keep peak memory at or below 75% of the limit,
  checked in the simulator's memory view on fenix6s and fenix6xpro.

## Battery rules

- Draw only in `onUpdate`, which runs once a minute with the wrist down and every second for about
  ten seconds after a wrist raise.
- Add `onPartialUpdate`, timers or a background service only when the user asks for seconds or live
  data. Partial updates must use `setClip` on a small region; exceeding the power budget fires
  `onPowerBudgetExceeded` and disables partial updates until the face restarts.
- Cache lookups that change rarely, such as sunrise and sunset once per day, if a face needs them.

## How the repository works

- Each `faces/<face>/` is a complete Connect IQ project. `tools/` holds the shared scripts and the root
  `Makefile` drives them with `FACE=` and `DEVICE=` (default `poster` and `fenix6xpro`). Read the
  Makefile for the current targets.
- Fonts are generated from `fonts/*.ttf` by `make fonts` into `resources-round-<size>/fonts/`, with
  `antialias="false"` in each `fonts.xml`. Never hand-edit a generated `.fnt` or `.png`; change the
  cap-height fraction, glyph list or `--tabular` in the Makefile and regenerate.
- Faces follow the watch's own 12h/24h setting; they offer no time-format picker. Settings that only
  matter in one format, such as the AM/PM marker, appear in the menu only in that format.
- The Poster face's Mode setting is Light (colour background), Dark (black background, coloured
  digits) or Auto (dark before noon, light from noon). The user chose the AM/PM rule over sunrise and
  sunset because it needs no location.
- Formatting and theme rules live in `<Face>Logic.mc` and are unit-tested in `<Face>LogicTest.mc`;
  the view only reads system data and draws.
- Settings live in `Application.Storage` and are edited on the watch through the face's `Menu2`
  (MENU → Watch Face → Customize). Sideloaded faces get no settings in the phone app.
- `faces/<face>/settings.json` is the repo-side settings file. `make preset` turns it into
  `source/DevPreset.mc`; the face copies those values into Storage once whenever `DevPreset.HASH`
  changes. A new setting needs all four places updated: settings.json, `tools/make_preset.py`, the
  settings module and the menu.

## Workflow

1. Check prerequisites. If `make build` reports the SDK is missing, stop and ask the user to sign in to
   `~/Applications/SdkManager.app` and download the SDK and fēnix 6 devices; only the user can sign
   in. If the key is missing and `~/.garmin-ciq/` is empty, run `make key` once.
2. Make the change. Regenerate fonts or the preset when their inputs changed.
3. Verify: `make test` reports zero failures, `make build-all` produces five `.prg` files, and
   `make sim` shows the change on fenix6xpro. Take a screenshot of the simulator window as proof.
   For layout changes, also run `make sim DEVICE=fenix6s` and check nothing clips at the round edge.
4. Install only on request: `make install`, then the user unplugs the watch and picks the face under
   MENU → Watch Face. The fēnix 6X Pro connects over MTP, so Finder cannot copy files to it;
   `make install` builds `tools/mtp_put.c` and reports a real failure. A new `settings.json` resets
   the watch's settings to its values on first start.

## Result

Report which targets built, the test summary, what the simulator showed (with the screenshot path),
peak memory when fonts or bitmaps changed, and every check that did not run, such as installing on
the watch.

## Maintenance

Read [the evaluation](evaluation.md) only when maintaining or evaluating this skill, not during
ordinary execution.
