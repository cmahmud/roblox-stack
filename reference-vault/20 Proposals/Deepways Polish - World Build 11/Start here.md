# Case Clicker · Deepways Polish · World Build 11

**Local Roblox Studio world checkpoint · 14 December 2026.** Extract this archive. Open `Case Clicker - Deepways Polish World Build 11.rbxlx` and press **Play**. The scripts are already inside the place. Do not install the source copies in `Authoring/`.

## Where to look

- **Valley ridge and Rillgate.** Follow the historic creek, mill and high crossing. The trail to the underground slopes past two drainage channels and cool entry lights. The upper stair still leads to the lookout.
- **Reedglass.** Swim into the grottos to see the two loach schools, jellyfish and moon rays. Compare that movement with the dragons above the treeline. The wildlife is decorative, not a combat or rewards system.
- **Lampwick and Ochre Cistern.** Inspect the inn, restored joinery, lit signs and moving waterwheel. Explore the optional sluice and archive alongside the dry foot routes.
- **The ten rides.** Green means board, amber warns of departure and red means the crossing is closed. The Mine, Lift and Cable make a useful connected trip. Test a standing ride and a seated ride separately.

## What is in this version

The first Build 11 pass reshaped mountain profiles and trail approaches, repaired architecture and furnishings, tuned twilight, cave light and weather, and added distance-aware motion and warning signals. This continuation did not add a region, publish an experience or begin the gameplay/UI pass.

- Reworked the ridge finish: 2,880 Mud cells became 2,394 Rock and 486 Slate cells. Six rock surfaces were recolored. Neither terrain occupancy nor liquid occupancy changed in the 247,800-cell sample.
- Adjusted the paths of five Reedglass jellyfish, moving 35 non-colliding pieces. All 144 planned water-cell checks passed. Over 212 Play frames the six jellyfish moved, paused without drift and resumed. Minimum sampled center distance was 4.835 studs.
- Shortened the decorative flue under Tempest's perch. Its sampled overlaps fell from 7 of 560 to 0 of 560. The same check after reopening still found no overlap. No walkable solids moved.
- Checked the waterfall in motion. All 18 spray elements, 18 streaks and 9 ripples moved, and the rotor turned. The last client and server error checks reported no runtime errors.

The basic interface matches the verified pre-resume save. World signage, the temple marker and the existing rain effect are separate from the earlier Case Clicker dock and economy prototypes. Those prototypes are **not integrated** into this world.

## Verification and limits

- **Saved and reopened locally.** The reopened place and save receipt match: 82,538,615 bytes, SHA-256 `403609ba4f88b240feaad3ff42c3c1a6d73ffa20046e459e8cca6d6db120b173`. The terrain signatures, 30 scripts, 10 routes, actor positions and interface checks matched their intended state. No test objects were found.
- **Two-client transport.** One seated and one standing simulated rider completed a trip on every line. The nine new tests complement the earlier Mine test using the same transport script. The server recorded 1,745 of 1,745 valid observations, and both riders exited on dry ground on all ten lines. A separate Mine obstruction check held the gate for 1.87 seconds, then allowed departure after the doorway cleared. This is one direction per line. The older round-trip test used server-controlled characters, not independent clients.
- **Performance.** The reopened build held about 60 FPS across three matched six-second foreground ridge samples with no frame over 33 ms. The 95th-percentile frame time improved on low quality, but rose slightly on high and more on reduced-motion high. GPU times fell in all three samples. The frame cap and short duration rule out a general speedup claim. See [the measurement notes](QA/Final/Measurement%20notes.md).

This is a local review build, not a multiplayer production certification. Studio clients on one machine do not simulate live internet conditions, reconnects or full servers. A short performance sample cannot predict mobile hardware performance or rare natural events.

## Evidence guide

- `QA/Final/` records the resumed checks and their limits. `QA/Build identity.json` identifies the saved place, preserved bases, interface fingerprint and script changes.
- `QA/Pre-resume/` and [World route review](World%20route%20review.md) preserve earlier evidence. Names such as “final” inside that folder refer to the old checkpoint. The earlier `After.json` run near 15 FPS with almost zero GPU times was not a valid comparison.
- `Authoring/` contains the 30 script sources extracted from this exact place, not older drafts or test fixtures. `Studio/` contains selected local captures. The three Ridge A/B images show the comparison pass; the five Release images show the reopened build.
- `QA/Checksums.sha256` covers every packaged file except itself. On macOS, run `shasum -a 256 -c QA/Checksums.sha256` in the extracted folder to check all entries. The two permanent backups remain separate in the local vault.
