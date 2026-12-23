# Ticket Deck · Inventory I4

**Local review prototype.** I3 was copied and verified byte-for-byte at 2026-12-16 13:50:33 UTC. [Backup record](../Ticket%20Deck%20-%20Inventory%20I3/Backups/I4%20pre-change%20SHA256.txt). This is the Inventory approval candidate, not a release, backend, grant, real payout or Trading implementation.

## Visual design and reusable components

Inventory keeps the compact Ticket Deck collection grid and I2 faceted pastel stock, including charcoal Unobtainable. The finish uses less border contrast and subtle edge treatment behind artwork, more clarity between title, quantity and RAP, and a richer but bounded effect progression. Live viewport clipping remains a release gate: round only decorative siblings, not a shared ancestor containing 3D thumbnails. The amount sheet now shares the filter menu’s typography and tactile control treatment, with the same direct input, minus, plus, All, exact mock payout and explicit commit.

The _selected item_ owns Sell, Equip and Lock, not the footer. A touch hold or pointer hover reveals the exact value without activating a sale or changing equipment. Collection filters narrow together: selected rarities form a union, while item properties further narrow results. Locked and Unlocked are mutually exclusive. The menu stays open to compose selections, and a pinned Clear resets the filter without throwing away the search. Inventory updates preserve a scroll anchor instead of jumping to the top. Bulk totals distinguish selected copies and combined RAP from what can actually be sold; locked items remain safe. Distinct no-results and empty states provide a useful next action without inventing a backend.

The cached catalogue uses seven original camera-matched artifact silhouettes from the existing local model poses. Pigment and lighting layers preserve visual variants from the mock fixture. There are no uploaded images or network-fetched replacements. A single atlas is shared across the visible pool and recycled slots; inspect remains a live viewport. If the local image API rejects the atlas or runs out of budget, the build falls back to the existing live art. See native confirmation and limitations below.

## Source anchors

[Videos and annotated frames](../Ticket%20Deck%20-%20Inventory%20I1/I1%20-%20Footage%20review/I1%20-%20Inventory%20footage.md). Video 7 at 05:16–05:17 selects an item in a sparse row, then shows a dominant amount and green/red actions; Video 8 at 06:25–06:29 anchors the dark local action insert and persistent sort rail, and 08:35.522 shows the amount window over a visible inventory rather than another page. Video 6 anchors dark stock; video 9 anchors color continuity with case opening. The modernized quantity sheet, composable filters and atlas are original refinements. No historical asset is included.

## Performance method

One Studio session, OBS closed, identical pinned camera and 1223×559 safe desktop viewport, 336 mock stacks. Paired five-second samples in forward and reverse order with warmup. Compare world only, full inventory, no rarity motion, no gallery previews, paper-only, active scroll with and without previews, and sky-only camera with and without inventory. The sky camera excludes scene rendering from the view while leaving world simulation running. I4 additionally compares its cached gallery to the same I4 source with forced live 3D gallery. Record actual RenderStepped rate and percentiles, Roblox engine memory, render CPU and draw calls, where exposed. The wall frame interval includes scheduling, so it is not the same as CPU rendering time. A flat near-zero GPU value is not used as evidence. Studio emulator captures are not physical-phone timings.

## Measured results — Studio, OBS closed

Two five-second windows per row; p50 and p95 are averages of the two window percentiles. I3 and the final I4 reopened at the same 1223×559 safe area, Q1, same camera, 336 stacks and 348–354 median scene draws. The runs were sequential; time of day differed (19.42 versus 18.33 in-world), and scene phase and system load can vary. Use the same-source toggle below to isolate rendering rather than attributing the full version-to-version change to the cache.

| Mode | I3 FPS | Final I4 FPS | I3 p50 / p95 ms | Final I4 p50 / p95 ms | End memory I3 / I4, MB |
|---|---:|---:|---:|---:|---:|
| World only | 50.58 | 51.42 | 19.68 / 25.06 | 19.54 / 24.77 | 4,932 / 5,039 |
| Inventory open | 46.05 | 52.21 | 22.70 / 25.44 | 18.18 / 24.76 | 4,938 / 5,043 |
| Scroll (~2,555 px) | 45.50 | 47.75 | 21.84 / 25.23 | 20.85 / 25.12 | 4,940 / 5,043 |

End memory is Roblox Stats process-level engine telemetry, not an isolated UI heap. Final I4 did **not** demonstrate lower total memory (+~105 MB open in the comparable run); each build’s open inventory used approximately 4–6 MB more than its own world-only average. Neither build locked to 60 FPS without recording.

In a second scene phase with ~200 draws, using the identical I4 renderer immediately before the final scroll-anchor-only fix, at ~2,552 pixels scrolled the cached gallery averaged 53.4 FPS versus 52.0 forced live, p50 17.7 versus 18.7 ms; static 55.5 versus 55.3. World only was 56.1 FPS. Motion off alone gave 55.1 versus 55.5 full, within this short run's variation. Sky-only (~4 draw calls with simulation unchanged) was 56.8. In the earlier I3 inactive-window control, native Studio logged an inactive application and produced ~15 FPS whether rendering the world or the inventory. This is not comparable to foreground results and is not a cache improvement. In I4 native Studio the gallery presented 30 thumbnails with zero gallery ViewportFrames and a 1,741,824-byte local atlas; the inspection code keeps a live 3D view rather than using that atlas for its model.

## Play and capture evidence

- Reopened the exact final I4 place and entered Play successfully. Actual Studio desktop was ten tiles across at 1223×559; the iPhone 13 simulator showed four columns in portrait (389×704 safe) and six in landscape (749×331). Mobile is Studio's simulator, not a benchmark on physical hardware. The native player list can cover the outer blank right margin in landscape; it did not overlap the demonstrated Inventory buttons.
- In the exact final desktop Play session, a keyboard-entered quantity of 2 Drift Visors generated a 2,050 mock payout. Commit left 8,504 copies (from 8,506), removed 2,050 RAP, and did not change the mock wallet. Captured the on-tile overlay, lock interaction and SOLD feedback. Portrait shows filtering and the exact-value detail card; landscape shows scrolling and bulk controls.
- [[Inventory I4 - Desktop Gameplay.mp4]] and [[Inventory I4 - Mobile Gameplay.mp4]] are edited cuts of actual Studio Play, 1920×1080/60 export with original 48 kHz stereo; that export setting is not live game FPS. The sale audio is present and portrait/landscape tap samples match native waveform. Early desktop sections were quiet. [[export-integrity.json]] and [[reviewed-plan.json]] contain cut/time and decode checks.
- [[I4 - Independent QA]]: exact final source passed 47 detached suites, including reduced motion, multiple filter sets, locked-sale protection, hover/hold gesture behavior, extreme quantities, scroll anchors and 129 layout samples at varied resolutions/UI scales. This supplements rather than substitutes for native Play, and not every resolution/scale or long-press gesture was verified on a physical device. A follow-up automation attempt to sweep the mobile controls stopped when it could not find the Inventory in the simulator; this is not counted as passing a live matrix.
- Six native workers contributed cache, filter, style, overlay, QA and recording, requested as GPT-6.3 Astra (three Persistent, three Ultra). Actual backend model, effort and usage were not exposed for independent verification. No T3Code, publication, uploads to Roblox or gameplay backends. Trading remains deferred pending review.

## Build integrity

Final place SHA-256: `0837a500425b23284750dc73e0546ce3b79ccaedd47bddd679cefc274fcad6ec`. Final client SHA-256: `e688c5fb7e652493264696ea3a7e5f4c11f39bd3b45982e3b478dedf863c4452`. 45 scripts compiled; serialized place content outside the client source was byte-identical to I3. The I3 backup and original source matched SHA-256 `3ca5edef1821bdac775a11dea4fb8807a1ff21f2f3e69ae681e4b28812cc28a1`; Build 11 and prior prototypes were preserved.

Final native desktop stress check: 115% scale, ten columns, 336 distinct mock stacks, 987,666,440,557 copies and 1,935,684,823,151,511 total RAP. Verified at 14:24:19 UTC.
