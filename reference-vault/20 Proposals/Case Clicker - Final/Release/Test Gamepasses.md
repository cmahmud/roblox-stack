# Case Clicker (Private Test) — Test Gamepasses

- **Date:** 2026-12-20
- **Universe:** `Case Clicker (Private Test)` (`universeId: 10791243107`, `placeId: 133744165255328`)
- **Status:** **no icons, off sale, test universe only**
- **Endpoint used:** `POST /game-passes/v1/universes/10791243107/game-passes` (`multipart/form-data`, `game-pass:write`), verified via `GET /game-passes/v1/universes/10791243107/game-passes/creator` (`game-pass:read`).

| Name | Gamepass ID | `isForSale` | `priceInformation.defaultPriceInRobux` | Intended Price | Description |
| --- | --- | --- | --- | --- | --- |
| Skip Animation | `2132254734` | `false` | `1499` | 1,499 R$ | Skip case-opening animations. Toggle in Settings. |
| VIP | `2129926683` | `false` | `499` | 499 R$ | VIP perks and access to Custom Tag. |
| Radio | `2130628928` | `false` | `249` | 249 R$ | Play approved music from the in-game radio. |
| Custom Tag | `2130766771` | `false` | `249` | 249 R$ | Set a filtered custom overhead tag. Requires VIP. |

## Notes

- No custom icons were uploaded (`imageFile` omitted; Roblox assigned default `iconAssetId: 133448903949274`).
- `isManagedPricingEnabled: false`, `isTrialEnabled: false`, `enabledFeatures: []` on all four passes.
- No Unobtainables, Double Case-Bux, or developer products were created.
- Do not enable sales without explicit owner approval after hosted verification passes.

## Approved pricing revision

The owner set Skip Animation’s intended default price to **650 Robux**. The table above records creation-time prices. Roblox Open Cloud confirmed the stored default price is now 650 and `isForSale=false` (2026-12-20 10:18:39 UTC).


**Owner decision 2026-12-20:** launch prices are Skip Animation 399, VIP 399, Radio 149, Custom Tag 99 (see Policy Review). Roblox Open Cloud verified the approved values (399 / 399 / 149 / 99 Robux) on 2026-12-20, with all four passes off sale before and after. The verified target remained PRIVATE. See [Open Cloud before/after evidence](../Evidence/v2.3-open-cloud-prices.txt). No place was published in this pass.
