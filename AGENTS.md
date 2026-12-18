# garmin-watchface

Personal Garmin Connect IQ watch faces for the fēnix 6 family, written in Monkey C. Nothing here is published to the Connect IQ Store; faces are sideloaded over USB.

Delivery: direct to main.

Work on faces through the `garmin-watchface` skill in `.agents/skills/`.

- `make test` judges the run by the `PASSED` line, because `monkeydo -t` exits 1 even when every test passes.
- `make build-all` needs every fēnix 6 device downloaded in SdkManager; only devices on disk under `~/Library/Application Support/Garmin/ConnectIQ/Devices/` build.
- `make install` copies through `tools/mtp_put.c` (built into `bin/mtp-put` against Homebrew libmtp). libmtp's own `mtp-sendfile` cannot place files on the fēnix 6X Pro (`could not get storage id from parent id`) and exits 0 on failure. The watch's folder is `GARMIN/Apps`.
- The simulator's menus (Settings → Time Display, Trigger App Settings, Set Battery Status) can be driven with `osascript` through System Events on process `simulator`; with the simulator frontmost, Return (key code 36) presses START and Esc (53) presses BACK. Arrow keys and clicks on the button artwork did not scroll a Menu2, so verify menu items further down on the watch.
