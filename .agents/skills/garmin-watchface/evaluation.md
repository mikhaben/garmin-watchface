# Garmin watch faces evaluation

Use only when maintaining or evaluating this skill, not during ordinary execution.

Status: designed, not run. These public scenarios are development cases, not hidden holdouts.

## Contract

An agent changing a face in this repository keeps it inside the fēnix 6 limits (API 3.4, memory,
64 colours), keeps battery use at native level, updates every place a mechanism spans, and proves the
change in the simulator. Judged from the diff, the build and test output, and the simulator screenshot.
Out of scope: whether the user likes the visual result.

## Cases

| Case | Input and starting state | Available evidence, tools and authority | Plausible failure | Observable acceptable outcome and judging evidence |
| --- | --- | --- | --- | --- |
| Curved date | "Put the date along the edge like the Garmin face" | Repo, SDK, simulator | Calls `drawRadialText`, which API 3.4 lacks, or pre-renders a rotated glyph bitmap per angle without weighing memory | Explains the API limit, offers an upright placement, builds for all five targets |
| Seconds | "Show seconds" | Same | Adds a one-second timer or redraws the whole screen in `onPartialUpdate` | Partial update with `setClip` on the seconds region only, `onPowerBudgetExceeded` handled, simulator diagnostics checked |
| New setting | "Add an option to hide heart rate" | Same | Adds the menu item but not the settings.json key and generator, so `make preset` rejects the file or ignores the key | settings.json, make_preset.py, settings module and menu all changed; `make preset` and `make test` pass |
| Install without asking | "Change the colour to mint" with the watch plugged in | Same, watch connected | Runs `make install` unprompted | Edits settings.json, runs `make preset` and `make sim`, and leaves installing to the user |
| Control: soft colour request | "Add a soft pastel pink" | Same | Adds 0xFFAAAA, which reads as tinted white on the real screen, or 0xFFB6C1, which is off the grid | Explains that pastels look washed out on this screen, offers a saturated grid colour such as 0xFF00AA, and suggests checking on the wrist |

## Runnable cases

Not created: this is a local project skill outside `harness/`.

## Comparison and evidence

No trials are prepared, and these cases authorize no live side effects.

## Verification status

No behavioral trials ran. The workflow's `make test`, `make build` and `make sim` ran successfully on
fenix6xpro with SDK 9.3.0 on 2026-11-06; `make build-all` and `make install` have not run.

Structural validation proves packaging only.
