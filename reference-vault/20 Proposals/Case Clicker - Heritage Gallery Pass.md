# Case Clicker: Heritage Gallery Pass

**Status:** prototype for comparison, not approved or published. This is a separately saved Roblox Studio place. Economy, purchases and data are mock only.

- Place: [Case Clicker - Heritage Gallery Pass.rbxl](../../UI%20Prototypes/Case%20Designs/Case%20Clicker%20-%20Heritage%20Gallery%20Pass.rbxl)
- Review: [17-page historical / current / proposed comparison](../../UI%20Prototypes/Heritage%20Gallery%20Review/Heritage%20-%20Historical%20Current%20Proposed.pdf)
- Prior prototype: [[Case Clicker - Heritage Footage Pass]]. The file checksum still matches. Concept A, R1, previous places and Keystone case models were not edited.
- Source register: [[Case Clicker Gameplay Evidence 2017-2020]]. Footage was inspected for composition, timing and interaction, not mined for reusable code, art, UI or sounds.

## Decisions

- Desktop navigation restores Concept A: Case-Bux, Inventory, Cases, Trade, Shop, Upgrades, Market, Rebirth. More is separate; the touch dock remains compact.
- Opening keeps the lead-in, motion and settle rhythm from the footage. The reel is the focus, and the exact winning tile carries into reward. Skip still awards once. Reward actions sit together, outside the reel.
- Inventory centers on accessory thumbnails and uses compact lock/equip state. Trade presents the two offers before controls. Market leads with recognizable accessories, current listings and actual mock history rather than a generic input form.
- Shop, upgrades and rebirth each have their own layout for the underlying decision. The rebirth receipt distinguishes what stays from what resets.
- Selectively used Impeccable for hierarchy and component restraint, LihFolk V2 for compact touch considerations, and Virality references for thumbnail focal contrast. No runtime dependencies added.

## Validation

All 17 comparison rows include matching Studio captures from the saved Footage and Gallery prototypes. Desktop: clicked all eight dock targets; captured seven case entries and their flow; verified the natural reel centers the same winner, the same strip remains on reward, and skip lands on the same item. Playtests were stopped after capture. This is desktop validation for this pass, not a new mobile/tablet certification or a published test.

Independent historical mapping, progression, trade/market, reel/animation and inventory workers requested Astra Persistent. An independent visual review requested Astra Ultra. Actual per-worker model and effort were not exposed for independent verification. No T3Code worker or paid external API was used.

### macOS after the final playtest

```
2026-12-14 05:30:59 UTC
13452     1 3020784 /Applications/RobloxStudio.app/Contents/MacOS/RobloxStudio
Physical footprint:         3.5G
Physical footprint (peak):  4.3G
The system has 25769803776 (1572864 pages with a page size of 16384).
System-wide memory free percentage: 59%
```

## Comparison index

Low-resolution and contextual historical evidence is labeled. Modern additions are not attributed to the original game.


### 01. Desktop dock & balances

[ZephPlayz · March 2017 · ~1:41](https://www.youtube.com/watch?v=dsYw2hLUANQ&t=101s)

**Observed:** Five compact white historical actions above an independent balance. The current Heritage dock exposes six actions.

**Proposal:** Restores the original Concept A eight-slot order and colored rules. The charcoal dock is intentional; we did not clone the 2017 white bar.


### 02. Case picker

[ZephPlayz · March 2017 · ~1:52](https://www.youtube.com/watch?v=dsYw2hLUANQ&t=112s)

**Observed:** The white picker is attached to Cases. Five rows were visible in this early version, with short names and prices.

**Proposal:** Retains R1’s seven rarity tiers and the vertical Antique-type list. Restored dock moves the panel back over the Cases slot, while the blue through orange case art remains original.


### 03. The case before opening

[iSoToxic · February 2020 · 6:45 chapter](https://www.youtube.com/watch?v=qOP2v7PzVfI&t=405s) (context or missing exact match)

**Observed:** Context only: this frame is the start of a spin, not a verified standalone large case preview.

**Proposal:** The selected case gets a larger rendered pedestal and one priced action. This extra preview is a modern addition, not a recovered historical screen.


### 04. Case-opening reel

[ZephPlayz · March 2017 · ~2:02](https://www.youtube.com/watch?v=dsYw2hLUANQ&t=122s)

**Observed:** A wide white band, contiguous rarity tiles, and a fixed split marker leave the world visible. Later footage has a shorter dark-backed reel.

**Proposal:** Replaces the scroll panel with a centered stage. An original case sits in the lead-in; the same fixed marker remains through the established motion and hold. No invented historical timing or audio claim.


### 05. The winning item

[ZephPlayz · March 2017 · ~2:08](https://www.youtube.com/watch?v=dsYw2hLUANQ&t=128s)

**Observed:** The result keeps the landed item and neighbors in a smaller white presentation. By 2020, there is a short footer for opening, selling, and closing.

**Proposal:** Puts the item name and green value above the exact same landed strip. Four compact actions replace nested headings and repeated close controls; Equip is an intentional convenience.


### 06. Backpack collection

[Games With Casperfox · October 2020 · untimed gameplay still](https://www.youtube.com/watch?v=X9BsTtLLW8M)

**Observed:** Dark floating gallery; compact names, category controls and rarity/value cues give the artwork first claim on attention.

**Proposal:** Uses a warmer collectible cabinet and original 3D accessory thumbnails rather than copying the dark skin. Selected-item and bulk controls stay local to the collection.


### 07. Selected accessory

[April 2020 · untimed gameplay still](https://www.youtube.com/watch?v=kCj9LVrb5dY)

**Observed:** The reference places item actions next to the selected card instead of making each item a separate work form.

**Proposal:** Pairs a deliberate larger preview with visible item state and a short action list. Serial data remains secondary; existing Equip, Lock and Sell rules are unchanged.


### 08. Trading workspace

[Natalie Clabo · March 2019 · 2:16 chapter](https://www.youtube.com/watch?v=Zhwy7BFT_rk&t=136s)

**Observed:** Cropped to the actual gameplay pane. Giving and receiving are stacked with independent totals and clear decisions.

**Proposal:** One focused exchange at a time instead of a stack of repeated entries. Keeps the stacked split, item art and high-prominence accept/counter/decline controls.


### 09. Marketplace

[iSoToxic · February 2020 · ~2:27](https://www.youtube.com/watch?v=qOP2v7PzVfI&t=147s)

**Observed:** A dense six-across shelf leads with real accessory silhouettes, short names and bright green prices on dark translucent tiles. The lower-resolution source verifies arrangement, not exact type or colors.

**Proposal:** Proposes a themed stall with original item cards, visible ask prices, and a separate listing ticket or price record. These details are new design, not visual recovery.


### 10. Shop / Tix counter

[iSoToxic · February 2020 · ~6:02 seek sample](https://www.youtube.com/watch?v=qOP2v7PzVfI&t=362s)

**Observed:** Verified Shop interior: a large heading, a dark translucent Passes list, and a separate illustrated Item Shop with green actions. The sample does not establish offer rules.

**Proposal:** Builds a curated shelf with a few distinct illustrated passes and a separate Tix track. Gamepasses remain mock previews and the Tix rules follow R1, not a historical shop offer.


### 11. Upgrade tracks

[ZephPlayz · March 2017 · ~2:54 · recording zoom](https://www.youtube.com/watch?v=dsYw2hLUANQ&t=174s)

**Observed:** The zoomed image supports compact buy rows and local pricing, not an original panel width.

**Proposal:** Two purpose-built tracks show current/next power or case count before the spend. The visual gauges are modern; multi-open remains manually purchased with Tix.


### 12. Rebirth / reset receipt

[April 2020 · untimed gameplay still](https://www.youtube.com/watch?v=kCj9LVrb5dY)

**Observed:** The dark historical dialog leads with before/after capacity, cost and explicit consequences rather than a generic settings list.

**Proposal:** Uses a focal before/after receipt and separates kept from reset. Applies the project’s mock Tix rules rather than copying historical prices, rewards, or capacity rules.


### 13. Player profile / outfit

No verified standalone profile frame in this archive (context or missing exact match)

**Observed:** The footage corroborates player selection and equipment, not this particular profile panel.

**Proposal:** Proposes a compact player preview with collector-facing information. The apparent gap is labeled rather than substituting an unrelated screenshot.


### 14. Collection catalogue

[Natalie Clabo · October 2019 · 4:26 chapter](https://www.youtube.com/watch?v=JyUJabF5sWc&t=266s) (context or missing exact match)

**Observed:** Context only: an activity-specific inventory, not a verified standalone discovery catalogue.

**Proposal:** Reuses item cards and rarity cues so a player can scan collected versus undiscovered objects. This catalogue layout is an independent proposal.


### 15. Leaderboards

[Alex Crafted · May 2017 · ~3:59](https://www.youtube.com/watch?v=-EhHBWCaWuY&t=239s) (context or missing exact match)

**Observed:** Historical reference is a world-mounted global leaderboard. It does not show a separate tabbed overlay or establish server-browser appearance.

**Proposal:** The overlay organizes local mock rankings and other community destinations without asserting historical equivalence. A world-mounted board is an option for a later pass.


### 16. Settings and notifications

[Natalie Clabo · March 2019 · 4:43 chapter](https://www.youtube.com/watch?v=Zhwy7BFT_rk&t=283s)

**Observed:** The compact centered panel keeps the playfield visible and groups animation, inventory, and other controls.

**Proposal:** Keeps settings secondary, restrained and closeable. Accessibility and mock notification behavior are project decisions, not claims about the old feature set.


### 17. Secondary navigation

[September 2019 · untimed gameplay still](https://www.youtube.com/watch?v=FP0hHRp0reM) (context or missing exact match)

**Observed:** Context only: a separate historical top Shop entry shows auxiliary destinations can sit outside the dock. No matching More panel verified.

**Proposal:** Keeps Profiles, Catalogue, ranking and settings out of the eight-button desktop dock. Mobile retains six buttons and access to additional routes.
