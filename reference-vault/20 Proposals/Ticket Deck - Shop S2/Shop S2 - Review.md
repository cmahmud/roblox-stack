# Ticket Deck · Shop S2

Local mock-only review candidate. Built from the byte-verified Shop S1 backup; no purchase, entitlement, payouts, odds/progression change, backend, publication or adjacent interface development.

## Shop finish

- Existing Gamepasses, Boosts, Case-Bux and Redeem Codes retain S1 prices and placeholder terms. Products use explicit Preview actions, and the proposed regular pass prices are not represented as past prices.
- Native GPT Image created a 16-object sheet for all 13 priced products plus redemption, gift and ownership marks. The flagship uses a die-cut blue/brass ticket with recognizable fast-forward hardware. Obsidian/violet Unobtainables, shaped gold VIP, a blue radio and a coral tag supply distinct silhouettes. The cash range grows from loose bills through a stack, pouch, lockbox and the largest open vault.
- Only sourced local PNGs and the serialized sprite data belong to this review copy. It uploads no assets to Roblox and does not need the source sheet at runtime.
- Custom Tag is a private mock editor with color/chroma controls and a sample overhead-style nameplate. Luck boosts share one local 2× timer and extend only time. The countdown outside the Shop is a mock status display.

## Cases sold receipt

Owner reference 1 is the exact current Frostband Visor receipt; reference 2 and 3 show the existing Legendary selector, which stays unchanged. Have the same reward panel retain the SOLD stamp, payout and action strip. Sell and Equip cannot act again on the sold item. Open Again should act immediately; the protected confirmation preference and mock wallet remain unchanged.

## Release boundary

See [[Shop S1 - Roblox policy and release gates]] for the existing policy research. There is still no integration with real purchases, paid luck, currency, code distribution, public tags, or progression. Trading, Marketplace and Upgrades are intentionally outside scope.

## Native verification and rollback

- Verified S1 backup SHA-256: `60197f16eb1039d3d7ad56d1f501a6edc196b4ff0e89470304b19b0dc95f0c42`. Its protected original and backup stayed byte-identical. Final S2 SHA-256: `af648a7326445bc9955aa7f30f1df3baf50888dc3da82b5bd8d61e7a32396378`. Final client SHA-256: `e8d3256993b4631660d3c4a271d9f66b30ea29f041f4edd9861f6a2ca17124d6`; all 45 scripts compiled. Only Ticket Deck’s client script changed relative to the S1 place.
- Saved the final review copy natively, fully quit Studio, compared its serialized LocalScript to the final source byte for byte, reopened the place and played it. Every generated sprite (all 13 priced products plus 3 supporting marks) mounted. Native pixel readback was exact with **no fallback**: atlas SHA-256 `0a7eacdb9d5fa44d3573ec94756f960ce07ff60ac8da4d785bc5a19ea8c4c47b`. See [[Shop S2 - Artwork integration]] and [[Studio native verification.txt]].
- Desktop Play: full Gamepasses grid, compact Skip preview and Owned state, private tag on a sample avatar, picker and Chroma/Prism, VIP then Custom Tag gating, 15 + 30 minutes → 44:58 at one 2× rate, visible countdown after Shop closes, Reserve pack preview, invalid/valid/duplicate code states. The balance stayed 10,000 through every action.
- Desktop sold receipt 1 (+375) retained past the former timer, including attempts on disabled Sell and Equip. Open Again produced receipts 2 and 3 in place, and sales showed +1,500 and +3,750. iPhone portrait retained receipt 3 after rotation, rejected a tap on disabled Sell and opened the fourth receipt in the same window before selling again. Device tests were Studio emulation (389×704 portrait at 100%, 749×331 landscape at 115%), not physical hardware. The corrected landscape nameplate fits the sample instead of bleeding into the picker.
- Detached S2 suites also covered 546 instant Cases loops and 42 normal reveals; 114 Shop view sizes/scales; 45 integrated tag layouts including the widest accepted name; 180 HUD configurations; and 1,500 atlas adapter assertions. The broader layouts are logical tests, not all live visual sessions.
- Six native delegated workers were requested as GPT-6.3 Astra: four Ultra and two Persistent. Actual backend model and effort were not exposed independently. No T3 or Pstack was used. One Studio instance remains; Play is stopped, the original OBS profile selection was restored byte-for-byte, and the Studio focus-only audio setting returned to its original true value. No asset uploads or publication.

## Review recordings

[[Shop S2 - Desktop Gameplay.mp4]] (46.70 seconds, Cases begins at ~0:33) and [[Shop S2 - Mobile Gameplay.mp4]] (23.35 seconds, iPhone 13 portrait and landscape at 115%). Both are actual Studio Play after the final native save and reopen, with the original Studio-only game audio. Export validation decoded every frame, confirmed 1920×1080/60 Hz media cadence and original stereo track alignment. The capture profile did not record a microphone or the rest of the desktop. Media cadence is not a game-engine FPS benchmark.
