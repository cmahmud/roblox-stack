# Final v1.8 — RC4 Text & Availability Cleanup

- **Base backup:** `Backups/Final v1.7.5 - verified before RC4.rbxlx` (`eec4436b1987054470b62c41ca5216d0c7c1f33d79b2f2c548db28edd7f83873`)
- **Canonical build:** `Studio Test Build/Case Clicker - Final.rbxlx` (`02e916e890d0e9c368d2d93da70b22f3063a48dc37c37cfec949a732896c3dfd`)
- **String table & grep audit:** [RC4 String Changes.md](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Release/RC4%20String%20Changes.md)
- **Diff:** [v1.7.5-to-v1.8-RC4.diff](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/v1.7.5-to-v1.8-RC4.diff)
- **Builder:** [build_rc4_v18.py](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/build_rc4_v18.py)

## Scope Delivered
- Removed residual developer/prototype/session strings across HUD, Cases, Inventory, Shop S2, Upgrades, Settings, and Catalogue L9 (preserving real 3D accessory `Preview` labels).
- Hidden deferred **Trade** and **Market** tabs cleanly; dock reflowed to **7 balanced buttons** (`1×7` desktop/wide landscape, `3+4` portrait/compact landscape) with gamepad focus re-chained and `change(i)` guarded.
- Shop S2 presentation preserved: no Robux prices shown for unlaunched items; passes show `"Not available yet"`; Unobtainables, Double Case-Bux, Boosts, and Case-Bux packs show `"Off sale"`; fake Custom Tag `"Private sample"` / `"Save sample"` flow replaced by the clean unavailable details card; Codes tab shows `"Not available"`.
- Archived Roblox RAP in L9 labeled as dated snapshot (`Roblox RAP (snapshot YYYY-MM-DD): ...`) with `"—"` for missing values. Inventory mobile sort renamed `"RAP"` → `"Value"`.
- No economy, number, protocol, or remote payload changes.

## Offline Verification (all PASS)
- `rbx-headless -p <staged.rbxlx> --check`: **PASS** (`Compiled 86 scripts`)
- `rc1_instantcue_test.luau`: **PASS** (`1/1`, 24 ms)
- `rc2a_pure_modules_test.luau`: **PASS** (`1/1`, 25 ms)
- `rc2a_server_core_test.luau`: **PASS** (`1/1`, 19 ms)
- `rc2a_bootstrap_test.luau`: **PASS** (`1/1`, 28 ms)
- `rc2b_presenter_protocol_test.luau`: **PASS** (`1/1`, 20 ms)
- `rc2b_state_stream_test.luau`: **PASS** (`1/1`, 82 ms)
- `luau-lsp analyze` (`Unknown global` delta vs v1.7.5): `TicketDeckV4` **665 → 665 (`delta={}`)**, `CCLiveCatalogueL9` **85 → 85 (`delta={}`)**

## Studio Visual Checklist (owner verification required)
- [ ] **Desktop (16:9):** Dock displays 7 evenly spaced buttons (`Click`, `Cases`, `Inventory`, `Shop`, `Rebirth`, `Upgrades`, `Settings`); Trade & Market absent; no dead gaps.
- [ ] **Phone Portrait:** Dock renders balanced 2-row `3+4` grid (`Click` span-2 + `Cases` + `Inventory` on row 1; `Shop` + `Rebirth` + `Upgrades` + `Settings` on row 2); no clipping or thumbstick overlap.
- [ ] **Phone Landscape:** Single rail (`1×7`) or compact `3+4` grid fits inside safe area insets.
- [ ] **UI Scales (90% / 100% / 115%):** Wallet, dock labels, Shop card `"Not available yet"` / `"Off sale"` / `"Details"` text, and Settings copy wrap cleanly with no overflow.
- [ ] **Cases & Inventory:** No `"(Session)"` prefix, `"Session wallet"`, or `"In your session inventory"`; mobile Inventory sort shows `"Value"`.
- [ ] **Shop S2:** All 4 tabs fit; zero `"Proposed ... R$"` prices; clicking Custom Tag opens the unavailable details card (no fake `"Save sample"` editor); Boosts/Case-Bux show `"Off sale"`; Codes shows `"Not available"`.
- [ ] **Upgrades & Settings:** No `"[U1]"`, `"This session"`, `"Not connected"`, or `"Test sound"`; Trading Slots shows `"Coming soon"`.
- [ ] **Catalogue L9:** Saved RAP shows snapshot date (`Roblox RAP (snapshot YYYY-MM-DD): ...`) and `"—"` when unavailable; `"Fake Chestnut Perfection Genome"` has no `[partial read]`; no `"playtest"` text.
- [ ] **Gamepad / Keyboard focus:** Left/Right focus skips hidden Trade & Market cleanly from `Inventory` → `Shop` and `Shop` → `Rebirth`.
