# Deepways Polish · Evidence notes

## Matched local performance

One fixed ridge viewpoint in Studio, 1094 × 617, 68° field of view, clear summer at 17.3 hours. Each sample held the foreground for roughly six seconds. “Before” is the pre-resume Build 11 session, not Build 10. “After” is the reopened Build 11. Rendering levels 04 and 16 refer to the Studio rendering override. The saved graphics preference stayed on Automatic; the override was restored after each sample.

| Studio render setting | FPS before → after | p95 frame time, ms | GPU time, ms | Render CPU, ms |
|---|---:|---:|---:|---:|
| 04 | 60.01 → 60.01 | 19.35 → 18.46 | 2.53 → 2.27 | 2.12 → 1.80 |
| 16 | 60.02 → 60.01 | 18.78 → 19.12 | 5.72 → 4.16 | 1.78 → 2.05 |
| 16, reduced motion | 60.00 → 59.99 | 17.44 → 18.87 | 5.61 → 3.93 | 2.54 → 2.19 |

All six captures recorded zero frames above 33 ms and no focus loss. No new runtime script changes were introduced in this continuation. These measurements do not isolate the cost of individual edits. Do not add inclusive script-profiler durations together, infer memory gains from separate Studio sessions or extrapolate to mobile devices.

## What each check covers

- **Local reopen:** `Saved-local.json`, `Reopen.json`, `Reopen-settled.json`, `ReadyToSave.json` and `ReopenIdentity.json` record the save and fresh Edit session. Local paths have been reduced to the place filename for portability. `Edit-diff.json` counts the Terrain object alongside 19,895 other parts. This explains its 19,896 total.
- **Routes:** `Network-coverage.json` links the nine tests in `multiplayer-network.json` to Mine in `../Pre-resume/transitMulti11.json`. Each route stages once at a landing. The server checks sampled seated and standing clients; these were not ten simultaneous shuttles or public users. The scripts in the saved place still match those tested. The earlier surrogate test logged some lateral drift while the characters stayed aboard.
- **Terrain:** compare `NativeRidgeBefore.json`, `NativeRidgeAfter.json`, `NativeRidgeReopen.json` and `NativeRidgeSettled.json`. The material signature changed as intended. Identical solid and liquid signatures do not amount to walking every hillside again.
- **Animation:** the Tempest check samples a particular perch sequence, not all possible animations. The water and Play checks cover the adjusted Reedglass paths and pause/resume behavior; they are not proof against every possible mesh contact.
- **History:** `QA/Pre-resume/` contains selected prior results, not raw Studio logs. The files named Before and After there are older automatic-quality diagnostics, not the matched foreground samples above. The earlier profiler has personal player prefixes removed. Use the final records above for changes that supersede the historical review.

This package has no Backups folder. The permanent source and pre-resume snapshots stay in the local project vault.
