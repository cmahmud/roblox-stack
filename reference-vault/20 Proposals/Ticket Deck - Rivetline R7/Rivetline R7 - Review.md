# Rivetline R7 — Cases proportions review

**Separate local UI prototype.** R6 was copied and verified byte for byte before work. Build 11, R1, the Visual Contract, previous places and the eight-button Ticket Deck dock are unchanged. No Inventory, real economy, gameplay service, asset publication or release work.

## Direct sources

The [owner screenshot collection](../../30%20References/Historical%20Case%20Clicker%20-%20Local%20Video%20Atlas/Owner%20Screenshot%20Collection/00%20Owner%20Screenshot%20Index.md) contains the 35 source PNGs and 10 contact sheets supplied for this task. 33 source PNGs come from videos 6–9. Original filenames, timestamps, image dimensions and per-file checksums are recorded. All other interface families are kept only as references. Do not assume the images establish exact dates or authorize use of displayed artwork.

The source measurements and final Studio comparison support three design decisions:

| Element | Direct observation | R7 result |
|---|---|---|
| Wallet | Video 9 · 05:40 shows a small white Case-Bux capsule centered along the top, distinct from overhead RAP; 100×20 on a 640×360 source. | Case-Bux centered at 130×33 on tested desktop; compact Tix adjacent with a 4px gap, icon + value with no extra labels. Slightly translucent and kept inside Roblox safe insets. Overhead RAP remains in-world; unrelated dock destinations unchanged. Existing docked alternative remains in Settings. |
| Reel | Video 9 · 00:00 shows edge-to-edge rarity tiles, thin split gold index, white faceted surround. Each original white border was about 42 px for an 84 px tile. | 90 px tiles and **5 px** white lips on tested desktop; 72/70 px tiles and 4 px lips in portrait/landscape. Original photo proportions preserved rather than stretching wide accessories. Same fixed center, same native winning ViewportFrame; quiet faceted lips and separate Skip/Close controls. |
| Reward | Video 9 · 05:00 visually measures about 240×126 (1.90:1); centered near 36% of the full screen height. Video 8 · 09:25 shows the diagonal coral SOLD sash over the same item. | 430×224 (1.92:1), centered near 37% height in desktop Play. R6 was 435×416; height is down 46%. Portrait uses 372×194; landscape 430×224. Name and quantity lead, green mock value and named rarity appear above the art, and four shallow colored actions retain full 48px hit areas. |

The seven existing case meshes, physical unlocking mechanisms, 2.64–3.23s durations, and established sound layers are preserved. Stage→reel→reward keeps the same center and prize art. Reel stamp crops use the exact same original placeholder silhouettes, and Equip resets the single-item framing for its temporary mannequin. Open Again creates a new mock receipt; Keep, Equip and Close do not write to inventory or the player. Sell requires a separate confirm and a 320ms guard; a repeated tap at the Sell location hits Cancel, not Confirm. The red stamp and green payout acknowledge the existing mock quote once. No wallet change.

## Verification

- Assembled change touches only one LocalScript's source. All 45 script nodes compile; 14 embedded local art modules preserved.
- Independent detached checks: **78** size/scale/wallet setups, **468** mock receipts, **16,121** virtual frames, **7,749** pin samples with no crossings, **1,326** thin-border checks, and at most **0.5px** winning center drift. Standalone wallet and reward fixtures are under Authoring.
- Actual Studio Desktop at **1094×617** (safe 1094×559), iPhone 13 portrait at **389×762** (safe 389×704), and iPhone 13 landscape at **749×389** (safe 749×331). Across final takes: 11 natural openings and 5 skips, all seven tiers on desktop. Both phone orientations exercised replay, Skip, Equip preview, cancel/reconfirm sale, Keep and Close. Ultimate showed +1,250, and Rare showed +80; all takes ended with 10,000 Case-Bux and 36 Tix unchanged. Devices were emulated in Studio, not tested on physical hardware.
- Independent capture review sampled 97 key frames plus 24 additional Epic transition frames. 286 sampled desktop reel frames had zero blank-art flags. In the shortest views the wallet may hide while the Cases register occupies its space; the register still shows the balance, and the wallet returns on reward and after close.
- Five native GPT-6.3 Astra workers requested Persistent or Ultra across stage, reward, HUD, historical measurement and independent QA. No independently exposed runtime receipt confirms actual per-worker model or effort. No T3Code, Pstack, or paid external APIs.
- Studio reset to desktop editing mode; one instance. Isolated OBS app-only capture session closed and original preferences restored byte for byte.

[Desktop Play](Studio%20Evidence/Rivetline%20R7%20-%20Desktop%20Gameplay.mp4) · [Phone portrait and landscape](Studio%20Evidence/Rivetline%20R7%20-%20Mobile%20Gameplay.mp4) · [Visual comparison](Studio%20Evidence/Historical%20references%20vs%20Rivetline%20R6%20and%20R7.jpg) · [Independent QA](Studio%20Evidence/R7%20-%20Independent%20QA.md)

Both video exports are 1920×1080 at 60fps output, with original Stereo Studio app-only sound, no microphone or added sound effects. Desktop is a continuous run; phone edit trims a pair of stationary moments between actions. Output frame rate is not a frame-rate measurement of the underlying game. This is a local review candidate only.

