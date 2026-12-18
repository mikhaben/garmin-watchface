# Connect IQ watch faces: docs and findings

Collected on 2026-11-06 while building the Poster face. Garmin's pages render with JavaScript; when a
fetch returns an empty shell, read the raw article at
`https://developer.garmin.com/connect-iq/articles/<section>/<File>.html` or the device reference text at
`https://developer.garmin.com/connect-iq/articles/device-reference/<id>.html`.
Items marked "unverified" have no primary source yet; confirm them before relying on them.

## Official documentation

| Topic | Link |
| --- | --- |
| SDK download and SDK Manager | https://developer.garmin.com/connect-iq/sdk/ |
| SDK release list (versions and dates) | https://developer.garmin.com/downloads/connect-iq/sdks/sdks.json |
| Getting started on macOS | https://developer.garmin.com/connect-iq/connect-iq-basics/getting-started/ |
| First app walkthrough | https://developer.garmin.com/connect-iq/connect-iq-basics/your-first-app/ |
| Command-line setup and developer key | https://developer.garmin.com/connect-iq/reference-guides/monkey-c-command-line-setup/ |
| Compiler options | https://developer.garmin.com/connect-iq/monkey-c/compiler-options/ |
| App types and which modules each may use | https://developer.garmin.com/connect-iq/connect-iq-basics/app-types/ |
| Manifest and permissions | https://developer.garmin.com/connect-iq/core-topics/manifest-and-permissions/ |
| Jungle build configuration | https://developer.garmin.com/connect-iq/core-topics/build-configuration/ |
| Resources (fonts, bitmaps, strings) | https://developer.garmin.com/connect-iq/core-topics/resources/ |
| Graphics, buffered bitmaps, graphics pool | https://developer.garmin.com/connect-iq/core-topics/graphics/ |
| Properties and app settings | https://developer.garmin.com/connect-iq/core-topics/properties-and-app-settings/ |
| Backgrounding | https://developer.garmin.com/connect-iq/core-topics/backgrounding/ |
| Beta apps | https://developer.garmin.com/connect-iq/core-topics/beta-apps/ |
| Watch face UX guidelines | https://developer.garmin.com/connect-iq/user-experience-guidelines/watch-faces/ |
| 1 Hz seconds FAQ | https://developer.garmin.com/connect-iq/connect-iq-faq/how-do-i-get-my-watch-face-to-update-every-second/ |
| Bitmap optimisation FAQ | https://developer.garmin.com/connect-iq/connect-iq-faq/how-do-i-optimize-bitmaps/ |
| Compatible devices and API levels | https://developer.garmin.com/connect-iq/compatible-devices/ |
| Device reference (fonts, memory, palette) | https://developer.garmin.com/connect-iq/device-reference/fenix6xpro/ |
| API docs root | https://developer.garmin.com/connect-iq/api-docs/ |
| WatchFace class | https://developer.garmin.com/connect-iq/api-docs/Toybox/WatchUi/WatchFace.html |
| AppBase (getSettingsView, onSettingsChanged) | https://developer.garmin.com/connect-iq/api-docs/Toybox/Application/AppBase.html |
| Background (temporal and phone events) | https://developer.garmin.com/connect-iq/api-docs/Toybox/Background.html |
| SDK news and release posts | https://forums.garmin.com/developer/connect-iq/b/news-announcements |
| Developer FAQ (sideloading) | https://forums.garmin.com/developer/connect-iq/w/wiki/4/new-developer-faq |

## Toolchain

- SDK Manager is a macOS app (`connectiq-sdk-manager.dmg` from the SDK page). Installing the SDK and
  device files requires an interactive Garmin account sign-in; an agent cannot do it.
- The active SDK path is in `~/Library/Application Support/Garmin/ConnectIQ/current-sdk.cfg`;
  `bin/` under it holds `monkeyc` (compiler), `monkeydo` (run in simulator) and `connectiq`
  (simulator).
- Java 11 or newer is required.
- Build: `monkeyc -d <device> -f monkey.jungle -o out.prg -y developer_key.der`. Useful flags: `-w`
  warnings, `-r` release without debug info, `-e` store package (`.iq`), `-l 0-3` type-check level,
  `-O` optimisation, `--unit-test` to include `(:test)` code.
- Unit tests: build with `--unit-test`, then `monkeydo out.prg <device> -t` with the simulator running.
  Test functions are global functions annotated `(:test)` that take a `Logger` and return `Boolean`.
  `monkeydo -t` exits 1 even when every test passes (SDK 9.3.0); judge by the `PASSED`/`FAILED` line.
  Helpers shared by tests go in a `(:test)`-annotated module so release builds drop them.
- Simulator screenshots: find the `simulator` process window with Quartz `CGWindowListCopyWindowInfo`
  and run `screencapture -l <window id>`. The status bar shows current/limit memory, for example
  `19.0/123.8kB` for the Poster face on fenix6xpro.
- Developer key: RSA 4096, `openssl genrsa` then `openssl pkcs8 -topk8 -outform DER -nocrypt`. Keep it:
  store updates must use the same key.
- Since July 2025 the Connect IQ Store only accepts apps built with SDK 8.1 or newer (SDK 8.2 post).
- Simulator tools: File → View Watchface Diagnostics (partial-update budget), a memory view, Settings
  → Time Format for 12h/24h, File → Edit Persistent Storage.

## fēnix 6 family facts

- API 3.4 on every model; latest public firmware 28.02; still listed in the 2026 device catalog.
- Sapphire maps to the Pro ID of its size; Solar and Dual Power follow the base model; every 6X is
  `fenix6xpro`.
- Palette: 64 colours, the full 0x00/0x55/0xAA/0xFF grid. Launcher icon 40×40.
- System fonts on fenix6xpro (pixel heights): XTINY 19, TINY 30, SMALL 34, MEDIUM 39, LARGE 43,
  NUMBER_MILD 64, NUMBER_MEDIUM 78, NUMBER_HOT 107. Text fonts are Roboto Condensed Bold, number fonts
  Bionic.
- Not on API 3.4: `drawRadialText`/`drawAngledText`/`getVectorFont` (4.2.1), `Toybox.Complications`
  (4.2), graphics pool and `Graphics.createBufferedBitmap` (4.0; use `new Graphics.BufferedBitmap`),
  `ActivityMonitor.Info.stressScore` (5.0), `Toybox.Notifications` (5.1), watch-face configs (5.1).
- `setAntiAlias` exists from 3.2 but does nothing on a palettised `BufferedBitmap`.
- USB: the 6 and 6S (non-Pro) offer mass storage; the Pro, Sapphire and 6X Pro offer only MTP, which
  Finder cannot open. Quit Garmin Express first. On the 6X Pro, libmtp's `mtp-sendfile` fails with
  "could not get storage id from parent id" yet exits 0; this repo's `tools/mtp_put.c` sets the storage
  and parent IDs explicitly and opens the device uncached. Apps live in `GARMIN/Apps` (mixed case);
  sideloaded faces appear after unplugging.
  Manuals: https://www8.garmin.com/manuals/webhelp/fenix66s6xpro/EN-US/GUID-1500E73F-F386-49AF-A542-25D4B1655A08.html

## Watch-face lifecycle and power

- `getInitialView()` returns `[view]` or `[view, WatchFaceDelegate]`.
- View hooks: `onLayout`, `onShow`, `onUpdate`, `onHide`, `onEnterSleep`, `onExitSleep`,
  `onPartialUpdate` (2.3).
- High power (after a wrist raise): `onUpdate` every second for about 10 s. Low power: once a minute,
  and `onPartialUpdate` for seconds 1–59 when implemented.
- Partial-update budget: the UX guide says 20 ms per update; forum veterans report about 30 ms averaged
  over a minute; the real limit arrives as `WatchFacePowerInfo.executionTimeLimit` in
  `onPowerBudgetExceeded`. Exceeding it stops partial updates for the rest of the app's life.
- Pattern for seconds: render the static face into a `BufferedBitmap` in `onUpdate`, then in
  `onPartialUpdate` copy it back and draw only the seconds inside `setClip`.
- MIP power: a Sharp LS013B7DH06 datasheet lists 25 µW holding a static image versus 60 µW updating
  once a second; colour content is not a meaningful factor
  (https://mm.digikey.com/Volume0/opasdata/d220001/medias/docus/734/LS013B7DH06_Spec.pdf).

## Data available to a watch face

| Data | API | Min level | Notes |
| --- | --- | --- | --- |
| Time | `System.getClockTime()`, `Time.Gregorian.info()` | 1.0 | `FORMAT_SHORT` gives numeric day_of_week (1 = Sunday) and month |
| 12h/24h | `System.getDeviceSettings().is24Hour` | 1.0 | |
| Battery % | `System.getSystemStats().battery` | 1.0 | Float |
| Battery days | `.batteryInDays` | 3.3 | |
| Heart rate | `Activity.getActivityInfo().currentHeartRate`, fallback `ActivityMonitor.getHeartRateHistory(1, true)` | 1.2 | app-types table says Activity is unavailable to faces, but Segment34mkII uses it on fēnix 6 (unverified on device) |
| Steps, calories, floors | `ActivityMonitor.getInfo()` | 1.0 / 2.1 | |
| Stress, Body Battery history | `SensorHistory` | 3.3 | declare the SensorHistory permission |
| Weather | `Weather.getCurrentConditions()` | 3.2 | no background service needed |
| Sunrise, sunset | `Weather.getSunrise/getSunset(location, moment)` | 3.3 | location from `observationLocationPosition.toDegrees()` |
| Phone connected, notifications, alarms, DND | `System.getDeviceSettings()` | 1.1–2.1 | |

## Settings

- Sideloaded faces get no settings in Garmin Connect, Garmin Express or the Connect IQ phone app; those
  need a Store install (FAQ above).
- On-watch settings: `AppBase.getSettingsView()` (3.2) returning a `Menu2` and `Menu2InputDelegate`,
  reached through MENU → Watch Face → (face) → Customize. Toggle items flip themselves before
  `onSelect`; read `isEnabled()`.
- `.SET` file sideload: copy `<PRG name>.SET` from the simulator's temp folder to
  `GARMIN/APPS/SETTINGS/`; the format is binary and undocumented
  (https://forums.garmin.com/developer/connect-iq/f/discussion/429848/). Not used here.
- Stored `Properties` values survive a reinstall, so changing defaults in `properties.xml` does not
  reach a watch that already stored values. This repo uses Storage plus a hashed `DevPreset` instead.
- Private beta: upload with a separate UUID and "Beta App" checked; visible only to the developer's
  account and gives phone settings. Installing betas is buggy since early 2026
  (https://forums.garmin.com/developer/connect-iq/i/bug-reports/installing-beta-apps-is-almost-impossible-now).

## Background services

- Need API 2.3 and the `Background` permission; web requests also need `Communications` and only work
  from the background process.
- `registerForTemporalEvent` runs at most every 5 minutes; each run gets 30 s and 32 KB on fēnix 6;
  `Background.exit()` returns about 8 KB to `onBackgroundData()`.
- `registerForPhoneAppMessageEvent` (3.2) wakes the background on a Mobile SDK message; untested for
  watch faces and sideloaded apps (unverified).

## Fonts

- Custom fonts are BMFont text `.fnt` plus PNG pages, declared as
  `<font id="..." filename="x.fnt" antialias="true|false" filter="..."/>`.
- Resource folders named `resources-round-240x240`, `-260x260`, `-280x280` select per-screen assets
  automatically (used by protomolecule and crystal-face).
- Large digit fonts often ship with `antialias="false"` to save heap (Segment34mkII's 125 px font).
  On the fēnix 6X Pro, antialiased glyphs looked smeared on the real screen, so this repo renders
  every font 1-bit with FreeType hinting (Pillow `fontmode = "1"`). Even antialiased, the Poster
  face's fonts used only 19.0 of 123.8 kB, so memory was never the reason.
- `tools/make_font.py` renders any TTF into this format with Pillow; Barlow Condensed (SIL OFL) is the
  Poster face's typeface.

## Reference faces

Public GitHub repositories, named `owner_repo`, all with fēnix 6 support:

- `ahuggel_SwissRailwayClock` (MIT): 1 Hz seconds within budget, `docs/architecture.md`, legacy-device
  jungle split, Menu2 settings.
- `ludw_Segment34mkII` (MIT): dense data face, heart-rate fallback, sunrise/sunset lookup, big fonts.
- `warmsound_crystal-face` (GPL-3.0, read only): custom fonts, settings, weather background service.
- `blotspot_garmin-watchface-protomolecule` (GPL-3.0, read only): per-resolution resources, arcs.
- `okdar_smartarcs` (GPL-3.0, read only): buffered bitmaps, power-saver schedule.
- `mrmarbury_garmin_mnmlst_watchface` (no licence, read only): Toybox.Test suite with mocks.
- `garmin_connectiq-apps` (Apache-2.0): Garmin's official samples.

Tooling worth knowing: markw65/prettier-plugin-monkeyc (formatter), markw65/monkeyc-optimizer,
matco/connectiq-tester (tests in Docker for CI), kalemena/docker-connectiq.
