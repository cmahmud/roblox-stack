# Case Clicker · Main Session Progression

## Changes
- Start at zero Case-Bux and zero Tix, with no prefilled inventory or preset overhead total. Clicking earns Case-Bux, a confirmed opening spends the quote and awards one rolled original in-game stack, and selling pays the configured value once. A paid opening already grants its stack to the session; closing the animation does not lose it. Inventory and the local overhead Value total come from held stacks, not Roblox RAP or another player's data. These in-game item values are not final balance.
- A normal opening uses 8.0 seconds across all seven tiers. Existing Case Opening Speed increments remain 0.1 s per level; Reduced Motion remains available. No fake Skip Animation entitlement.
- Store product charges, boost timers, promo redemption, unbacked original-equipment actions, trade, market, unwired upgrades and Auto-Sell aren't simulated in player-facing paths. The L9 catalogue, saved Roblox RAP and existing two-item Studio-only temporary wear remain separate from rewards. Zero official items were added to drops.
- Local session only, no saved ownership, multiplayer authority, cash/R$ or published changes.

## Verification
56 scripts compiled. Detached fixture exercised the actual click/open/award/sale flows with a controlled clock, all seven 8-second profiles, insufficient funds, duplicates, protected rows and bounds. Only TicketDeckV4 source differs; reverting it restores the exact verified baseline. Native Studio check is separate.

## Balancing
Use the project's pinned Virality Gameplay wrapper for footage timing and local progression milestones, and the separate economy simulation tools for candidate curves, not invented live data. See [[ECONOMY_SIMULATION_V2]]. Historical sim assumptions (e.g. 2.8 s openings, escalating rebirth thresholds and multi-draw loops) don't match current 8 s / one roll per stack / fixed-threshold direction. Re-run with current rules and measure first case, repeat opens, quicksell returns and progression stalls before changing prices/odds.

Baseline quicksell EV from the unchanged weights and per-item values: 91.5 Case-Bux on 25 for Common, 407.15 on 3,500 for Ultimate. This is arithmetic for current tables with all results sold, excluding clicks/upgrades/locks; it is not a player forecast or approval. No balancing table changes in this build.

Build SHA-256: 7ac2c0d8a8ecc4934d554fcc881716366132db81bbdd41af1fbdbca9d1f47d55.

## Native desktop Studio verification
On this exact saved build, a fresh session showed 0 Case-Bux, 0 Tix, 0 overhead Value and no inventory rows. Three clicks earned 30. Confirming Common ×1 cost 25 and left 5. Opening was still animating at the ~5.24-second observation and the reward was visible at ~9.37 seconds; this is a visual bracket, not a frame-precise timing measurement. The detached frame-clock checks validate 8.0 seconds for all seven normal profiles. Keep retained Marshlight Mask ×1, Inventory Value became 55, and the Inventory Sell confirmation removed it and credited +55, leaving 60 Case-Bux and Value 0. Studio was left in a restarted clean playtest. The previous main place was not overwritten; a separate recovery copy preserves its prior Studio state.
