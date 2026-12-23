# L8 · Native catalogue assets

Unpublished review only. Restoring the one changed catalogue client yields the original L7 bytes. L7, RAP records, gameplay, and the six existing temporary wear IDs are unchanged. See [[Ticket Deck - Live Catalogue L7/L7 - Catalogue integration and RAP provenance]].

## What Roblox returned
- Used Roblox Creator Hub's [documented asset thumbnail endpoint](https://create.roblox.com/docs/cloud/reference/domains/thumbnails#v1-assets), 52 bounded batches, 150×150, anonymous, exact verified Roblox asset IDs only. No images or meshes copied. `Completed` is Roblox's status, not per-card visual or mesh proof.
- Of 2,573 exact verified IDs, 2,572 Completed and one Pending: Ceremonial Guard of the Archduke of the Federation (335133696). A subsequent single check stayed Pending and identified a generic unavailable image response. The 71 unresolved historical references are excluded from the place.
- L8 wires 2,509 exact [native thumbnail references](https://create.roblox.com/docs/projects/assets#rbxthumb) to the catalogue, including Ban Hammer. This place keeps 63 identified collaboration items as searchable metadata pending review, a project choice rather than a Roblox API denial. This is not a complete rights clearance. The one pending item is clearly labeled and never shows the generic unavailable image. The CSV records both provider and project status.

## Models and wear
- This review does not import meshes, equip any additional item, enable gear, or grant real Roblox inventory. Original local Studio wear behavior stays unchanged.
- Roblox's [Studio glTF export](https://create.roblox.com/docs/art/modeling/gltf-export#permissions) excludes Avatar Marketplace assets. [Unpublished Homestore mannequins](https://create.roblox.com/docs/marketplace/homestore) are a distinct supported path for reference previews. Native 3D preview availability beyond pretested samples is not established here. Neither image load nor 3D preview demonstrates account ownership or permission to award collectibles.

## Build and check
- Place: `Ticket Deck v4 - Live Catalogue L8 Thumbnail Release Review.rbxlx`
- L8 SHA-256: `551bd6a01adc4b34ac3935195dc099b84504029ad5c510636977270ec960090c`
- L7 rollback SHA-256: `0fa5ab912534bc5b998c3c870635f17b00d65d72723bdf07a13d50e2fa5fd4df`
- The XML is a surgical catalogue client replacement; the inverse is byte-for-byte. See the copied fixture report if provided. No live Studio Play result is claimed by this offline note.

## Verified offline checks
- Independently compiled 55/55 scripts. A separate test of the actual catalogue entry and Verify handlers using UI doubles exercised all 161 pages (maximum 16 mounted cards), desktop, phone portrait and short landscape, exact-ID/type mismatches, pending and held states, and late loading. Official Studio was left in the previous build; L8 live rendering remains unverified.
- An isolated six-item R15 mannequin patch passed detached compile and an offline lifecycle/attachment fixture, including native weld and rigid-constraint branches. Proposal only: not merged into L8, not live-tested. It distinguishes preview from wearable access and does not change character, inventory, or permissions.
