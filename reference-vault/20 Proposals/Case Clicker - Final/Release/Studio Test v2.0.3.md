# Studio Test v2.0.3 (Stateless Baseline AppearanceReconciler + Portrait Label Fit)

- **Date:** 2026-12-19
- **Tested version:** `v2.0.3`
- **Canonical SHA-256:** `9fb1c6f84c33e14c9c07342f5e1b068053f17bce9ad13525311f41fb3ce8087d`
- **Backup (v2.0.2):** `Backups/Final v2.0.2 - verified before label fix.rbxlx` (`4651651d9846807b0caeeba79f97e0ff263453d6fb1e5ca839806fc3fa220754`)
- **Diff:** `Evidence/v2.0.2-to-v2.0.3-label fit.diff` (13 lines; `TicketDeckV4` `key()` `sign.TextScaled=true;sign.TextWrapped=false` → `sign.TextWrapped=true;sign.TextScaled=true`)
- **Studio place:** `Case Clicker - Final v1.9.3 test copy.rbxlx` (never saved, closed, or reopened; left open in Edit)

## Offline Build & Gates

- **Builder:** `Evidence/build_rc6_v203.py` (CDATA-only patch; `assert count == 1`).
- **Lints:** PASS (`0` RunService child lookups, `0` invalid `label()` font keys, `0` `CCLocalEarnedSwordpack`, `0` `_appliedIds`, `sign.TextWrapped=true;sign.TextScaled=true` verified).
- **`rbx-headless --check`:** PASS (87/87 scripts compiled, 1,795 ms).
- **Evidence suites (`--empty --jobs 2`):** 9/9 PASS (`rc1_instantcue_test`, `rc2a_pure_modules_test`, `rc2a_server_core_test`, `rc2a_bootstrap_test`, `rc2b_presenter_protocol_test`, `rc2b_state_stream_test`, `rc3_persistence_test`, `v193_boot_test`, `rc6_server_equip_test`).
- **`luau-lsp analyze`** (`EquipService`, `NetRouter`, `Bootstrap`, `TicketDeckV4`): 0 non-Roblox `Unknown global`s.
- **Other `TextScaled`/`TextWrapped` sites audited (left unchanged):** `bval`/`tval` (safe order); Shop `text()` (`26068-26069`), Upgrades `text()` (`27314`), Rebirth `text()` (`27994`) noted in `Final v2.0 - RC6 server equip.md`.

## Session Sync & Cleanup (Edit vs Canonical v2.0.3)

- Verified all **87** scripts by UTF-8 length + CRC32 (83 unchanged matched v2.0.3; 4 changed from v2.0 → v2.0.3 synced and verified exact **before Play** and **after QA hook removal**):
  - `ServerScriptService/Services/Bootstrap`: len `20536`, crc `794e5837` (**OK**)
  - `ServerScriptService/Services/EquipService`: len `25906`, crc `dde00df0` (**OK**)
  - `ServerScriptService/Services/NetRouter`: len `17006`, crc `5e1127c8` (**OK**)
  - `StarterPlayer/StarterPlayerScripts/TicketDeckV4`: len `1267389`, crc `d1ca3996` (**OK**)
- Temporary `ServerStorage.__CC_V203_QA` hook removed in Edit; `qaLeftover=false`.

## Studio Play Results

| # | Check | Status | Evidence |
|---|---|---|---|
| 1 | Unmodified v2.0.3 boot & console | **PASS** | `Ready=true`, `ServerAuthorityActive=true`, `Rig=R6`, `Balance=10000`, `SavingNoticeShown=true`, `RebirthCount=0`, `AccCount=0`. Console: `[PlayerData] studio_memory_fallback` + `load_new`; **0 errors, 0 warnings**. Screenshot: [v2.0.3-boot.jpg](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/Studio/v2.0.3-boot.jpg). |
| 2 | Read-back convergence (valid items, no false failure) | **PASS** | Equipped `1402319378` (Hat) + `19398258` (Back) and all 8 slots: `target == actual` exact match every time, `failed=[]`, `0` false `"couldn't be worn"` notices. |
| 3 | All 8 slot types fit on R6 + cap 8 | **PASS** | `rig=R6 accCount=8 eqLen=8`, `desired == actual = [101081225,116778440,1191109087,1241182524,226189871,34394007,383605854,638089422]`, `baseline=[]`, `failed=[]`. Screenshot: [v2.0.3-all8-r6.jpg](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/Studio/v2.0.3-all8-r6.jpg). |
| 4 | Rapid equip → unequip → re-equip | **PASS** | `RAPID_SEQ(34394007)`: `ok=true/true/true/true conv=true eqLen=8 accCount=8 match=true`. |
| 5 | Respawn during equip (8/8 re-applied) | **PASS** | `RESPAWN_8_8`: `conv=true rig=R6 eqLen=8 accCount=8 target==actual failed=[]`. |
| 6 | Sell during equip | **PASS** | `SELL_EQUIPPED(19398258)`: `sellOk=true code=OK unequippedAssetId=19398258 conv=true eqLen=7 accCount=7 match=true`. |
| 7 | Rebirth locked/unlocked behavior | **PASS** | Seeded `bal=1,500,000,000`, locked+equipped `19398258`, unlocked+equipped `1402319378`. Post-rebirth: `commitOk=true bal=10000 tix=1 frac=500006411 invCount=1 eq=[19398258] actual=[19398258] accCount=1 conv=true`. |
| 8 | Persistent failure path (forced unavailable asset) | **PASS** | `PERSISTENT_FAIL(1402319378)`: `failCalls=6 failedOnChar=true stillEq=false eq=[19398258] actual=[19398258] conv=true`; Client `InventoryWearState=unavailable`. |
| 9 | Ineligible item rejected | **PASS** | `335133696`: `ok=false code=EQUIP_NOT_ALLOWED`. |
| 10 | `"Can't wear"` label fit (fixes v2.0 Bug #1) | **PASS** | Measured `TileActions.Equip.Caption` on `Item990001` (`335133696`): `btnSize=47×47`, `lblSize=43×16`, `TextScaled=true`, `TextWrapped=true`, `TextSize=15.0`, `TextBounds=40×10`, `TextFits=true`, `UITextSizeConstraint=10..15`. Screenshot: [v2.0.3-cantwear-fit.jpg](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/Studio/v2.0.3-cantwear-fit.jpg). |
| 11 | Console errors/warnings | **PASS** | **0 errors, 0 warnings** from game scripts across the session. |

## Notes

- Device emulator API (`StudioDeviceEmulatorService`) was not exposed to `execute_luau` in this build, so `"Can't wear"` was measured on the real `TileActions.Equip` button at `47×47` (tighter than portrait `48×48`), confirming `TextFits=true` (`40×10` inside `43×16`).
- Play stopped; place left open in Edit without saving.
