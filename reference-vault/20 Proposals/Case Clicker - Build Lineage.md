# Case Clicker - Build Lineage

Read-only audit on **2026-12-19** to determine whether the **Economy Q3 Prototype (rev 11.3)** already contains all prior main-game work and which features live outside its ancestry.

## Parent → Child Chain Ending at Economy Q3 (rev 11.3)

```text
C1 v2 (5b4b5982…) + L9 r3 (ca65e621…)
  └─ Main Game L9 Integration (c83dd0b8…) — 56 scripts
       └─ Main Session Progression (7ac2c0d8…) — 56 scripts
            └─ Balanced Cases and Character Materials (284b0785…) — 65 scripts (+9 CCOfficialCopy modules)
                 └─ Reel Artwork and Speed Final (10e2512e…) — 65 scripts
                      └─ Reel Midpoint Slowdown (01a5d410…) — 65 scripts
                           └─ Complete Saved Catalogue (7ed090bf…) — 65 scripts
                                └─ Economy Q3 Prototype rev 11.3 (fe221f00…) — 65 scripts
```

Note: `Case Clicker - Reel Loading and Speed` (`27eeae39…`) is a **side branch** off `Balanced Cases and Character Materials` (`284b0785…`) and is **not** an ancestor of `Economy Q3`.

## Build Summary Table

| Build | Place File Path (under `20 Proposals/`) | SHA-256 | Forked From (Citation) | Date | Scripts | What It Added |
| --- | --- | --- | --- | --- | ---: | --- |
| **Main Game L9 Integration** | `Case Clicker - Main Game L9 Integration/Studio Test Build/Case Clicker - Main Local Game L9 Catalogue Integration Review.rbxlx` | `c83dd0b80328f57a98adbb7d3a4120862093c24acef304a84a49755f4d0ae1c7` | C1 v2 (`5b4b5982…`) + L9 r3 (`ca65e621…`); `Main Game L9 - Integration.md:6,11` | 2026-12-19 | 56 | Integrated L9 exact-ID native browse & R6/R15 mannequin preview into C1's Inventory while preserving C1 HUD, Cases, Settings, Shop, Upgrades, Rebirth, and character rules. |
| **Main Session Progression** | `Case Clicker - Main Session Progression/Studio Test Build/Case Clicker - Main Local Session Final Review.rbxlx` | `7ac2c0d8a8ecc4934d554fcc881716366132db81bbdd41af1fbdbca9d1f47d55` | `Backups/Main L9 Integration - verified backup.rbxlx` (`c83dd0b8…`); `Main Session Progression - Review.md:10,17` | 2026-12-19 | 56 | Local session progression (clicks, open/award/sell, 8 s profiles, protected rows, TicketDeckV4 only). |
| **Balanced Cases and Character Materials** | `Case Clicker - Balanced Cases and Character Materials/Studio Test Build/Case Clicker - Main Balanced Cases and Characters.rbxlx` | `284b0785910de9cbe5f1273461dd96b8943b4ac09de94b3af83ccb7893933b5d` | `Backups/Main Session Progression - verified rollback.rbxlx` (`7ac2c0d8…`) | 2026-12-19 | 65 | Added 9 `ModuleScript`s: `CCOfficialCopyCaseConfig` + `CCOfficialCopyData01..08`, plus character material styling. |
| **Reel Loading and Speed** *(side branch)* | `Case Clicker - Reel Loading and Speed/Studio Test Build/Case Clicker - Main Reel Loading and Speed.rbxlx` | `27eeae391fe2f27930ac0af0192cb3a422fa878f88d99d4ab15bff26e2503280` | `Backups/Balanced 284b - verified backup.rbxlx` (`284b0785…`) | 2026-12-19 | 65 | Superseded/parallel reel loading & speed experiment (not in Q3 chain). |
| **Reel Artwork and Speed Final** | `Case Clicker - Reel Artwork and Speed Final/Studio Test Build/Case Clicker - Main Reel Artwork and Speed Final.rbxlx` | `10e2512e39ab5fb5e55ed2012da9b9a009fa6bcb194635bc22424dcf64b9cbe3` | `Backups/Balanced Cases - verified rollback.rbxlx` (`284b0785…`) | 2026-12-19 | 65 | Final reel artwork & speed pass. |
| **Reel Midpoint Slowdown** | `Case Clicker - Reel Artwork and Speed Final/Studio Test Build/Case Clicker - Main Reel Midpoint Slowdown.rbxlx` | `01a5d410afcfd9648d9a9b7d6676e017cd51d9c03e1f7bc2fa2f0db9514a900c` | `Backups/Reel Artwork and Speed Final - pre-midpoint slowdown.rbxlx` (`10e2512e…`) | 2026-12-19 | 65 | Midpoint reel slowdown adjustment. |
| **Complete Saved Catalogue** | `Case Clicker - Complete Saved Catalogue/Studio Test Build/Case Clicker - Complete Saved Catalogue - Studio Preserved.rbxlx` | `7ed090bf64a3ac18cbf317d6c56cb5884ea5054942f735f15b42c24fe79c0c31` | `Backups/Midpoint - saved before catalogue expansion.rbxlx` (`01a5d410…`) | 2026-12-19 | 65 | Complete saved catalogue expansion (1,949 items). |
| **Economy Q3 Prototype (rev 11.3)** | `Case Clicker - Economy Q3 Prototype/Studio Test Build/Case Clicker - DISPOSABLE Q3 Bonus Prototype.rbxlx` | `fe221f00cf0182f41fbed6415b08f79610431d6aa01d2405fa85bd356e2a2f6a` | `Backups/Complete Saved Catalogue - source baseline.rbxlx` (`7ed090bf…`); `Economy Q3 Prototype - Review.md:14-15` | 2026-12-19 | 65 | Q3 boosted-click rule, spin lock & log pairing (rev 3–5), Case Luck L1 & hidden odds (rev 6–7), RAP-ratio values & luck 0–100 (rev 8–9), L6b prices (rev 9→10), L7 S4 profitable cases (rev 11), QA cash 10M (rev 11.1), I4 rarity backgrounds in reel/reward + parked `RarityFace` fix (rev 11.2–11.3). |

## Script Count Confirmation (`xml.etree`)

- `Main Game L9 Integration` → `Main Session Progression`: 56 → 56 scripts (`+0 -0`)
- `Main Session Progression` → `Balanced Cases and Character Materials`: 56 → 65 scripts (`+9 -0`: `CCOfficialCopyCaseConfig`, `CCOfficialCopyData01`–`08`)
- `Balanced Cases` → `Reel Artwork Final` → `Reel Midpoint Slowdown` → `Complete Saved Catalogue` → `Economy Q3 rev 11.3`: 65 → 65 scripts (`+0 -0` at every step)

## Not in Q3's Ancestry / Still Separate or Paused

- **Reel Loading and Speed (`27eeae39…`)**: parallel side branch off `Balanced Cases` (`284b0785…`); superseded by `Reel Artwork and Speed Final` (`10e2512e…`).
- **Marketplace M1 (`Ticket Deck - Marketplace M1`)**: separate fork of A3, paused (`AGENTS.md`, `Main Game L9 - Integration.md:6`).
- **Trading**: not started (`AGENTS.md`, `Main Game L9 - Integration.md:6`).
- **Prior standalone prototypes preserved outside C1 v2/L9**: `Upgrades U1/U2/U3`, `Rebirth R1`, `Cases Quantity`, `Settings S1`, `Accessory Catalogue A1–A6`, `Live Catalogue L1–L8` (note: their core HUD/Cases/Settings/Shop/Upgrades/Rebirth/C1 character rules were already carried into C1 v2 before L9 integration, per `Main Game L9 - Integration.md:6`).
- **Studio-only QA hooks in Q3 rev 11.3**: `QA: Q3`/`QA: BASE`, `QA: JUMP` (10M cash), and `PlayerScripts.Q3QA` BindableFunction are still present in the disposable Q3 file (`Economy Q3 Prototype - Review.md:27,139`).

## Recommendation

Promote **`Case Clicker - Economy Q3 Prototype/Studio Test Build/Case Clicker - DISPOSABLE Q3 Bonus Prototype.rbxlx` (`fe221f00cf0182f41fbed6415b08f79610431d6aa01d2405fa85bd356e2a2f6a`)** as the **single main base file** (copying it to a new canonical location without deleting backups). It is a direct, byte-verified descendant of every main-game integration step from C1 v2 + L9 through `Complete Saved Catalogue`, and already includes all 65 scripts, the 1,949-item catalogue, L7 S4 profitable cases, Luck, hidden odds, spin lock, and I4 rarity backgrounds. Before treating it as a clean release base, remove or gate the Studio-only `Q3QA` / `QA: JUMP` tools and explicitly decide whether to keep Marketplace M1 paused.

## Final RC (v2.0.3)

- **Canonical RC:** `Case Clicker - Final/Studio Test Build/Case Clicker - Final.rbxlx` (`v2.0.3`, SHA-256 `9fb1c6f84c33e14c9c07342f5e1b068053f17bce9ad13525311f41fb3ce8087d`).
- **Status:** NOT READY FOR LAUNCH — hosted verification and owner inputs outstanding. See [RC Status.md](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Release/RC%20Status.md).
