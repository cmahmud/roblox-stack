# Accessory Catalogue A3 — Native integration contract

A3 is an unpublished, private Studio test. It is not a release or an asset-rights grant. Keep A1, the shop, economy, cases, rarity and playable originals intact. Use one Studio operator; do not export meshes, scrape asset contents, make purchases, start Marketplace or Trading, or invoke third-party gear scripts.

## Five verification candidates

| Role | Roblox listing | Existing metadata evidence |
| --- | --- | --- |
| Limited | [Valkyrie Helm](https://www.roblox.com/catalog/1365767) | ROBLOX User 1; Hat; Limited |
| Limited U | [Black Iron Horns](https://www.roblox.com/catalog/628771505) | ROBLOX User 1; Hat; Limited U; can be off sale with resellers |
| Rare off-sale | [Workclock Headphones](https://www.roblox.com/catalog/172309919) | ROBLOX User 1; Hat; off sale, no measured scarcity |
| Historical gear | [Ban Hammer](https://www.roblox.com/catalog/10468797) | ROBLOX User 1; Gear; reference metadata only, never load gear or code |
| Classic hat | [The Classic ROBLOX Fedora](https://www.roblox.com/catalog/1029025) | ROBLOX User 1; Hat; Limited |

Paper Hat (10476359) and Nerd Glasses (11884330) are separate documented Merch Booth samples. Creation dates are not release dates. Historical RAP is neither guaranteed current nor an in-game valuation. Record the endpoint and UTC observation for each fresh read; do not relabel an archived value as live.

## Capability and permissions gates

- Metadata: targeted [MarketplaceService:GetProductInfoAsync](https://create.roblox.com/docs/reference/engine/classes/MarketplaceService#GetProductInfoAsync), verify creator is User 1, asset ID and declared type. Maintain separate Limited, Limited U, primary availability and reseller fields; do not infer one from another.
- Thumbnails: Roblox documents [native rbxthumb URIs](https://create.roblox.com/docs/projects/assets#asset-uri). A rendered image proves availability for that session, not permission to scrape, cache outside Roblox, re-upload, redistribute, equip, or create a drop. Separately check image load, visibly verify content, and report exact item and scope.
- 3D: Roblox documents [unpublished Homestore reference mannequins](https://create.roblox.com/docs/marketplace/homestore#customize-homestore) and [Merch Booth try-ons](https://create.roblox.com/docs/resources/modules/merch-booth#avatar-assets). Use a private preview mannequin and explicit item action, a type allowlist, and [AssetTypeVerification.Always](https://create.roblox.com/docs/reference/engine/enums/AssetTypeVerification). Verify attachments plus visible fit separately on R6 and R15; support for HumanoidDescription on both does not guarantee the asset fits both. Do not alter the active player's character or ownership.
- Gear: plain metadata record only. [Roblox Support distinguishes Gear](https://en.help.roblox.com/hc/en-us/articles/203313630-What-is-Virtual-Gear) from avatar accessories, and many gear items cannot be brought into experiences. Do not bypass failed validation.
- Publication and simulated rewards: technical load is not clearance. Review [asset privacy](https://create.roblox.com/docs/projects/assets/privacy), [Roblox Terms](https://en.help.roblox.com/hc/en-us/articles/115004647846-Roblox-Terms-of-Use), and item-specific permissions before expanding scope. Any future paid-random functionality requires separate review of [Roblox paid random items](https://create.roblox.com/docs/production/monetization/paid-random-items). No official item is added to case pools or assigned playable ownership in A3.
- Scaling: use slim metadata rows, fetch live only for eligible requested records, bound concurrent requests, deduplicate in-flight requests, allow stale data to remain clearly labeled, honor service throttling, and avoid fetching 3D until requested. Keep only the selected mannequin and dispose of stale results when switching selection or closing. Do not assume authorization for bulk external harvesting.

## What counts as verified

Record per item and rig: source identity, observed thumbnail, mounted accessory and attachment, visible positioning in front/three-quarter, resize and cleanup after close. Desktop and mobile emulator are separate coverage. A compiled place or an engine log does not by itself establish visual fit. Record Blackglass Lantern full fit separately in the actual Inventory inspector. Confirm a single Studio process and restore the prior safe state. Keep video evidence private and do not export source assets. Results belong in a separate dated Studio evidence note.
