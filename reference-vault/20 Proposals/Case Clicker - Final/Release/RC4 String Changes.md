# RC4 String Changes — Final v1.8

Baseline: `v1.7.5` (`eec4436b1987054470b62c41ca5216d0c7c1f33d79b2f2c548db28edd7f83873`)
Result: `v1.8` (`02e916e890d0e9c368d2d93da70b22f3063a48dc37c37cfec949a732896c3dfd`)
Diff: [v1.7.5-to-v1.8-RC4.diff](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/v1.7.5-to-v1.8-RC4.diff)
Builder: [build_rc4_v18.py](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/build_rc4_v18.py)

## Player-Facing Changes

| Location | Old Text / Behavior | New Text / Action | Reason |
|---|---|---|---|
| `TicketDeckV4` `notes[1]` (Cases) | `"Demo only."` | `"Open cases to collect accessories."` | Remove developer label |
| `TicketDeckV4` `notes[2]` (Inventory) | `"Items earned in this play session. Inventory resets when you leave."` | `"View, lock, equip, or sell your collected items."` | Remove session/dev phrasing |
| `TicketDeckV4` `notes[3]` (Trade) | `"Trading is not connected. No requests or offers are available."` | `"Trading is not available yet."` (+ button hidden) | Deferred for launch |
| `TicketDeckV4` `notes[4]` (Shop) | `"The Shop is unavailable. Purchases and code redemption are not connected."` | `"Browse passes and shop items."` | Clean accurate nav note |
| `TicketDeckV4` `notes[5]` (Market) | `"Marketplace is not connected. No listings or sales are available."` | `"Marketplace is not available yet."` (+ button hidden) | Deferred for launch |
| `TicketDeckV4` `notes[6]` (Rebirth) | `"Local Rebirth preview."` | `"Reset progress to earn Tix and permanent upgrades."` | Remove preview/dev label |
| `TicketDeckV4` `notes[7]` (Upgrades) | `"See where progression will live. This preview does not change click power."` | `"Upgrade click power, luck, speed, and Multi-Open."` | Accurate live behavior |
| `TicketDeckV4` `trayK` | `"TICKET DECK  /  PREVIEW"` | `"CASE CLICKER"` | Remove prototype label |
| `TicketDeckV4` Dock nav (Trade `4`, Market `6`) | Visible dead tabs in 9-button dock (`4+5`) | Hidden (`Visible=false`, `Selectable=false`, `Active=false`), guarded in `change(i)`, gamepad focus re-chained, layout reflowed to 7 buttons (`1×7` desktop/wide, `3+4` portrait/compact) | Deferred features hidden cleanly per Visual Contract |
| `TicketDeckV4` `Cases` drawer balance | `"(Session) "..compact(balance)` | `compact(balance).." Case-Bux"` | Remove `(Session)` prefix |
| `TicketDeckV4` `Cases` wallet scope | `"Session wallet"` | `"Wallet"` | Remove session jargon |
| `TicketDeckV4` `Cases` quantity error | `"Quantity exceeds the session limit."` | `"Quantity exceeds your Multi-Open limit."` | Accurate game language |
| `TicketDeckV4` `Cases` kept/equipped note | `"In your session inventory"` | `"Added to Inventory"` | Remove session jargon |
| `TicketDeckV4` `Inventory` mobile sort label | `"RAP"` | `"Value"` | Matches desktop `"Stack value"` |
| `TicketDeckV4` Shop `Model.passes` | `"Proposed ..."` / `"Archived idea..."` / `"Ownership checks are not connected..."` / R$ prices `1499, 499, 249` | `price=0`; clean descriptions; `unobtainables` & `double` marked `offSale=true` (`"Off sale. Not currently available."`) | No fake prices or unbuilt pass claims |
| `TicketDeckV4` Shop `Model.boosts` | `"Archive design for a 15/30-minute boost..."` / R$ prices `15, 25` | `price=0`, `offSale=true`, `"Off sale. Not currently available."` | Policy/RC4: boosts off sale |
| `TicketDeckV4` Shop `Model.packs` | `"Archived pack concept..."` | `offSale=true`, `"Off sale. Case-Bux can only be earned in-game."` | Policy/RC4: packs off sale |
| `TicketDeckV4` Shop `summaries` | `"... concept"` | `"Off sale"` / `"Not available yet"` / `"Requires VIP · Not available"` | Remove concept labels |
| `TicketDeckV4` Shop `pick(item)` (`tag`) | Opened fake `"Private sample"` / `"Save sample"` nameplate editor | Opens standard `preview` card (`"Not available yet"`) | Remove fake sample save flow |
| `TicketDeckV4` Shop `header` mode | `"Concepts only · Not for sale"` | `"Not available yet"` | Accurate state |
| `TicketDeckV4` Shop `amount()` | `"Proposed <price> R$"` + `"Preview tag"` / `"View concept"` | `"Off sale"` or `"Not available yet"` + `"Details"` | No unlaunched Robux prices |
| `TicketDeckV4` Shop `flagship` caption | `"Requires its gamepass. Ownership checks not connected."` / `"Gamepass required. Unavailable."` | `"Instantly reveal case rewards · Not available yet"` / `"Not available yet"` | Accurate state |
| `TicketDeckV4` Shop `tile`/`strip` pack benefit | `"Case-Bux concept"` | `"Off sale"` | Remove concept label |
| `TicketDeckV4` Shop `catalog` note | `"Design prices only · Not for sale"` | `"Passes are not available yet"` / `"Off sale"` | Accurate state |
| `TicketDeckV4` Shop `boosts` header/note | `"2× Luck concepts"` / `"Boosts unavailable · Not for sale"` / `"Artwork and design prices only. No boost or timer."` | `"2× Luck"` / `"Off sale · Not available"` / `"Luck boosts are off sale."` | Remove concept/design price copy |
| `TicketDeckV4` Shop `preview()` | `"Proposed <price> R$ · Not for sale"` / `"Design reference only..."` | `"Off sale"` or `"Not available yet"` / `"Off sale. Not available for purchase."` or `"Not available for purchase yet."` | No fake R$ prices |
| `TicketDeckV4` Shop `codes()` | `"Unavailable in this local build"` / `"No code is accepted..."` | `"Not available"` / `"Code redemption is not available yet."` | Remove local build wording |
| `TicketDeckV4` Shop `Availability` attr | `"Concept previews only"` | `"Not available yet"` | Accurate attribute |
| `TicketDeckV4` Upgrades art warning/assert | `"[U1] Local artwork unavailable: "` / `"U1 artwork integrity"` | `"Upgrade artwork unavailable: "` / `"Upgrade artwork integrity"` | Remove `[U1]` ID |
| `TicketDeckV4` Upgrades header/info | `"This session"` / `"Uses this session’s Case-Bux and Tix"` | `"Case-Bux & Tix"` / `"Uses your Case-Bux and Tix"` | Remove session wording |
| `TicketDeckV4` Upgrades Trading Slots | `"Not connected"` | `"Coming soon"` | Deferred feature wording |
| `TicketDeckV4` Settings Skip toast & desc | `"Gamepass ownership is unavailable in this build."` / `"Gamepass ownership cannot be checked in this build."` | `"Skip Animation pass is not available yet."` / `"Requires the Skip Animation pass (not available yet)."` | Remove build wording |
| `TicketDeckV4` Settings Trade/Auto-Sell/Radios | `"... is not connected in this build."` | `"... is not available yet."` | Consistent unavailable state |
| `TicketDeckV4` Settings Overhead Value | `"See your session item value next to your name."` | `"Show your inventory value next to your name."` | Remove session wording |
| `TicketDeckV4` Settings Audio buttons/toast | `"Test sound effect"` / `"Test ambience"` / `"Playing a local test sound."` | `"Play sound effect"` / `"Play ambience"` / `"Playing sound preview."` | Remove test/local wording |
| `CCLiveCatalogueL9` `priceRows()` | `"Saved RAP: ..."` / `"Saved RAP unavailable"` | `"Roblox RAP (snapshot YYYY-MM-DD): ..."` (compact: `"RAP (YYYY-MM-DD): ..."`) / `"Roblox RAP: —"` | Dated snapshot distinct from live RAP; no invented values |
| `CCLiveCatalogueL9` `HIST-055` | `"Fake Chestnut Perfection Genome [partial read]"` | `"Fake Chestnut Perfection Genome"` | Remove internal `[partial read]` tag |
| `CCLiveCatalogueL9` wear error | `"Local character wear service unavailable."` | `"Character preview wear unavailable."` | Remove local wording |
| `CCLiveCatalogueL9` card wear label | `"Wear in this playtest"` | `"Try on"` | Remove playtest wording |
| `CCLiveCatalogueL9` live RAP note | `"Live Roblox RAP is not connected"` | `"Live Roblox RAP is not available"` | Consistent wording |
| `CCLiveCatalogueL9` purchase note | `"Roblox reference only · No purchase in this playtest"` | `"Roblox reference only · Not sold in-game"` | Remove playtest wording |
| `CCLiveCatalogueL9` detail wear label | `"Wear in this playtest · exact verification required"` | `"Try on preview · verification required"` | Remove playtest wording |
| `CCLiveCatalogueL9` empty archive state | `"No saved matches. Local Index is a snapshot, not the full catalogue."` | `"No matches found in saved snapshot."` | Concise accurate empty state |

## Static XML GUI Text Properties Audit

- Scanned all 80 non-empty static `Text`/`PlaceholderText`/`Tooltip`/`ActionText`/`ObjectText` properties in `Final v1.7.5 - verified before RC4.rbxlx`.
- **0 Case Clicker UI hits** (only 4 Build 11 world boat signs: `REEDGLASS • PACKET`).

## Remaining Keyword Grep Audit (`mock|concept|demo|proposed|test|fixture|preview only|QA`, case-insensitive)

| Script | Quoted String Hits | Justification |
|---|---|---|
| `TicketDeckV4` | 28 | All internal Instance/Attribute names (`"MockPrice"`, `"MockBalance"`, `"MockPicker*"`, `"MockOpeningCost"`, `"MockOutcome"`, `"MockCatalogueId"`, `"MockUnitValue"`, `"MockQuantity"`, `"MockValue"`, `"MockPayout"`, `"MockDisposition"`, `"UpgradesMockOnly"`, `"RebirthMockOnly"`). Never rendered as player text. Plus 87 hits in comments, identifiers, or base64 blobs. |
| `CCLiveCatalogueL9` | 5 | 4× `"Contest prize"` (`test` substring in legitimate item category label), 1× `"Preview only — not owned, not equipped, not a reward"` (allowed real 3D accessory preview disclaimer). |
| `ReplicatedStorage/Shared/Protocol.luau` | 0 | All `Protocol.Messages` already clean player-facing text. |
