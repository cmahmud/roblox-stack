# Case Clicker Final — Release-Readiness Audit (RC Audit)

- **Canonical file:** `~/ROBLOX/Project Knowledge/20 Proposals/Case Clicker - Final/Studio Test Build/Case Clicker - Final.rbxlx`
- **SHA-256 (verified start & end):** `666962564f0889c56f27197c40f857e65087d152809a2262c85491554b7ff4ed` (Final v1.4)
- **Extraction scratch:** `/private/tmp/cc-release-audit/scripts/` (65 scripts extracted via `xml.etree.ElementTree`, manifest at `_manifest.json`)
- **Mode:** Read-only audit. No place file, script, Studio session, or Open Cloud resource was modified.
- **Note on line refs:** Line numbers below refer to the extracted Luau source files under `/private/tmp/cc-release-audit/scripts/` (exact `ProtectedString` `Source` contents from the canonical `.rbxlx`).

> **Critical Release Blocker:** All three core Case Clicker scripts immediately `return` outside Studio or when `game.PlaceId ~= 0`:
> - `01_CCLiveCatalogueL9.client.luau:2` — `if not RunService:IsStudio() or game.PlaceId~=0 then return end`
> - `11_TicketDeckV4.client.luau:8` — `if not RS:IsStudio() or game.PlaceId~=0 then return end`
> - `59_Catalogue_Owned_Wear_A6.server.luau:3` — `if not RunService:IsStudio() or game.PlaceId~=0 then return end`
>
> As currently built, the game **will not boot at all** in a published Roblox experience.

---

## 1. Script Map & Remotes

**Total serialized scripts:** 65 (0 disabled).
- **Client `LocalScript`:** 26 (2 Case Clicker UI/catalogue scripts + 24 Build 11 world scripts)
- **Server `Script`:** 7 (1 A6 Studio-only wear handler + 6 Build 11 world scripts)
- **`ModuleScript`:** 32 (all nested under `TicketDeckV4` or `CCLiveCatalogueL9`)

### Core Case Clicker Scripts (34)

| Extracted File | Class | DataModel Path | Lines | Runs On | Purpose |
|---|---|---|---|---|---|
| `01_CCLiveCatalogueL9.client.luau` | LocalScript | `StarterPlayer/StarterPlayerScripts/CCLiveCatalogueL9` | 1486 | Client (Studio `PlaceId==0` only) | L9 live/archived Roblox catalogue browser, thumbnails, on-demand R6/R15 3D preview, A6 wear trigger |
| `02_L7CatalogueData01.luau` .. `09_L7CatalogueData08.luau` | ModuleScript | `.../CCLiveCatalogueL9/L7CatalogueData01..08` | 323 ea | Client (required by L9) | 2,692-entry reference catalogue shards (255+ per shard) |
| `10_L7CatalogueData09.luau` | ModuleScript | `.../CCLiveCatalogueL9/L7CatalogueData09` | 135 | Client (required by L9) | Final shard of the 2,692-entry reference catalogue |
| `11_TicketDeckV4.client.luau` | LocalScript | `StarterPlayer/StarterPlayerScripts/TicketDeckV4` | 11043 | Client (Studio `PlaceId==0` only) | Entire playable game: HUD, wallet, Q3 clicker, Cases, reel/motion/audio, Inventory, earned Swordpack equip, Shop S2, Upgrades, Rebirth R1, Settings S1, Q3QA |
| `12_CCOfficialCopyData01.luau` .. `18_CCOfficialCopyData07.luau` | ModuleScript | `.../TicketDeckV4/CCOfficialCopyData01..07` | 257 ea | Client | Reward pool shards (255 rows each) |
| `19_CCOfficialCopyData08.luau` | ModuleScript | `.../TicketDeckV4/CCOfficialCopyData08` | 166 | Client | Final reward pool shard (164 rows; total **1,949** reward rows) |
| `20_CCOfficialCopyCaseConfig.luau` | ModuleScript | `.../TicketDeckV4/CCOfficialCopyCaseConfig` | 1 | Client | 7 case definitions: prices, rarity % weights, ticket counts, total tickets (`7,756,200`) |
| `21_IndustrialMesh1.luau` .. `27_IndustrialMesh7.luau` | ModuleScript | `.../TicketDeckV4/IndustrialMesh1..7` | 1 ea | Client | Embedded authored case/prop mesh data |
| `28_IndustrialIcon1.luau` .. `34_IndustrialIcon7.luau` | ModuleScript | `.../TicketDeckV4/IndustrialIcon1..7` | 1 ea | Client | Embedded authored case/item icon data |
| `59_Catalogue_Owned_Wear_A6.server.luau` | Script | `ServerScriptService/Catalogue Owned Wear A6` | 162 | Server (Studio `PlaceId==0` only) | A6 session-only try-on/restore for **two** vetted IDs (`10476359` Paper Hat, `11884330` Nerd Glasses) |

### Build 11 World Scripts (31)

| Range | Class | Lines | Runs On | Purpose |
|---|---|---|---|---|
| `35_CCWorld04Mill` .. `58_Village10Client` (24 scripts) | LocalScript | 38–697 | Client | Local scenery/weather/audio/fauna/dragon/season/village visuals (`CCWorld04Mill`, `CC05WorldMotion`, `TwilightAmbient`, `BluecapCurrent`, `WildlightWeather`, `ReedglassAquatic`, `WildwoodFauna`, `WildlightSoundscape`, `WildlightPartnerAudio`, `CC07Dragons`, `CC08Seasons`, `CC08SoundingCaves`, `CC08Lanternfold`, `CC08TempleClient`, `CC08Elders`, `CC09Climate`, `CC09Settlements`, `CC09Flyway`, `CC10Earthsong`, `CC10Brood`, `CC10 Living`, `CC10StoneAir`, `CC10Deepways`, `Village10Client`) |
| `60_Goatherd`, `61_WildlightEpoch`, `62_CC08TempleServer`, `63_Transit08`, `64_Cistern10`, `65_Village10Server` (6 scripts) | Script | 7–221 | Server | Anchored world actors, shared epoch, cooperative temple/cistern/village mechanisms, server-owned transit carriers |

### Remotes & Bindables

- **Serialized in `.rbxlx`:** 0 `RemoteEvent`, 0 `RemoteFunction`, 0 `UnreliableRemoteEvent`, 0 `BindableEvent`, 0 `BindableFunction`.
- **Dynamically created at runtime:**
  1. `RemoteEvent` `"CCCatalogueOwnedWearA6"` created by `59_Catalogue_Owned_Wear_A6.server.luau:28-29`, listened to on server at `:134` and client at `01_CCLiveCatalogueL9.client.luau:968` / fired at `:1004`. Studio-only (`PlaceId == 0`).
  2. `BindableFunction` `"Q3QA"` created by `11_TicketDeckV4.client.luau:11025-11039` under `script.Parent` (or `PlayerGui`) for `mode`, `jump`, `dump`, `state` QA actions. Studio-only.

---

## 2. Authority Map (Client vs. Server)

**Every single gameplay, economy, inventory, upgrade, rebirth, and shop state is 100% client-authoritative** inside `11_TicketDeckV4.client.luau`. There is no server-side economy, inventory, or progression script.

| Domain | Decided Today | Primary File:Line Refs | Release Status |
|---|---|---|---|
| **Wallet (Case-Bux & Tix)** | **Client** (local upvalues `balance`, `tickets` + `ScreenGui` attributes) | `11_TicketDeckV4.client.luau:48-50`, `:956-965`, `:4179` | **FLAG — Client-authoritative** |
| **Case opening cost / debit** | **Client** (`Qty.quote`, `setCaseBux(remaining)`) | `11_TicketDeckV4.client.luau:3488-3515`, `:4165-4179` | **FLAG — Client-authoritative** |
| **Case roll / RNG & luck tilt** | **Client** (`Stack.roll` with client `Random.new()`, `luckTiltWeights`) | `11_TicketDeckV4.client.luau:668-689`, `:3461-3481`, `:4166-4167` | **FLAG — Client-authoritative** |
| **Reward grant** | **Client** (`inventory:grantCopy(...)`) | `11_TicketDeckV4.client.luau:4169` | **FLAG — Client-authoritative** |
| **Selling & payout** | **Client** (`InventoryModel` quote/sell, local balance credit) | `11_TicketDeckV4.client.luau:1798-1858`, `:4476`, `:4867` | **FLAG — Client-authoritative** |
| **Inventory (stacks, sort/filter)** | **Client** (`InventoryModel`, starts empty in memory) | `11_TicketDeckV4.client.luau:1651-1701` | **FLAG — Client-authoritative** |
| **Lock / Unlock** | **Client** (`InventoryModel` row flags) | `11_TicketDeckV4.client.luau:1650`, `:1857-1918` | **FLAG — Client-authoritative** |
| **Equip (earned Swordpack `19398258`)** | **Client** (attaches local `CCLocalEarnedSwordpack` part directly to `lp.Character.Torso` — comment line 5131 says *"Only this client receives the visual; no RemoteEvent"*) | `11_TicketDeckV4.client.luau:5027-5131`, `:5188-5195` | **FLAG — Client-only visual, un-replicated** |
| **Wear / Restore (Paper Hat & Nerd Glasses)** | **Server** (Studio-only A6 allowlist via `CCCatalogueOwnedWearA6`) | `59_Catalogue_Owned_Wear_A6.server.luau:8-11`, `:65-138` | Server-authoritative (Studio-only, 2 IDs) |
| **Upgrades (Click, Luck, Speed, Slots, Multi-Open)** | **Client** (`Model:quote`, `Model:buy`, `Model:resetStandard`) | `11_TicketDeckV4.client.luau:8827-8906` | **FLAG — Client-authoritative** |
| **Rebirth / Tix & fractional remainder** | **Client** (`rebirth.arith.quote`, `inventory:rebirthReset`, `rebirth.count`, `rebirth.fraction`) | `11_TicketDeckV4.client.luau:393-520`, `:1919-1945`, `:9479-9518` | **FLAG — Client-authoritative** |
| **Click income & Q3 boost charges** | **Client** (`q3TapOutcome`, `q3BonusForRank`, `q3RecordOpening`) | `11_TicketDeckV4.client.luau:614-655`, `:717-795`, `:4181-4190` | **FLAG — Client-authoritative** |
| **Entitlements / Gamepasses** | **Client hardcoded `false`** (`skipOwned=false`, no `MarketplaceService` ownership checks) | `11_TicketDeckV4.client.luau:285`, `:315`, `:381`, `:10978` | **FLAG — No server verification** |
| **Settings (UI, Audio, FX, Confirm)** | **Client** (session-only `Settings` model; no persistence) | `11_TicketDeckV4.client.luau:200-345`, `:10980-10981` | Acceptable as client-side pref once persisted per player |

---

## 3. Persistence

- **Existing persistence code:** **None.** Zero occurrences of `DataStoreService`, `ProfileStore`, `ProfileService`, `MemoryStoreService`, `MessagingService`, `OrderedDataStore`, `GetAsync`, `SetAsync`, `UpdateAsync`, or `RemoveAsync` across all 65 scripts. (The only grep hit for `datastore` is a comment in `49_CC08Elders.client.luau:656`.)
- **State that will need server-side persistence for release:**
  1. Wallet: `balance` (Case-Bux, exact integer/string for large values), `tickets` (whole Tix), `rebirth.fraction` (integer billionths `0..999,999,999`).
  2. Progression: `rebirth.count`, upgrade levels (`click`, `luck`, `speed`, `slots`, permanent `multi`).
  3. Q3 click-boost state: `qualified`, `discoveries` set (or count/IDs), `rarities` set, `charges` (`0..88`).
  4. Inventory: stacks keyed by stable item ID (`id`, `quantity`, `unitValue`/derived, `locked`, `equipped`).
  5. Equipped cosmetic(s): verified asset ID(s) currently worn.
  6. Settings / preferences: `skipAnimation`, `saleConfirm`, `tradeRequests`, `uiScale`, `hudTransparency`, `overheadRap`, `walletPosition`, volume sliders (`masterVolume`, `ambienceVolume`, `uiVolume`, `radiosVolume`), `graphicsPreset`, `shadows`, `particles`, `environmentEffects`, `reducedMotion`.
  7. Server-verified receipts / Custom Tag config (if enabled): processed `PurchaseId` ledger for any Developer Products, saved Custom Tag text/color/mode (gated by VIP + TextService filtering).
  8. Schema version + session lock / optimistic update guard (`UpdateAsync`).

---

## 4. Player-Facing Text Audit

Items found across `11_TicketDeckV4.client.luau` and `01_CCLiveCatalogueL9.client.luau` containing `mock`, `demo`, `concept`, `preview`, `QA`, `archived`/`archive`, `proposed`, `not connected`, `unavailable`, `sample`, `session`, `resets when you leave`, `RAP`, `redeem`, `Studio`, `playtest`, `local build`, etc.

Actions: **Remove** (strip completely), **Reword** (exact proposed text), **Hide** (hide feature/tab until live), **Keep** (legitimate live accessory preview or technical fallback).

### Top-level Nav, HUD, and Core Notes (`11_TicketDeckV4.client.luau`)

| File:Line | Surface | Current Text | Action | Proposed Text / Notes |
|---|---|---|---|---|
| `11_TicketDeckV4.client.luau:32` | Nav note | `"Demo only."` | Remove | Remove entirely once live. |
| `11_TicketDeckV4.client.luau:33` | Inventory note | `"Items earned in this play session. Inventory resets when you leave."` | Reword | `"Your inventory saves automatically."` (only after DataStore lands) |
| `11_TicketDeckV4.client.luau:34` | Trade note | `"Trading is not connected. No requests or offers are available."` | Hide / Reword | Hide Trade tab or show `"Trading — Coming soon."` |
| `11_TicketDeckV4.client.luau:35` | Shop note | `"The Shop is unavailable. Purchases and code redemption are not connected."` | Remove / Reword | Replace once Shop passes are wired. |
| `11_TicketDeckV4.client.luau:36` | Market note | `"Marketplace is not connected. No listings or sales are available."` | Hide / Reword | Hide Market tab or show `"Marketplace — Coming soon."` |
| `11_TicketDeckV4.client.luau:37` | Rebirth note | `"Local Rebirth preview."` | Reword | `"Reset progress to earn Tix and permanent upgrades."` |
| `11_TicketDeckV4.client.luau:38` | Upgrades note | `"See where progression will live. This preview does not change click power."` | Reword | `"Upgrade your click power, luck, speed, and Multi-Open."` |
| `11_TicketDeckV4.client.luau:559` | Top HUD header | `"TICKET DECK  /  PREVIEW"` | Reword | `"CASE CLICKER"` (or remove subtitle) |
| `11_TicketDeckV4.client.luau:921,948` | QA bar button | `"QA: Q3"` / `"QA: BASE"` | Remove | Strip QA bar before release. |
| `11_TicketDeckV4.client.luau:927` | QA bar button | `"QA: JUMP"` | Remove | Strip QA bar before release. |
| `11_TicketDeckV4.client.luau:3883` | Cases title prefix | `"(Session) "` | Remove | Drop prefix in release build. |
| `11_TicketDeckV4.client.luau:3908` | Cases wallet label | `"Session wallet"` | Reword | `"Wallet"` |
| `11_TicketDeckV4.client.luau:4103` | Quantity picker | `"Quantity exceeds the session limit."` | Reword | `"Quantity exceeds your Multi-Open limit."` |
| `11_TicketDeckV4.client.luau:4612` | Reward status | `"In your session inventory"` | Reword | `"Added to Inventory"` |
| `11_TicketDeckV4.client.luau:4980` | Catalogue gate | `"Catalogue is available only in the local Studio playtest."` | Remove / Reword | Gate removed once live catalogue is supported. |
| `11_TicketDeckV4.client.luau:1465,1739,5256,5283,6284` | Inventory/Case columns & sort | `"RAP"` | Reword | `"Value"` (or `"Stack Value"` for desktop sort; matches Final Feature Inventory note that desktop RAP sort actually sorts by Stack Value, not live Roblox RAP). |
| `11_TicketDeckV4.client.luau:2612,2614,3863,4104,4349,4508` | 3D/Case UI | `"Preparing 3D preview…"`, `"Authored preview loading"`, `"Preview"` | Keep | Actual 3D item/accessory preview. |
| `11_TicketDeckV4.client.luau:1518-1545` | A1 archive refs | `"Official preview sample"`, `"A1 archive"` | Remove / Internal only | Keep out of player-facing rows. |

### Shop S2 (`11_TicketDeckV4.client.luau`)

| File:Line | Surface | Current Text | Action | Proposed Text / Notes |
|---|---|---|---|---|
| `11_TicketDeckV4.client.luau:7123,8684` | Shop tab | `"Redeem Codes"` | Hide | Hide tab until server-backed code redemption exists. |
| `11_TicketDeckV4.client.luau:7126` | Skip description | `"Requires its gamepass. Ownership checks are not connected, so Skip cannot be enabled here."` | Reword | `"Instantly reveal case rewards without waiting for the reel."` (gate Buy/Owned state via real pass check) |
| `11_TicketDeckV4.client.luau:7128` | Unobtainables desc | `"Archived idea for a special reward class. It does not add items to any case or make any item obtainable."` | Hide | Hide until owner completes policy check & implements pool. |
| `11_TicketDeckV4.client.luau:7130` | VIP description | `"Proposed VIP tag, lounge, R15 and animation packs. None are granted here."` | Reword / Hide | Hide until perks exist; then list only implemented perks. |
| `11_TicketDeckV4.client.luau:7132` | Double Case-Bux desc | `"Proposed double credit from clicks. This does not change actual Case-Bux earnings."` | Hide | **Per AGENTS.md Q3 policy:** no Robux path into Case-Bux. Confirm with owner before including or hiding. |
| `11_TicketDeckV4.client.luau:7134` | Radio description | `"Proposed radio with selectable stations. Audio selection and playback are not connected."` | Hide | Hide until station audio & server gating exist. |
| `11_TicketDeckV4.client.luau:7136` | Custom Tag desc | `"Designed to require VIP. Try text, color and motion only on the private sample."` | Hide / Reword | Hide until VIP & `TextService` filtered nameplate exist. |
| `11_TicketDeckV4.client.luau:7140,7142` | Boosts desc | `"Archive design for a 15/30-minute boost. No boost, timer or game effect is active."` | Hide | Hide Boosts tab (no Robux path into luck per Q3 policy). |
| `11_TicketDeckV4.client.luau:7157` | Case-Bux packs desc | `"Archived pack concept. There is no pack purchase or Case-Bux grant in this build."` | Hide | Hide Case-Bux tab (no Robux path into Case-Bux per Q3 policy). |
| `11_TicketDeckV4.client.luau:7704-7705` | Pass card subtitles | `"Rare reward concept"`, `"Tag, lounge & R15 concept"`, `"Double click earnings concept"`, `"Radio station concept"`, `"VIP tag concept"` | Hide / Reword | Replace with final perk summaries or hide unbuilt cards. |
| `11_TicketDeckV4.client.luau:8098,8285` | Price prefix | `"Proposed "` | Remove | Show live Roblox Robux price from `GetProductInfoAsync` once pass IDs are wired. |
| `11_TicketDeckV4.client.luau:8099` | Card CTA | `"Preview tag"` / `"View concept"` | Hide / Reword | `"Customize Tag"` (VIP owners) / `"View Pass"`. |
| `11_TicketDeckV4.client.luau:8137` | Skip detail status | `"Requires its gamepass. Ownership checks not connected."` / `"Gamepass required. Unavailable."` | Reword | `"Buy Skip Animation"` / `"Owned"` via real `MarketplaceService` check. |
| `11_TicketDeckV4.client.luau:8159,8173` | Packs badge | `"Case-Bux concept"` | Hide | Hide Case-Bux packs tab. |
| `11_TicketDeckV4.client.luau:8236` | Boosts banner | `"Boosts unavailable · Not for sale"` | Hide | Hide Boosts tab. |
| `11_TicketDeckV4.client.luau:8354,8491,8506-8507,8671` | Custom Tag editor | `"Private sample"`, `"Private sample only. Never changes your nameplate."`, `"Sample saved for this Shop visit."`, `"Save sample"` | Reword / Hide | Hide until VIP + live nameplate persistence exist; then `"Save Tag"`. |
| `11_TicketDeckV4.client.luau:8685` | Redeem Codes | `"Unavailable in this local build"` | Hide | Hide Redeem Codes tab. |
| `11_TicketDeckV4.client.luau:8791` | Shop footer | `"Concept previews only"` | Remove | Remove once live passes are wired. |

### Upgrades, Rebirth, and Settings (`11_TicketDeckV4.client.luau`)

| File:Line | Surface | Current Text | Action | Proposed Text / Notes |
|---|---|---|---|---|
| `11_TicketDeckV4.client.luau:8971` | Upgrade art error | `"[U1] Local artwork unavailable: "` | Reword | `"Artwork unavailable"` (no internal `[U1]` tag). |
| `11_TicketDeckV4.client.luau:9063,9095,9261` | Upgrades wallet note | `"This session"`, `"Uses this session’s Case-Bux and Tix"` | Reword | `"Uses your Case-Bux and Tix"` |
| `11_TicketDeckV4.client.luau:9122` | Trading Slots card | `"Not connected"` | Hide / Reword | `"Coming soon"` (or hide until Trading ships). |
| `11_TicketDeckV4.client.luau:9638` | Sound debug error | `"Unexpected Studio sample rate"` | Remove | Internal log only. |
| `11_TicketDeckV4.client.luau:9846,9873,9880,9934,9944,9945,9949` | Rebirth labels | `"Preview"` | Remove / Reword | Replace with `"Rebirth"` / action-specific labels. |
| `11_TicketDeckV4.client.luau:9988` | Rebirth audio credit | `"Original arrangement of bundled Studio sounds"` | Remove | Dev note — remove from player UI. |
| `11_TicketDeckV4.client.luau:10392-10394,10762` | Settings Auto-Sell modal | `"Turn on Auto-Sell preview?"`, `"Nothing sells in this prototype."`, `"Enable preview"`, `"Auto-Sell preview enabled. No items will sell."` | Hide / Reword | Hide Auto-Sell until real server-side Auto-Sell is implemented. |
| `11_TicketDeckV4.client.luau:10485,10584` | Settings Skip toggle | `"Gamepass ownership is unavailable in this build."`, `"Gamepass ownership cannot be checked in this build."` | Reword | `"Requires the Skip Animation gamepass."` (linked to Shop) |
| `11_TicketDeckV4.client.luau:10586` | Settings Trade | `"Trading is not connected in this build."` | Hide / Reword | Hide or `"Coming soon."` |
| `11_TicketDeckV4.client.luau:10587` | Settings Auto-Sell | `"Automatic sales are not connected in this build."` | Hide | Hide until server Auto-Sell exists. |
| `11_TicketDeckV4.client.luau:10591,10613` | Settings Interface | `"HUD PREVIEW"`, `"Preview immediately. Settings keeps its readable size."` | Reword | `"HUD Scale"` / `"Updates immediately. Settings stays readable."` |
| `11_TicketDeckV4.client.luau:10615` | Settings Overhead | `"See your session item value next to your name."` | Reword | `"Show your total item value next to your name."` |
| `11_TicketDeckV4.client.luau:10621` | Settings Audio | `"Player radios are not connected in this build."` | Hide / Reword | Hide radio slider or `"Coming soon."` |

### Live Catalogue L9 (`01_CCLiveCatalogueL9.client.luau`)

| File:Line | Surface | Current Text | Action | Proposed Text / Notes |
|---|---|---|---|---|
| `01_CCLiveCatalogueL9.client.luau:193,1226,1280,1342,1358` | Catalogue RAP labels | `"Saved RAP: "`, `"Saved RAP unavailable"`, `"Saved RAP is dated, not live or a purchase offer"`, `"Sort: Saved RAP"`, `"Live Roblox RAP is not connected"`, `"RAP withheld · source class conflict"`, `"No verified saved RAP snapshot"` | Keep / Clarify | Accurate & already distinguishes archived snapshot RAP from live RAP. Keep dated disclaimer if catalogue remains player-accessible; never present as live Roblox RAP. |
| `01_CCLiveCatalogueL9.client.luau:322` | Seeded history entry | `"Fake Chestnut Perfection Genome [partial read]"` | Remove | Strip `[partial read]` / questionable historical seed if shown to players. |
| `01_CCLiveCatalogueL9.client.luau:1065,1075,1081,1094,1097,1100` | 3D Preview panel | `"Preview"`, `"PREVIEW "`, `"CLOSE PREVIEW"`, `" · Preview only — not owned, not equipped, not a reward"` | Keep | Actual native 3D accessory preview with honest disclaimer. |
| `01_CCLiveCatalogueL9.client.luau:1179,1360,1362` | Wear / Reference | `"Wear in this playtest"`, `"Roblox reference only · No purchase in this playtest"`, `"Wear in this playtest · exact verification required"` | Reword / Hide | Hide L9 catalogue try-on from release players, or reword `"playtest"` → `"in-game preview"`. |
| `01_CCLiveCatalogueL9.client.luau:1403` | Empty state | `"No saved matches. Local Index is a snapshot, not the full catalogue."` | Reword | `"No matches found."` (if player-facing) |

---

## 5. QA & Test Hooks to Strip Before Release

| File:Line | Hook / Behavior | What It Does | Action |
|---|---|---|---|
| `11_TicketDeckV4.client.luau:916-955` | `Q3QABar`, `Q3QAMode`, `Q3QAJump` | Renders floating `QA: Q3` / `QA: BASE` and `QA: JUMP` buttons on HUD | Remove completely |
| `11_TicketDeckV4.client.luau:10985-11040` | `Q3QA` `BindableFunction` (`mode`, `jump`, `dump`, `state`) + `q3SetMode` + `q3JumpLateSnapshot` | Allows invoking `jump` to set `click=300`, `speed=50`, `qualified=true`, **`balance=10,000,000`** (`:11003`), or toggling Q3 vs baseline mode | Remove completely |
| `11_TicketDeckV4.client.luau:629-655` | `q3ApplyJumpState` & `mode="q3"` toggle | Supports QA jumping & baseline comparison | Remove `q3ApplyJumpState` & mode toggle (lock to approved Q3 rules on server) |
| `11_TicketDeckV4.client.luau:8` | `if not RS:IsStudio() or game.PlaceId~=0 then return end` | Prevents client game from running outside unpublished Studio | Replace with release boot |
| `01_CCLiveCatalogueL9.client.luau:2` | `if not RunService:IsStudio() or game.PlaceId~=0 then return end` | Disables L9 catalogue outside unpublished Studio | Remove or gate intentionally |
| `59_Catalogue_Owned_Wear_A6.server.luau:3` | `if not RunService:IsStudio() or game.PlaceId~=0 then return end` | Disables A6 wear remote outside unpublished Studio | Replace with release server equip service |
| `01_CCLiveCatalogueL9.client.luau:264,381,398,1379` | `historySeeds` | Studio research history annotations | Remove/keep internal |
| `45_CC08Seasons.client.luau:298,331` | `R:IsStudio() and W:GetAttribute("CC08PreviewSeason")` / `CC08PreviewEvent` | Studio-only fast season/event preview overrides | Leave or remove (already gated by `IsStudio()`) |
| `49_CC08Elders.client.luau:316,646` | `Run:IsStudio()` camera aid | Studio-only camera inspection helper | Leave or remove (already gated by `IsStudio()`) |
| `39_WildlightWeather.client.luau:158,177,199`, `42_WildlightSoundscape.client.luau:229`, `50_CC09Climate.client.luau:68,80,117`, `53_CC10Earthsong.client.luau:47`, `54_CC10Brood.client.luau:11` | `IsStudio()` speed/debug branches | Studio preview pacing / metering only | Audit & confirm live pacing is intended |

**Starting state check (clean):**
- `STARTING_CASE_BUX = 10000` (`11_TicketDeckV4.client.luau:48`) — matches required **10,000**.
- `Tix = 0` (`11_TicketDeckV4.client.luau:50`) — matches required **0**.
- Inventory starts empty (`11_TicketDeckV4.client.luau:1654`, no seeded items injected).
- No deterministic `TestRNG` present (`stackRng = Random.new()` at `:3481`).

---

## 6. Shop, Gamepasses, Skip Animation & Audio Pitch Bug

### Current `MarketplaceService` Usage
- **Ownership checks:** **NONE** (`UserOwnsGamePassAsync` count = **0**).
- **Purchase prompts:** **NONE** (`PromptGamePassPurchase` / `PromptProductPurchase` count = **0**).
- **Receipt processing:** **NONE** (`ProcessReceipt` count = **0**).
- **Placeholder pass IDs:** **NONE** (no numeric pass IDs configured anywhere in code).
- **`GetProductInfoAsync` only:** used solely for asset metadata verification at `01_CCLiveCatalogueL9.client.luau:938`, `11_TicketDeckV4.client.luau:5188`, and `59_Catalogue_Owned_Wear_A6.server.luau:69`.

### The Six Planned Gamepasses (`11_TicketDeckV4.client.luau:7124-7137`)

| ID | Name | Proposed Price | Hook Exists Today? | What Is Missing |
|---|---|---|---|---|
| `skip` | Skip Animation | 1,499 R$ | Yes (UI card + `Settings.skipOwned` gate at `:285,315,381,10978`, hardcoded `false`) | Real pass ID, server-side `UserOwnsGamePassAsync` + `PromptGamePassPurchaseFinished`, client sync, **and pitch bug fix below** |
| `unobtainables` | Unobtainables | 499 R$ | UI card only (`:7127-7128`) | Owner policy check, real pass ID, unobtainable reward pool & drop wiring, server check |
| `vip` | VIP | 499 R$ | UI card only (`:7129-7130`) | Real pass ID, server check, VIP tag, lounge access, R15 toggle, animation packs |
| `double` | Double Case-Bux | 249 R$ | UI card only (`:7131-7132`) | **Policy conflict:** `AGENTS.md` Q3 decision forbids Robux path into Case-Bux. Needs explicit owner resolution (keep vs. remove). |
| `radio` | Radio | 249 R$ | UI card only (`:7133-7134`) | Real pass ID, server check, station list, approved audio IDs, playback/mute routing to `radios` bus |
| `tag` | Custom Tag | 249 R$ (`requires="vip"`) | UI card + private HSV/hex/chroma/prism editor (`:7135-7136`, `:8354-8671`) | Real pass ID, server check requiring both `vip` + `tag`, `TextService` filtering, replicated overhead nameplate, persistence |

*Note:* `Model.boosts` (`luck15`/`luck30`, `:7138-7143`) and `Model.packs` (`bux19`..`bux499`, `:7144-7150`) are also displayed as read-only archive cards; both conflict with the Q3 "no Robux path into Case-Bux or luck" rule and should be hidden/removed.

### Skip Animation Instant Path & Audio Pitch Bug
- **Skip Animation / instant flag:** `instant = settings.model:get("skipAnimation")` at `11_TicketDeckV4.client.luau:3451`, `:3594`, `:4965`.
- **Instant reveal call sites:** `instantCue()` called at `:4798`, `:4805`, `:4908`.
- **BUG — `11_TicketDeckV4.client.luau:4203-4206`:**
  ```lua
  local function instantCue()
      -- One short, pooled confirmation; no latch, reel, delayed chord or sound gate.
      soundMotion("instant",({1,1.12,1.25,1.335,1.50,1.665,1.875})[itemIndex],.21)
  end
  ```
  - `itemIndex` is set at `:4171` to `sample.id`, which is the **1-based index into the 1,949-entry `pool`** — **NOT** the rarity index (`1..7`)!
  - The pitch lookup table only has **7 elements**. For any item with `sample.id > 7`, the lookup returns `nil`.
  - That `nil` flows into `Motion.MakeAudio:Play` (`:2933-2935`) → `hit("Bell", pitch, gain*.76)` → `math.clamp(rate, .60, 2.18)` (`:2899`), which **throws a runtime error** whenever Skip Animation reveals an item with pool ID > 7.
  - **Fix:** Index the 7-element pitch table by the item's rarity index (`1..7`), with a safe fallback (e.g. `or 1`).

---

## 7. Equip State

Two separate, narrow paths exist today:

1. **Earned Inventory Equip (`11_TicketDeckV4.client.luau:5025-5220`):**
   - **Eligible IDs:** **Exactly 1** — `19398258` (`Swordpack`, `AssetTypeId == 46` / BackAccessory).
   - **Execution:** **Client-only.** Checks `RS:IsStudio() and game.PlaceId==0` (`:5035`), verifies via `MarketplaceService:GetProductInfoAsync`, creates a local `CCLocalEarnedSwordpack` part parented directly to `lp.Character.Torso` (`:5124-5131`, explicit comment: *"Only this client receives the visual; no RemoteEvent"*). **Other players cannot see it.**
   - **Rig requirement:** **R6 only** (`hum.RigType == Enum.HumanoidRigType.R6` at `:5044`).
2. **A6 Catalogue Try-On (`59_Catalogue_Owned_Wear_A6.server.luau:8-11`):**
   - **Eligible IDs:** **Exactly 2** — `10476359` (`HatAccessory`, `AssetTypeId == 8`, Paper Hat) and `11884330` (`FaceAccessory`, `AssetTypeId == 42`, Nerd Glasses).
   - **Execution:** Server-authoritative via `RemoteEvent` `CCCatalogueOwnedWearA6`, Studio-only (`PlaceId == 0`), mutates `HumanoidDescription` slots directly and restores tracked entries.

**Needed to expand to verified accessories:**
1. Move earned-item ownership verification and equip/unequip to a **server service** (via `RemoteFunction`/`RemoteEvent`) so equipped items replicate to all players and cannot be spoofed.
2. Replace the hardcoded `19398258` check with a **server-side allowlist** keyed by verified asset ID + `AssetTypeId` + `HumanoidDescription` field mapping (Hat, Hair, Face, Neck, Shoulder, Front, Back, Waist), validated per rig (R6 and, if VIP enables it, R15).
3. Keep `GetProductInfoAsync` checks cached with bounded concurrency and clear failure/restore handling; never grant Roblox account ownership.
4. Persist equipped ID(s) in the player's DataStore profile and re-apply cleanly on `CharacterAdded`.

---

## 8. Rules Check vs. Established Rules

| Rule | Established Spec | Current Code (File:Line) | Status |
|---|---|---|---|
| Starting wallet | 10,000 Case-Bux, 0 Tix, empty inventory | `STARTING_CASE_BUX=10000` (`:48`), `Tix=0` (`:50`), empty `InventoryModel` (`:1654`) | **MATCH** |
| Seven cases to Divine with Q3 prices | 2,500 / 5,000 / 17,500 / 50,000 / 125,000 / 250,000 / 1,000,000 (Divine) | `20_CCOfficialCopyCaseConfig.luau:1` = `{2500, 5000, 17500, 50000, 125000, 250000, 1000000}`; `order` (`:2675`) ends with `"Divine"` | **MATCH** |
| Opening time & speed curve | 8.0s − 0.1s/speed level to 3.0s at level 50 | `openingSeconds=8, fastestSeconds=3` (`:2676`), `speed`: `base=80, gain=-1, limit=50` displayed as `n/10` (`:8832-8833, :8856`) | **MATCH** |
| Midpoint deceleration | Decelerates starting at midpoint | `reelDistance` (`:2707-2719`): `midpoint = span*.5`, cruises to `midpoint`, brakes smoothly from `midpoint` to `span` | **MATCH** |
| Multi-Open | Permanent, Tix-only, price×quantity, one roll × copies | `multi`: `currency="Tix", permanent=true, price=10, step=5, base=1, gain=1` (`:8836-8837`); `Stack.roll` draws 1 `id` and attaches `count` (`:3461-3476`); `resetStandard` skips `permanent` (`:8900-8904`) | **MATCH** |
| Rebirth gate & exact Tix | 1B eligible wealth (cash + unlocked RAP), exact fractional Tix conserved, locked excluded | `BILLION=1000000000` (`:400`), exact decimal-string math + integer billionths remainder (`:398-520`), `rebirthReset` retains locked/Tix/permanent upgrades (`:1919-1945`, `:9479-9518`) | **MATCH** |
| Case Luck | 0–100%, tilt 0.013/level, `round(500×1.1416^k)`, resets at Rebirth | `luck`: `price=500, growth=1.1416, limit=100` (`:8830-8831`); `factor = 1 + (0.013 * k)` (`:678`); non-permanent (`:8900`) | **MATCH** |
| Click pay (Q3) | `round(1.93 × (click + Q3 bonus))`, charges max 88, 30 discoveries + 3 rarities | `Q3_CLICK_MULT=1.93` (`:771-774`), `Q3_DISCOVERY_MIN=30`, `Q3_RARITY_MIN=3`, `Q3_CHARGE_MAX=88` (`:616-618`) | **MATCH** |
| No Robux path into Case-Bux / luck | Per Q3 policy: no Case-Bux packs, Double Case-Bux, or paid luck | Shop displays archived cards only (non-purchasable) | **UI WARNING** — hide before release or resolve with owner |
| Server authority & persistence | Required for live release | All economy/inventory/progression is client-only; 0 DataStore calls | **FAIL (blocker)** |
| Live boot (`PlaceId ~= 0`) | Required for published place | Core scripts exit immediately if `not IsStudio() or PlaceId ~= 0` | **FAIL (blocker)** |
| Skip Animation pitch | Pitch by rarity (`1..7`) | Indexes 7-element table by `itemIndex` (`1..1949`) at `:4205` | **FAIL (bug)** |

---

## 9. Experience Identity & Required Owner Inputs

- **PlaceId / GameId / UniverseId in `.rbxlx`:** **None.** XML scan for `PlaceId`, `GameId`, `UniverseId`, `CreatorId`, `RootPlaceId`, `CreatorTargetId` returned `[]`.
- **In `Case Clicker - Final/*.md` notes:** Confirmed none configured (`Final v1.3` and `Final v1.4` explicitly state no experience or pass ID is configured).

### Owner Credentials / IDs Needed Before Live Promotion
1. **Production Experience (Universe) ID & root Place ID** (created in Creator Hub; private/unlisted first during RC testing).
2. **Separate Private Test Universe + Place ID** (for DataStore save/load/migration/session-lock tests without touching production data).
3. **Gamepass IDs** (for whichever passes are approved for launch):
   - Skip Animation (1,499 R$)
   - VIP (499 R$)
   - Custom Tag (249 R$, requires VIP)
   - Radio (249 R$)
   - Unobtainables (499 R$, pending policy check)
   - *(Confirm remove/keep for Double Case-Bux 249 R$, Luck Boosts, and Case-Bux packs)*
4. **Open Cloud API Key (only if automated uploads/publishing are requested later)** — minimal scoped permissions (`universe-places:write`, `data-store:read/write` on test universe only, never broad account keys). Keep keys out of repo/Obsidian.

---

## 10. Proposed Sequential Promotion Steps

Each step is **one version bump on the canonical `.rbxlx`** with a byte-verified backup and diff saved before advancing.

1. **Step 1 — RC1: Strip QA hooks & release-safe boot guard + Skip pitch fix**
   - Remove `Q3QABar`, `Q3QAMode`, `Q3QAJump`, `Q3QA` `BindableFunction`, `q3ApplyJumpState`, and `mode="baseline"` toggle.
   - Fix `instantCue()` pitch lookup bug (`11_TicketDeckV4.client.luau:4205`) to index by rarity (`1..7`) with fallback `1`.
   - Remove `game.PlaceId ~= 0` early-exit guard from core boot paths (gate only Studio-only research tools behind `IsStudio()`).
   - **Checks:** Headless compile of all 65 scripts + unit check for `instantCue` across all 1,949 reward IDs; Studio Play confirms no QA bar, clean 10,000 / 0 / empty start, and normal case opening.
2. **Step 2 — RC2: Modularize shared config & server-authoritative economy**
   - Move `CCOfficialCopyCaseConfig`, `CCOfficialCopyData01..08`, Q3 click formula, luck tilt, `Stack.roll`, `Qty.quote`, `Upgrades` catalog, and `rebirth.arith` into `ReplicatedStorage`/`ServerScriptService` modules.
   - Create server `EconomyService` + validated `RemoteFunction`s (`Click`, `OpenCase`, `SellItem`, `SetLock`, `BuyUpgrade`, `Rebirth`). Client submits intents only; server owns RNG, wallet, inventory, and pushes state snapshots.
   - Add per-player rate limiting, exact integer/string checks, and duplicate-submit protection.
   - **Checks:** `rbx-headless` deterministic tests (positive + failing controls: short funds, negative/NaN quantity, stale rebirth quote, duplicate sell, locked-item sell, over-limit Multi-Open); Studio multi-client test verifying independent player wallets & inventory.
3. **Step 3 — RC3: Persistence (`DataStoreService` / session locking)**
   - Save/load wallet (`balance`, `tickets`, `rebirth.fraction`), `rebirth.count`, upgrades, Q3 state, inventory stacks, locks, equipped IDs, and Settings preferences with schema version and `UpdateAsync` locking.
   - Bind `PlayerAdded`, `PlayerRemoving`, periodic autosave, and `game:BindToClose`.
   - **Checks:** Private **test universe** (requires owner approval + test universe ID) save/rejoin, teleport/crash recovery, malformed-record rollback, and quota-safety checks.
4. **Step 4 — RC4: Player-facing copy cleanup & unbuilt-tab gating**
   - Apply Section 4 table: remove `"Demo only"`, `"PREVIEW"`, `"A1 archive"`, `"(Session)"`, `"[U1]"`, `"Concept"`, `"Proposed"`, `"Redeem Codes"`, archived Boosts/Case-Bux packs, and `"Auto-Sell preview"`.
   - Reword `"RAP"` → `"Value"` / `"Stack Value"` on inventory/case surfaces.
   - Hide Trade, Market, and unfinished pass tabs cleanly behind feature flags.
   - **Checks:** Studio desktop + iPhone portrait/landscape visual walkthrough & screenshot capture (no clipping, no placeholder text).
5. **Step 5 — RC5: Server-authoritative Gamepasses & Skip Animation wiring**
   - Add real pass IDs from owner; implement server `EntitlementService` (`UserOwnsGamePassAsync` cached + `PromptGamePassPurchaseFinished` listener + client sync).
   - Wire Skip Animation to real `skip` entitlement (fixing Settings + Shop unified gate). Wire approved VIP / Radio / Custom Tag (with `TextService` filtering) / Unobtainables only if included for launch.
   - **Checks:** Hosted **test universe** purchase/ownership verification (free test accounts / Studio test purchase), unowned-denial check, Skip instant reveal audio across all 7 rarities.
6. **Step 6 — RC6: Server-replicated Earned Equip**
   - Replace client-only `CCLocalEarnedSwordpack` with a server equip service using a verified allowlist (`AssetTypeId` + `HumanoidDescription` field) starting with `19398258` and expanding only to owner-approved, R6/R15-tested assets.
   - Persist equipped IDs and re-apply on `CharacterAdded`.
   - **Checks:** Hosted **multiplayer** check (2+ clients see each other's equipped item), unequip/sell/rebirth cleanup, R6 fit check in Studio.
7. **Step 7 — RC7: Hosted Multiplayer Soak & Release Sign-off**
   - Full regression on private test universe with real replication latency, mobile/desktop input, audio mix, rejoin persistence, and memory/perf check (including Build 11 world scripts).
   - **Checks:** Hosted multiplayer + owner final sign-off before publishing to production Universe ID.

Current release-candidate status: [RC Status.md](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Release/RC%20Status.md) (`v2.0.3`).
