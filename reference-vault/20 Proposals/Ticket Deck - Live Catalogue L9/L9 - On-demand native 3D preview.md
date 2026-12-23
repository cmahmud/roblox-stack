# L9 · On-demand native 3D preview

This is an unpublished local review only. L9 changes just the TicketDeckV4 catalogue LocalScript of L8. Data shards, the six-ID wear allowlist and server, thumbnails, saved RAP, pricing, drops, economy, Marketplace, Trading and persistence are untouched. See [[Ticket Deck - Live Catalogue L8/L8 - Native asset coverage]] and [[Ticket Deck - Live Catalogue L6/L6 - Master catalogue audit]].

## Files
- Place: `Studio Test Build/Ticket Deck v4 - Live Catalogue L9 3D Preview Review.rbxlx`
  - Revision 3, SHA-256 `ca65e621e47beb24783127f530fb617e94b5d662ca7d8536bd8342a842c4a448`
  - Copy at `Backups/L9 revision 3 - verified copy.rbxlx`
- L8 rollback: `Backups/L8 Thumbnail Release Review - verified backup.rbxlx`, SHA-256 `551bd6a01adc4b34ac3935195dc099b84504029ad5c510636977270ec960090c`
- Code and offline tests: `Evidence/3D/`
  - `client.patch` is the full diff against L8.
  - `round2.patch` holds the revision 3 presentation fixes.
  - The build report, the fixture, and `test.sh` for rbx-headless 0.6.1 (seed 919, two jobs, with a deliberate wrong-ID control that fails).
- Per-item status: `Evidence/Case Clicker - L9 Asset Coverage.csv` (2,644 rows)
- Partner hold review: `Evidence/Holds/L9 partner hold review.csv`, with the raw provider JSON alongside
- Coverage research, evidence only and not merged: `Evidence/Coverage/`
- Studio screenshots: `Evidence/Studio/` (prefix `R3-` = revision 3)

### Incident, recorded for audit
During setup, an accidental Studio save rewrote the L7 file. I restored it byte for byte from the verified L7 backup (`0fa5ab91…`) and kept the saved state as `Backups/L7 Studio session state saved 2026-12-19 (accidental save, preserved).rbxlx`.

## How the preview works
- **When it builds:** only when the player chooses Preview R15 or Preview R6 on a record whose ID has been verified.
- **How it builds:**
  - The client calls `Players:CreateHumanoidModelFromDescriptionAsync` with `AssetTypeVerification.Always`, using a neutral gray body and the single requested slot set to the exact ID.
  - It requires an exact User/1 creator, ID and type match, and the rig's applied description must return the same ID.
  - The rig must contain exactly one accessory, attached with a native joint.
  - The default Animate script is removed. Other scripts, Tools and WrapLayers are rejected, and rigs are capped at 512 descendants (R15) and 128 (R6).
- **How it's shown:**
  - The rig renders in a ViewportFrame with its own camera, framed from the front on the head and accessory.
  - It is labeled "Preview only — not owned, not equipped, not a reward". The player's character is never touched.
- **Load limits:**
  - Single flight, where the latest selection wins and stale results are destroyed.
  - A 24-template cache, a 12 s timeout and one retry.
  - On throttling, builds pause for 60 s. On a denial, that ID is blocked for the session.
  - Nothing is preloaded.
- **Gear:** never loaded, because no display-only route exists that avoids Tool code. Gear keeps its real thumbnail and shows "Gear preview blocked".
- **Other non-preview states:** classic faces and layered items say "unsupported in L9". Partner holds say "Partner preview withheld". The pending item shows "image pending" without any stand-in image.

## Verified in official Studio Play, 2026-12-19
| Check | Result |
|---|---|
| Real thumbnails, desktop | Pass: first page, the Dominus family, Pal Face, Ban Hammer (grid and detail) |
| Real thumbnails, iPhone 17 Pro portrait and landscape | Pass |
| 3D preview, R15 and R6 (exact applied ID) | Pass: Paper Hat 10476359, Nerd Glasses 11884330, Valkyrie Helm 1365767, Black Iron Horns 628771505, Workclock Headphones 172309919, Classic ROBLOX Fedora 1029025, Dominus Empyreus 21070012 |
| 3D preview, R15 only | Pass: Dominus Astra 162067148 (desktop and phone), Dominus Aureus 138932314 |
| Fast switching (Astra → Back after 150 ms → Aureus) | Pass: one viewport, only Aureus shown |
| Close mid-load, then reopen | Pass: 0 viewports, no orphan rig, character accessories 0 |
| Ban Hammer 10468797 | Pass: "Gear preview blocked", 0 Tool instances, real art shown |
| Faces 86485810, 440739518 | Pass: explicit unsupported state |
| Pending 335133696 | Pass: explicit "image pending", no stand-in. The provider still reported `Pending` with an UnavailableImage URL at 2026-12-19T04:15Z |
| Partner hold, Gucci Guitar Case 6803395856 | Pass: image and preview withheld |
| Revision 3 fixes | Pass: detail image no longer covered; front-facing camera on both rigs; gray body; preview scrolls into view; landscape viewport at 80% of the results height |

Not exercised in Studio: delayed or failed loads, throttling and denial (headless only); real touch hardware; R6 for the two R15-only items.

## The 63 partner holds
I checked every one individually with Roblox's documented thumbnails endpoint at 2026-12-19. All 63 returned `Completed`. Each is a **project hold** for partner branding, not a Roblox denial. Brands:
- Gucci 31
- Vans 9
- Forever 21 5
- Ralph Lauren 4
- KSI 3
- RIVALS 3
- Deddy Bear 2
- NFL 2
- TH Monogram 2
- McLaren Racing 1
- The Chainsmokers / Festival Tycoon 1

Only Gucci Guitar Case was opened in Studio. Releasing any hold needs an owner decision on rights, not a technical fix.

## Counts (status layers in the CSV)
| Layer | Count |
|---|---|
| Metadata verified (User/1) | 2,573 of 2,644; 71 unresolved historical rows |
| Thumbnail available in place | 2,509 |
| 3D supported in code (rigid accessories, R6 and R15) | 2,184 |
| 3D actually rendered in Studio | 9 (7 on both rigs, 2 on R15 only) |
| Code-supported but not yet rendered in Studio | 2,175 |
| Blocked from 3D | 389: gear 319, partner holds 63, layered 5, classic faces 2. Plus 71 unresolved with no ID |
| Blocked states confirmed in Studio | 5 |
| Temporary in-game equip | Unchanged: the six existing L8 allowlist IDs only, not re-verified for fit in L9 |
| Eligible for simulated Cases/Inventory rewards | 0, unchanged |

This is not a completed bulk import. 2,184 items can be previewed on demand; 9 have been seen rendering.

## Coverage reconciliation (evidence only)
I ran 325 documented requests with no 429 responses.
- **Limited and Limited U:** none are missing from the index. The Dominus family is complete at the asset level.
- **Off-sale candidates:** 114 verified User/1 off-sale items are recorded in `Evidence/Coverage/coverage_candidates.csv` for owner review. None were added.
- **The 71 unresolved references:**
  - 15 match a User/1 name exactly. Nine are aliases of items already indexed. Two are proposed: Ares 58261078 and Dragon Ninja Mask 74175019, both seen at 06:27 in video 8.
  - 1 is ambiguous: Headstack could be 1080950 or 1080942.
  - 3 exist only as bundles: Epic Face, Nibbles, Clown School Dropout.
  - 52 have no User/1 match.

## Integrating more items would need
1. A Studio pass per asset type, or a sampled pass, before marking rows rendered. Code support is not visual proof.
2. Layered clothing: a separate WrapLayer and cage-fit path on R15 only. Classic faces: a decal path that doesn't use a mannequin accessory.
3. Gear: a supported static display route that runs no Tool code. Until one exists, gear stays thumbnail-only.
4. Partner holds: an owner rights decision.
5. Unresolved and candidate items: owner approval for each verified ID before it joins the index.
6. Any wear expansion or reward eligibility: separate owner scope. L9 grants neither.

## Independent review
On 2026-12-19, Gemini Neon (medium effort, read-only) reviewed revision 3 `ca65e621`. Codex, which wrote the code, did not review it. Result: **PASS** on checks A1–A7 with no findings. The checks covered:
- diff isolation;
- explicit-action, exact-ID builds;
- lifecycle and limits;
- blocked and pending states;
- separation from the player's character;
- CSV integrity;
- headless assertions plus a failing control.

## Round 4 — asset-type coverage pass (2026-12-19)
Verified live in official Studio Play (desktop) against unchanged revision 3 (`ca65e621e47beb24783127f530fb617e94b5d662ca7d8536bd8342a842c4a448`, not saved). Zero console errors; player character remained at 0 accessories throughout. Screenshots saved in `Evidence/Studio/R4-*.jpg`.

- **Six newly verified rigid accessory types (both R15 and R6):**
  - **Back** (`19398258`, Swordpack — `BodyBackAttachment`): rendered cleanly on R15 (front + back) and R6 (back).
  - **Neck** (`16598440`, Red Bow Tie — `NeckAttachment`, internal name `Red Bowtie`): rendered cleanly on R15 and R6.
  - **Shoulder** (`1082935`, Headrow — internal `HatAttachment`): rendered cleanly on both shoulders on R15 and R6.
  - **Hair** (`20573078`, Shaggy — `HairAttachment`, internal name `Sideswept Bangs Brown`): rendered cleanly on R15 and R6.
  - **Front** (`101081225`, Conductor's Gold Pocket Watch — `BodyFrontAttachment`, internal name `ConductorsPocketwatch`): rendered cleanly on R15 and R6.
  - **Waist** (`158066212`, Portrait of a Hero in the Alps — internal `HatAttachment`, internal name `Frame`): rendered cleanly framing the mannequin on R15 and R6.
- **R6 completion for previously R15-only Hats:**
  - **Dominus Aureus** (`138932314`, internal name `GoldenDominus`): R6 rendered front-facing on gray mannequin.
  - **Dominus Astra** (`162067148`, internal name `MidnightDominus`): R6 rendered front-facing on gray mannequin.
- **Three blocked layered clothing types verified:**
  - **JacketAccessory** (`10537487639`, NARS Light Reflecting Leather Moto Jacket)
  - **DressSkirtAccessory** (`10896900057`, Carolina Herrera Floral Dress - Klossette)
  - **SweaterAccessory** (`109192260865551`, Holiday Alpaca Sweater)
  - All three loaded real thumbnails, explicitly displayed `"3D preview unsupported in L9"`, and exposed no preview buttons or `ViewportFrame`.
- **Updated CSV totals (`Evidence/Case Clicker - L9 Asset Coverage.csv`, 2,644 rows):**
  - `preview_3d_rendered_in_studio = yes`: **15** (all **15** verified on both `R15;R6`, covering all 8 supported accessory types: Hat, Face accessory, Back, Neck, Shoulder, Hair, Front, Waist).
  - `not_applicable_blocked`: **8** (added 1 each for JacketAccessory, DressSkirtAccessory, SweaterAccessory).
  - `untested`: **2,621** (2,169 supported rigid accessories remain untested visually in Studio).
  - Reward eligibility remains **0**.

