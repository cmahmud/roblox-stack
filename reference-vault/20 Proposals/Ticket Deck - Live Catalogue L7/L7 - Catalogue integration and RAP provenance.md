# L7 · Expanded catalogue and frozen RAP

## Scope and inputs
- Separate, unpublished Studio review. L6 Release Review 2 is the immutable baseline, SHA-256 `00f18537e268230c81e629713a90b0f89ea7659aa79ad7059b9f52dc23527979`.
- Source: [[Ticket Deck - Live Catalogue L6/L6 - Master catalogue audit|L6 master catalogue audit]]. Reviewed master CSV hash: `b72c45f3710ec2e82fc266fb8e841cdf11945ffcfbaf6307ef54687980d237df`. Parsed RAP receipt ledger hash: `c0854463665a6a7f98f87d4ff141926c9d3567a393f778555c140953fb0ef42b`.
- 2,644 audit rows: 2,573 verified official Roblox asset IDs (1,152 Limited, 1,263 Limited U, 155 Not limited, 1 Modern collectible, 2 class conflicts), plus 71 unresolved historical records kept in the audit, not the game. 489 baseline IDs retained, 2,084 official IDs added.
- 2,320 saved Roblox RAP values and 253 blank catalogue values: 156 not applicable, 79 unsupported, 16 no RAP returned and 2 classification conflicts. Not zero or values in Case-Bux. Neither quote-effective times nor current prices were established and the newest chart point in the matched receipts was 2025-02-04. The receipt ledger preserves parsed fields and recorded response hashes, not original RAP response bodies.
- Private research use only. No new source requests, public redistribution, gameplay pricing, inventory grants, or expanded temporary-wear permissions are in scope.

## Final Review
- Place: Studio Test Build/Ticket Deck v4 - Live Catalogue L7 Final Review.rbxlx. SHA-256 `0fa5ab912534bc5b998c3c870635f17b00d65d72723bdf07a13d50e2fa5fd4df`. The earlier Review ZIP is superseded.
- Independently reproduced the original L6 bytes by reverting the catalogue client and removing its nine local data-only children. Same wear allowlist and no new game or upstream client call sites. The 2,084 added references are metadata/RAP-only, including when surfaced in Live Roblox; existing thumbnail scope stays bounded.
- Offline test opened the actual catalogue entry handler through UI doubles and traversed all 161 pages, with 16 tiles per page maximum. Desktop and representative phone widths, RAP and unpriced state, source conflicts, and thumbnail and wear restrictions were exercised. Offline coverage does not establish native rendering, FPS or Studio input behavior. The active Studio session was left alone.
