# Ticket Deck · Shop S1

This is a local, mock-only review build based on Inventory I4. Trading, Marketplace, Upgrades, monetization and backend functionality are explicitly not included.

## Design

The flagship is Skip Animation, because it changes the cadence of play. A feature scene and one deliberate preview action make it feel important without burying the rest of the shop under banners. The lighter geometric paper, compact heading and pastel category colors are inherited from Ticket Deck/I4. V8 at 06:54 and 09:04.5 shows the historical relationship among a compact faceted sheet, a category index and one main item/action. These are references for layout character, not proof of an exact legacy Shop panel.

Prices are labeled launch concepts and proposed regular prices. Nothing is described as a past price; there is no urgency timer or fake stock limit. Every button follows into a clearly marked mock purchase preview, never a real Roblox purchase prompt. Optional visual ownership and mock boosts reset with the client. Currency rewards and demo codes do not credit balances.

## Candidate catalog

| Gamepass | Launch concept | Proposed regular |
|---|---:|---:|
| Skip Animation | 1,499 | 1,999 |
| Unobtainables | 499 | 800 |
| VIP | 499 | 800 |
| Double Case-Bux | 249 | 400 |
| Radio | 249 | 400 |
| Custom Tag, requires VIP | 249 | 400 |

Boosts: 2× Luck for 15 minutes / 15 Robux or 30 minutes / 25 Robux. Confirming consecutive preview purchases extends the single 2× timer. It never applies luck to Cases. Case-Bux package price concepts: 19, 49, 99, 249, 499. Currency amounts are illustrative placeholders. Redeem Codes offers preview-only cosmetics: PIER → Pier Pennant, BLOOM → Blossom Trail. No production codes or gifts exist.

## Boundaries

No MarketplaceService purchase prompts, remote calls, persistence, Roblox uploads, public release, odds changes, real entitlements, real code redemption or grants. Tag edits affect only the local sample, not the actual user’s public nameplate. Existing Cases behavior, I4 Inventory, HUD and world are preserved. Use reduced-motion and sound settings; don't equate a 60 FPS video export with live frame rate.

See [[Shop S1 - Roblox policy and release gates]] for live-release dependencies and [[Shop S1 - QA matrix]] for the acceptance plan. [[Shop S1 - Independent design review]] has the visual evidence and review criteria. The new Shop view does not override DEC-004/DEC-011 or the approved visual contract.

The attached build uses native GPT Image for the Skip Animation flagship ticket, mounted locally as a verified 180×124 EditableImage sprite. The other icons in this candidate are distinct original native Roblox vector components, not GPT Image assets. Their native construction works without external storage or upload. The attempted full generated icon sheet did not make it into this build.

## Verified Shop S1 behavior

Inventory I4 was copied byte-for-byte at 2026-12-16 15:52:08 UTC. The baseline stayed at SHA-256 `0837a500425b23284750dc73e0546ce3b79ccaedd47bddd679cefc274fcad6ec`. S1 is a different place file at `60197f16eb1039d3d7ad56d1f501a6edc196b4ff0e89470304b19b0dc95f0c42`; only the Ticket Deck LocalScript CDATA changed relative to the I4 place. All 45 scripts compiled.

- Actual Studio desktop Play at 1223×559 safe area, with the existing world, at 100%. Tested the flagship purchase preview and its mock Owned state; Custom Tag routes through VIP first, then to the Tag preview, then applies a private chroma/color/text selection. No public label changed.
- Actual 15 + 30 minute confirmation showed 44:58 of one 2× boost; the subsequent iPhone 13 portrait 15-minute confirmation extended it again. The Shop-only timer is illustrative and no odds changed. Wallet remained 10,000 in all captured shop actions.
- Actual pack preview left the wallet unchanged. Actual code states showed invalid, PIER success, repeat blocked, and BLOOM success.
- iPhone 13 portrait 389×704 at 100%, landscape 749×331 at 115%, inside Studio emulation. The revised Close button on the left worked while Roblox’s player list stayed visible on the right. Captured swipes, portrait success and redeem/pack states in landscape. Not physical-device or store-sandbox testing.
- Detached model: 3,136 assertions and five rejected breaking variants. Detached UI: 45 layout configurations across sizes and 90/100/115%, 139,846 assertions, deliberate bad dock rule rejected. Input/bounds fixtures supplement Studio, not a claim that each layout ran physically.
- Native shop artwork loaded with one generated flagship art sprite plus original vector icons. Six native workers requested GPT-6.3 Astra (four Ultra, two Persistent). Independent actual model/effort telemetry was unavailable.
- Local Play ended with one Studio instance; the app-only OBS capture profile and the prior Studio audio focus setting were restored. No T3, publishing, real payout, prior-place edits or work on the deferred interfaces.

Evidence: [[Studio native verification.txt]], [[Shop S1 - Desktop Gameplay.mp4]], and [[Shop S1 - Mobile Gameplay.mp4]]. Both recordings are actual Play, with app-only original audio; 60 Hz export is not a claim about engine FPS.

Independent live-frame critique: [[Shop S1 - Studio frame addendum]]. The green price controls read a little too much like live purchase buttons; a **Preview** verb with the price as adjacent text is the suggested next refinement, not included or needed for this local-only test.

Capture validation: Desktop 25.70s, 1,542 decoded frames; mobile 15.05s, 903 decoded frames. Both 1080p/60 Hz H.264 containers, 48 kHz stereo source audio with checked sync. No external soundtrack or artificial interaction sounds were added. See [[export-integrity.json]].
