# Upgrades U3 gameplay capture review

Actual Roblox Studio Play footage. OBS captured only the Roblox Studio application and its audio. The export crops the editor to the gameplay view, retains its aspect ratio with black padding where needed, and cuts idle gaps. No synthetic scenes, speed changes, overlays or added sound.

Desktop 1920×1080 at 60 decoded frames/s, 29.783 s, 48 kHz stereo AAC. 1,787 decoded frames all at sequential 1/60 s PTS; AVFoundation packet count is not the presentation frame count because decoder preroll is present. 30 direct crop-to-export comparisons: mean absolute pixel error max 2.623/255. Peak original audio −20.31 dBFS; source sample matching identifies click/upgrade and opening/sale percussion with correlation evidence in audio-matches.json.

| Export time | Observed action |
|---|---|
| 0.00–5.55 s | Permanent Multi-Open starts at 1, increases to 2 and 3 on successive mock Tix upgrades, Cases quote reflects ×3. |
| 5.55–13.70 s | Ultimate is blocked at 10,500 with 10,000 mock Case-Bux, then Rare shows a 450 cost, physical unlocking, reel, and one award of three Bayside Shades at 55 RAP each / 165 combined. |
| 13.70–18.45 s | Protected total-stack sale, opt-out checkbox, then in-place SOLD +165 mock payout. |
| 18.45–27.35 s | Mock Skip bypasses animation, opens three Coral Headphones and three Bayside Shades in successive reward stacks; immediate Sell All and Open Again stay in-panel. |
| 27.35–29.78 s | Equip provides a wear preview of the awarded accessory. |

The Case-Bux price gate and payout are local preview values, not purchases or persisted balances.

### Mobile

Actual Studio iPhone 16 emulator, portrait and landscape. Export 1920×1080 / 60, 8.483 s, 509 decoded frames with exact 1/60 s presentation cadence, original stereo AAC 48 kHz, 15 framing checks at <=0.791/255 pixel MAE against source. Black side bars preserve the portrait aspect ratio. Verified only the gameplay portion; the interrupted idle capture tail is excluded. No footage or sound synthesized.

| Export time | Observed action |
|---|---|
| 0.00–2.17 s | Portrait Rare quote: ×3 for 450 Case-Bux. Skip opens directly to one Solar Crown stack of ×3 at 150 RAP each / 450 combined. |
| 2.17–5.20 s | Sell Solar Crown stack for +450, Open Again directly to three Bayside Shades and sell those for +165. SOLD remains on the reward card, with Open available. |
| 5.20–8.48 s | Same reward and payout persist into the landscape layout between native touch controls. Portrait contains audible Studio opening/sale sound; the settled landscape display has no distinct UI sound event. |
