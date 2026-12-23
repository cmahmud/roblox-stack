# Final v2.2 — release pass

- Date: 2026-12-20. Canonical: `Studio Test Build/Case Clicker - Final.rbxlx`.
- v2.2 SHA-256: `e4eeebccfe83dae23dfdd24dd8a4b5c9452910afd91a2b2c8e0627a6ca183163`.
- Byte-identical rollback: `Backups/Final v2.1.6 - verified before release pass.rbxlx`, SHA-256 `72479c2b7e5fc7a09d6cd984b448b9774eb61f6b40723f31487889dbd8413b59`.
- Offline reproducible builder: `Evidence/build_v22_release_pass.py`; exact diff: `Evidence/v2.1.6-to-v2.2-release pass.diff`. Eight script bodies and one Script Disabled property changed. Reverting those changes restores the full v2.1.6 bytes. No terrain, materials, pass config, catalogue data, or other serialized properties changed.

## Retired controls (locations are in the previous sources)
- `ServerScriptService/Services/EntitlementService`: global `CC_QA_PassOverrides`, per-user `CC_QA_PassOverrides_<userId>`, their parser/cache and constructor test override table; `Bootstrap`: ServerStorage wiring and global attribute watcher. Real MarketplaceService lookup/rechecks unchanged.
- `ServerScriptService/Services/EconomyService` and `NetRouter`: removed per-call RNG override slots, including Open Again; `Bootstrap`: removed the passthrough placeholder. Production uses its original random generator; isolated tests may inject fixture dependencies outside the place. No fixed production seed was found.
- `StarterPlayer/StarterPlayerScripts/TicketDeckV4`: removed residual Q3 diagnostic log/open tracker and Studio inventory benchmark switches `InventoryBenchFxOff`, `InventoryLiveArt` and hidden-art override. The Q3QA BindableFunction, QA: JUMP and mode buttons were already absent, as was the historical equip grant BindableFunction `ServerStorage.__CC_V20_QA` (also `__CC_V203_QA`); none was reintroduced.
- `ServerScriptService/Catalogue Owned Wear A6`: retired old unpublished-Studio direct wear remote with empty explanatory source and Disabled=true. Removed its client controls in `CCLiveCatalogueL9`. Catalogue mannequin Preview and earned Inventory/Reward Equip remain.
- Kept Studio’s “Saving is off in this test session” notice and isolated in-memory adapter. Editor visual previews for world effects are not entitlement, reward, seeded-case, or test-grant hooks and were not modified. Internal read-only receipt mirrors do not grant or seed items.

## Backlog fixed
- `EconomyService` increments totalClicks for an accepted credited click, and totalOpens for an accepted opening action (not the number of copies in Multi-Open). Rejects/replays are not counted, counters saturate safely, and both round-trip in the saved profile.
- `Bootstrap` and `PlayerDataService` give negative Studio UserIds a separate server-session memory adapter for load, saves, migration, quarantine and lock cleanup. A negative UserId cannot resolve a hosted adapter. Positive UserId behavior stays unchanged. Synthetic save lines include storage=memory and studioTestUser to distinguish the two profiles without adding real account identifiers.
- `PassConfig` is byte-identical to v2.1.6: only universe 10791243107 is mapped; all four configured passes off sale; unknown universes fail closed. Deferred products remain off.

## Gates
| Gate | Result |
|---|---|
| Existing lints plus QA/PassConfig integrity checks | PASS |
| luau-lsp 1.70.1 on changed scripts against v2.1.6 | PASS: 0 new non-Roblox unknown globals, 0 syntax errors; standalone type diagnostics outside this gate still exist |
| rbx-headless 0.6.1 `--check` | PASS: 90 scripts |
| Existing 12 suites, `--empty --jobs 2` | PASS: 12/12, exact generated sources. Updated rc3, rc5, and rc6; test controls correctly rejected v2.1.6/old grant logic. The added tests cover retired attrs/commands and no inventory grant, and negative-ID persistence isolation including active-profile shutdown. |
| Studio | See [Studio Test v2.2](Release/Studio%20Test%20v2.2.md). Local checks pass; private hosted verification is not complete. |

No cloud edit sync, publication, uploads, public settings changes or sales. No T3. **NOT READY FOR LAUNCH.**
