# Case Clicker - Main - Review

## v1.0 (2026-12-19)
- Owner approved one main game file. Copied from Economy Q3 rev 11.3 (fe221f00…). Lineage: [[Case Clicker - Build Lineage]]. Backup: Backups/Main v1.0 - from Q3 rev11.3.rbxlx.

## v1.1 — removed "Case opening…" box (2026-12-19)
- Owner request. Removed the OpeningKey band + Phase label shown only during the spin. SHA ef395e16…. Diff Evidence/TicketDeckV4.v1.0-to-v1.1.diff.
- Headless check + 4 Q3 tests pass. Review (codex_2): PASS. Studio desktop (Helium): no box, spin lock holds, reward + Open Again work, 0 console errors. Screenshots Evidence/Studio/v1.1-*.jpg.
- Note: the reward window has Open Again / Sell / Keep only. Correction (codex_2 review, 2026-12-20): earned items cannot be equipped anywhere — Inventory shows a disabled "Wear unavailable" (TicketDeckV4 ~5953). Pre-existing, predates Q3.
