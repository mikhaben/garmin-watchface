# Garmin watch faces

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

Watch faces for the Garmin fēnix 6 family, written in Monkey C. You build them yourself and copy them to the watch over USB; they aren't in the Connect IQ Store.

## Poster

![The Poster face in yellow, in cyan on black and in magenta](docs/images/poster.png)

Big hours over minutes, with the date, battery and heart rate. The preview is drawn from the face's own fonts and layout.

Change the settings on the watch under MENU → Watch Face → Customize:

| Setting | Options |
| --- | --- |
| Colour | Yellow, Green, Cyan, Magenta, Red, Violet, White |
| Mode | Light, Dark, or Auto (dark before noon, light after) |
| Date | `FRI 6`, `6 NOV`, or both |
| AM/PM | On or off, shown only when the watch uses 12-hour time |

It builds for the fēnix 6, 6 Pro, 6S, 6S Pro and 6X Pro.

## Build

You need a Mac, Java 11 or newer and Garmin's [Connect IQ SDK Manager](https://developer.garmin.com/connect-iq/sdk/). In SDK Manager, sign in, download the latest SDK and the fēnix 6 devices, then select the SDK as current.

```sh
git clone https://github.com/mikhaben/garmin-watchface.git
cd garmin-watchface
make key                  # once: creates your signing key in ~/.garmin-ciq
make sim                  # builds for the fēnix 6X Pro and opens the simulator
make build DEVICE=fenix6s # builds for another model
make test                 # runs the unit tests in the simulator
```

`DEVICE` is `fenix6`, `fenix6pro`, `fenix6s`, `fenix6spro` or `fenix6xpro`. Keep your signing key and never commit it; use the same one for every build.

## Install on the watch

Connect the watch by USB, quit Garmin Express, then run:

```sh
brew install libmtp uv
make install DEVICE=fenix6xpro
```

Unplug the watch and pick Poster under MENU → Watch Face. `make install` applies [settings.json](faces/poster/settings.json), so edit that file to choose the starting colour and mode.

## License

The code is available under the [MIT License](LICENSE). The Barlow Condensed fonts, and the bitmap fonts generated from them, are under the [SIL Open Font License](fonts/OFL.txt).

This project is not affiliated with or endorsed by Garmin.
