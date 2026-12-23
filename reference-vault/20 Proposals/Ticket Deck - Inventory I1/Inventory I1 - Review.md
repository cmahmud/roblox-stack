# Ticket Deck · Inventory I1

**Local review prototype.** R8 was backed up at **2026-12-16 12:01:36 UTC** and verified byte for byte. The open R8 Studio session was saved separately before closing it; Build 11, R8 and all earlier proposals remain unchanged. See [the backup record](../Ticket%20Deck%20-%20Rivetline%20R8/Backups/I1%20pre-change%20SHA256.txt).

## Final Cases changes

- Dock order: **Click for Case-Bux → Cases → Inventory → Trade → Shop → Market → Rebirth → Upgrades**. Icon and color follow their destination. Currency and overhead RAP treatments remain unchanged.
- Normal openings no longer have a one-off Skip control. The session-only **Skip Animation** switch in the register takes an opening straight to a complete reward. It preserves in-place Open Again. Reduced Motion remains a separate setting.
- The seven reward silhouettes now fit to measured visible bounds, not a single nominal square. Wide wings and shades grow without clipping; tall shapes keep their aspect ratio. The reel and the opening case models are unchanged. Confirmation makes space for its checkbox without changing the quoted reward.
- **Don't ask again** changes the shared preference only after a confirmed sale, not after Cancel or closing the panel. **Confirm sales** in the gear restores or disables prompts for Cases and Inventory. It does not override item locks. The confirmation preference, inventory fixtures and outcomes all reset on the next fresh Play session.

## Inventory design and behavior

[The source comparison](I1%20-%20Footage%20review/I1%20-%20Inventory%20footage.md) pairs 17 actual gameplay stills with three annotated sheets. Video 7 at 05:15–05:18 preserves the collection behind a direct-sale prompt; video 8 at 06:25–06:30 shows a fixed action rail beneath the scrolling color grid; at 08:35–08:37 the original quantity decreases without a page transition. These are visual references only and contain no artwork reused in the build.

I1 carries forward faceted white paper, closely packed square rarity fields, accessory-first thumbnails, a concise name/quantity/value line and separate action space. Unlike the source, dark ink over pastel remains legible, the lock is visible at rest, and on phones the gallery and actions adapt without requiring hover. RAP for the entire demonstration collection is separate from the displayed search results and uses the same shorthand as Cases and the wallet.

The starting fixture is **21 distinct stacks / 127 copies / 2.76M mock RAP** (exactly 2,768,910). Local preview actions include search, sort, filters, inspection, equip/unequip, lock/unlock, quantity sales and bulk selection, locking and selling. The sales model freezes each quote and validates every row before changing an unlocked count. With prompts off, selling a single selected stack acts on one copy; the bulk action applies only to selected eligible stacks and leaves locked stacks alone. The mock Case-Bux wallet is never credited. Equip marks the fixture in the interface; it does not grant, dress or save a real item.

**Not implemented:** real Inventory persistence, item drops/distribution, real RAP, economy, external assets, gamepass purchase, Trading, other interfaces or publishing. Trade, Shop and the other old dock stubs are untouched.

## Verified Studio behavior

The assembled place changes only the HUD/Cases client script. All 45 script nodes compile. Independent QA executed 15 detached suites, tested 78 size/scale/wallet configurations and checked all 1,638 thumbnails for layout. All 78 early confirmation clicks were blocked in the timing fixture. The separate pure mock model passed a 5,000-case seeded sale/lock sweep. These are logic and geometry checks, not physical-device tests.

| Live Studio take | What it verified |
|---|---|
| Desktop | Six across and two full rows at the tested display size. Search “Lantern” returned three stacks. Highest-price sort and Locked filter worked. An equipped and locked Aurora Lantern remained protected; unlocking allowed two copies to sell for a 55,000 mock quote. Checking Don't ask again and accepting disabled the next prompt. A bulk sale left the exact three locked stacks, with 1,021,500 mock RAP remaining. Settings restored confirmations. |
| iPhone 13 portrait emulation | Three across, scrollable collection, and a fixed touch action rail. Equip, lock, blocked sale, unlock, two-copy sale and SOLD feedback worked. Mock RAP fell from 2,768,910 to 2,713,910; the wallet stayed 10,000 / 36. |
| iPhone 13 landscape emulation | The short gallery was scrollable and the action rail left the thumbstick and jump control clear. Five Drift Visors sold for a 5,125 mock quote; the selected locked Gale Crown was excluded. Unequip All cleared the equipped badges. |
| Final Cases smoke | Normal stages ran without an individual Skip control. Cancel kept confirmations on; accepting with opt-out disabled them. The register switch produced an instant reward and Open Again worked in place. Direct sale and resetting confirmations in Settings also passed. |

[Desktop Studio Play, with original app audio](Studio%20Evidence/Inventory%20I1%20-%20Desktop%20Gameplay.mp4) · [Portrait and landscape Studio Play, silent capture](Studio%20Evidence/Inventory%20I1%20-%20Mobile%20Gameplay.mp4) · [Studio stills](Studio%20Evidence/Inventory%20I1%20-%20Studio%20stills.jpg) · [Independent QA](Studio%20Evidence/I1%20-%20Independent%20QA.md)

Both MP4s are actual Studio captures with 1080p60 output, not animated mockups. All exported frames decoded. Desktop sound was decoded and measured. The mobile capture track remained silent after recapture; AudioLoaded was true in both orientations but does not prove audible recording. No sound was dubbed onto mobile footage. The original Studio audio-focus setting and recording preferences were restored; one Studio instance remained in desktop Edit mode.

## Next pass, not in I1

- Owner deferred **typing a custom sale quantity** and **about seven items per desktop row**. This build uses minus/plus/All and six columns on the tested desktop; portrait stays three up.
- Tighten compact bulk-sale wording to show the number of eligible copies instead of selected stacks, and fix the singular “locked stack.” Retain the selection name at the action rail when the selected tile scrolls out of view. These are review issues, not sale-protection failures.
- Record a phone take with independently audible Studio sound. Physical-device behavior is not yet verified.

Five native workers handled UI, mock model, Cases, historical references and independent QA. GPT-6.3 Astra Ultra was requested for four and Persistent for UI implementation. The launches were accepted; actual model, effort and billing were not independently exposed. No T3Code, Pstack or paid external APIs.
