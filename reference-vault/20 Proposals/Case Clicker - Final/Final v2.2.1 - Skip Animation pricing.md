# Final v2.2.1 — Skip Animation pricing

Date: 2026-12-20. **NOT READY FOR LAUNCH.**

- Canonical: `Studio Test Build/Case Clicker - Final.rbxlx`, SHA-256 `de4b555ac47b73382dbc75e7e923ba55ecee989d4337c7761d523eda6b4d6ecd`.
- Byte-verified rollback: `Backups/Final v2.2 - verified before Skip price.rbxlx`, SHA-256 `e4eeebccfe83dae23dfdd24dd8a4b5c9452910afd91a2b2c8e0627a6ca183163`.
- Only delta is `ServerScriptService/Config/PassConfig`, Skip Animation `2132254734` price 1499 → 650 Robux. All four sale flags remain false. No universe, pass-ID, entitlement, client, save, or gameplay change. Reversing the single numeric change restores the exact backup bytes.
- Builder, diff, source mirror, offline CRC32 manifest and test transcript are under Evidence. Existing lints PASS, 90 scripts compile, 12/12 headless suites PASS. The entitlement regression now asserts 650 and no public purchase ID while off sale.
- Platform: Roblox Open Cloud updated Skip Animation to 650 while explicitly keeping `isForSale=false`. Readback verified both fields and confirmed the universe remained PRIVATE.
- Private place only published as Roblox version 23 on 2026-12-20. No other experience touched, no separate assets uploaded, no sales enabled and no visibility changes. Live two-account checks remain pending.
