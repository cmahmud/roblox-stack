# Marketplace M1 — Design and mock rules

Independent local development branch based on exact final A3 SHA-256 `66b5705585078bd6eb8ea822466eefe1cbdd500d625b891f16f2f4598536a80b`. Original A3, older builds, and pre-edit AGENTS.md are preserved, with separate byte-verified backups for M1 and A4.

## Direct Case Clicker reference

- Video 6, 01:46: five wide and colorful item columns with art/name/price, darker translucent surface over the world. Retain the thumbnail hierarchy, not the full dark panel.
- Video 7, 05:48/05:50: centered MARKET, white angular paper, one purple Red Cola Hat tile showing 5,000,000,000 and ×1. The single tile stays compact. Video 8, 01:30 confirms the panel shell persists with no listings.
- Video 7, 10:27.5–10:34.5: ADD TO MARKET opens a small centered listing sheet on top of Backpack with distinct Sell For and Amount inputs. At 10:41 the displayed inputs are 2,500,000,000 and two units; at 10:42.5 the game reports Added item, and at 10:43–10:43.5 the Market displays the same unit price with ×2. No historical fee, escrow, buy or cancellation behavior was established.
- Video 9, ~05:07: an overgrown mesh clips and competes with text. Use this as a regression reference, not a model to copy.
- See [[Owner Screenshot Collection/07_Marketplace/7 - 05-48 - Market with a listing]] in the Historical Case Clicker local atlas and its marketplace contact sheet.

## Prototype boundaries

Use Ticket Deck and Inventory I4 component patterns: compact faceted white/translucent window, restrained pastel rarities, bounded accessory art, typography-first seller/quantity and price lanes, few high-value controls. Recent and lowest are two views of the same mock offers, not independent prices. Distinguish asking prices from price-history samples and mock RAP/supply. Keep exact values available in the item/confirmation view and retain normal number formatting. No Figma edits or generated artwork are required merely to reproduce an existing native component.

M1 is local mock Case-Bux only. Clearly label all offers, usernames, supply, history and valuations as mock. No service, genuine Roblox resale, transferable Roblox asset, cashout, Robux, ownership, MarketplaceService transaction, network market feed, persistent storage or Trading. Keep official A3/A4 reference IDs outside M1 mock offers or playable inventory. Use existing approved originals; no new substitutes.

Use a clearly itemized mock gross, 1% fee and net seller proceeds. State whole-unit rounding as a prototype assumption; do not reinterpret it as approved economy policy. Lock protection is a hard rejection. Extreme underpricing requires a deliberate second confirmation and clear cancel path. Verify quotes immediately before mutation; reject missing stock, stale offers, invalid counts/prices, unsafe totals, insufficient balance and duplicates.

Studio launch gate: one graphical operator, local detached copies only. Test item search, sorting/filtering, empty and populated views, price chart, affordability, purchase, fee split, lock, underprice warning, listing, cancel, history, old quote replay, and mobile layouts/scales. Headless cannot verify native rendering, input or audio. Record exact build and coverage separately.

## Verified build and independent model checks

Exact final test place SHA-256 `5224f1f2a2f273a3d2ec194db8c64558189c3d969b2873fb7d100aff339be8d9`; ZIP `cf625905b4e00aa22209fd48442808eb3f3a88b9df0ef6fffef48a2487c1649a`. All 45 scripts compiled. Only the Ticket Deck client source differs from the A3 backup, with narrowly scoped hooks and an appended Market model/view; unrelated legacy mechanics were preserved byte-for-byte in the extracted diff. M1 is restricted to unpublished Studio test sessions, not user accounts or persistent storage.

The identical transaction model embedded in v4 passed **12,632** checks across two pinned rbx-headless runs and four known broken controls (lack of secondary consent, wrong rounding, missing live lock hook, and paying gross instead of net). Whole-unit fee is floor(gross / 100); for example, 298 gross − 2 fee = 296 net, and no seller payout happens until invoking the explicitly simulated buyer settlement. Tests checked budget/quantity, overflow, canonical IDs, a new I4 lock introduced after quote, stale and duplicated confirms, and returning reserved mock units. Starter demo locks remain conservative; I4 can add protection, but does not change mock Market wallet/held stock. Offline tests do not prove rendering, keyboard insets, frame rate or audio.

V4 directly reuses Inventory I4's animated rarity backgrounds, with visible-tile-only updates and Reduced Motion. UI work used Impeccable Distill/Audit, targeted LihFolk responsive/numeric patterns and Virality UI Packs for filter/nav comparisons. No Figma write, new artwork, external services or paid quota were needed. [Historical sequence sheet](Historical%20References/M1%20-%20Historical%20seller%20and%20market%20sequence.jpg) is private reference only.

## Studio v4 regression and narrow v5 fix

V4 desktop Studio verified Harbor Cap RAP 35, six offered, 29 minimum, 7-day chart, an explicit one-copy mock buy at 29, and a two-copy listing at 100 each. Simulated settlement reconciled 200 gross, 2 fee and +198 net. Locked Ember Crown could not list, a below-half-RAP quote required acknowledgment, and the checked cancellation returned mock stock. Phone landscape Lowest/Common displayed 20, 29, 37 in order; phone portrait verified its Harbor purchase in History and reopened Marketplace at 115% scale. Native emulation is not a physical touch/keyboard test.

The phone exposed clipping of the wallet unit label. An unrelated earlier Aurora purchase was present after exploratory focus adjustments; its UI input source was not established, so it was excluded from verified cases. Source audit found no seeded history or alternate buy route. V5 shortens/fits the wallet label on narrow layouts and keeps Confirm visibly inactive for 400 ms after displaying a quote (Back is always live; stale quote identity is rejected). The model and its existing evidence carry forward unchanged. All 45 scripts compile. Final v5 place SHA-256 `d74d82606deda1745d5eb8316432eb929eabeb54e54b60f2099602f535b9a966`; ZIP `4c757dae115282e0f9e1fab06a90974a3f805b548155120407554fa86ea12f48`. V4 is retained as diagnostic evidence only. V5 Studio verification and clips are recorded separately.


## Later first-party historical corroboration

[Sam Huckaby’s original Case Clicker update log](https://devforum.roblox.com/t/case-clicker-update-log/1142211) records that the March 26, 2021 Market showed sellers in the player’s server alongside total copies and average market value, and supported rarity search. April 1 added a separate Base Price. The July 16 entry describes a fee for quick selling, not a Marketplace commission. This is later context, not evidence of the 2017–2020 backend or a reason to change M1’s 1% mock fee. Video 7 remains the primary visual reference. In production planning, keep catalogue-wide search, the scope of the listing feed, listed units, and total copies distinct.
