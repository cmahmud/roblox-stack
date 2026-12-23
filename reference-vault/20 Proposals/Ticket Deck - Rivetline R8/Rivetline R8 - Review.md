# Rivetline R8: color, currency and instant opening

Review candidate only. The [R7 backup record](../Ticket%20Deck%20-%20Rivetline%20R7/Backups/R8%20pre-change%20SHA256.txt) verifies a separate byte-for-byte copy at **2026-12-16 11:38:39 UTC**. Studio's unsaved R7 session was preserved separately before closing. Only the Cases/HUD client LocalScript changed in the new R8 place; 45 scripts compile and all original 3D case assets, world, build history and physical opening timings are unchanged.

## What to look for

- **Wallet:** the combined Case-Bux and Tix pair is centered within 0.5 screen px. It sits 12 logical px from the top on the tested desktop and clears the phone's notch and top controls by using the next available safe line. It stays compact, slightly translucent and amount-first. The optional dock setting is still available, and gold RAP stays over players' heads.
- **Palette:** historical videos 6–9 inform the pastel Ticket Deck accents, rarity-colored reel tiles, and blue Open / coral Sell / green Equip / lavender Keep buttons. Legible dark lettering replaces white-on-pastel on the buttons. The award's colored name and edge communicate rarity without spelling it out. White geometric paper, thin reel borders, compact reward proportions and rich model colors remain intact.
- **Number notation:** comma-grouped integers through 999,999; M, B, T, QD, QN, SX, SP, OC and higher, with bounded scientific notation after the named tiers. The same function formats wallet amounts, overhead RAP, quotes, quantities and payouts. Studio portrait at 115% displayed both `999,999` and `1.25SP`; the next fixture displayed `1.05M` and `1.79e308` with both labels reporting TextFits.
- **Skip Animation:** the mock toggle in the Cases register is off initially and stays on for the current play session once enabled. It replaces each opening with a complete static reward immediately. No lock, lid, reel, reward transition or repeat cooldown runs. Open Again updates the same card's accessory, name, quantity, color and quoted value together. One short pooled audio confirmation plays if sound is enabled. The separate one-time Skip and Reduced Motion options for normal openings remain unchanged.
- **Mock actions only:** Keep, Equip preview, protected Sell and SOLD feedback remain. The deterministic mock receipts cycle between local accessories and demonstration quantities; nothing is spent, acquired, equipped on a real avatar, saved or counted toward RAP. No purchases, Inventory, economy, backend, uploads or publication.

## Direct historical references

- [Owner's Skip Animation clip: frames and cadence](Historical%20Reference/R8%20-%20Skip%20reference.md). Register to reward visible at 00:06.733; one fixed reward window replaces the whole prize repeatedly at 00:37.233–00:48.900. 57 visible changes, median interval 0.200s. This is observed input pace, not an inferred game cooldown. R8 keeps the stable card but does not reproduce occasional original thumbnail-loading gaps. The clip includes narration, so it does not establish an isolated original reveal sound.
- [Historical palette and paint analysis](Authoring/R8%20-%20Palette%20study.md) and [wallet/notation implementation](Authoring/R8%20-%20Currency%20placement%20and%20notation.md).
- [Videos 6–9 screenshot collection](../../30%20References/Historical%20Case%20Clicker%20-%20Local%20Video%20Atlas/Owner%20Screenshot%20Collection/00%20Owner%20Screenshot%20Index.md). It stays the primary UI reference; historical accessory imagery is reference-only.

## Evidence and scope

Live desktop at 1094 × 617, iPhone 13 emulated portrait at 389 × 762 and landscape at 749 × 389; observed normal and instant openings in all three. A full live visual take logged 27 outcomes: 3 normal and 24 instant, including 21 in-place repeats. Independent visual checks of 733 repeat frames found a fixed card footprint and no blank accessory. A separate continuity analysis checked 829 raw frames including initial instant reveals. The fastest recorded desktop burst had a 200 ms median gap. This is capture evidence, not a platform latency guarantee. Protected mock sale credited only the display; wallet stayed 10,000 / 36 across review takes. Real devices and production transactions were not tested.

- [Desktop, normal and instant](Studio%20Evidence/Rivetline%20R8%20-%20Desktop%20Gameplay.mp4)
- [Phone portrait, normal and instant](Studio%20Evidence/Rivetline%20R8%20-%20Mobile%20Gameplay.mp4)
- [Landscape screenshots from Studio Play](Studio%20Evidence/R8%20live%20L.jpg)
- [Independent QA](Studio%20Evidence/R8%20-%20Independent%20QA.md)

Both final videos come from the actual audible retake at 1080p60 output, with Studio stereo audio and no added effects or alternate audio. Landscape layout and interaction are independently verified; the landscape clip's missing sound was not substituted with another take's audio.

A five-worker native swarm split wallet/notation, reference analysis, palette, instant interaction and independent QA. GPT-6.3 Astra Ultra was requested for four and Persistent for instant implementation. The launches were accepted; actual per-worker runtime model/effort and usage were not independently exposed. No T3Code, Pstack or external paid APIs.
