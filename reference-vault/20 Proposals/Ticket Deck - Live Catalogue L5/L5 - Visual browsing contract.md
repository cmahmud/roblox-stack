# L5 · Marketplace-style catalogue browser
18 December 2026 · Focused catalogue-only refinement requested by Mahmud.

## Visual reference and decisions
[Roblox's official Marketplace screenshot](https://en.help.roblox.com/hc/article_attachments/14471759042196) makes item art the dominant shape, with a search box above filters and a plain item title below each thumbnail. Use this familiar discovery pattern, not the Roblox logo, copy of the website, prices, or real buying affordances. Retain Case Clicker's world/HUD and no-fake-data boundary.
- Impeccable Operate/clarify/compact-layout guidance: prioritize scanning, fixed type steps, contrast, clear timeouts and keyboard/touch focus. Let native art carry the interest. Avoid nested cards, filler, gradients and decorative motion.
- Use a responsive grid with bounded mounted cards. A readable title is separate from the compact status badges and clearly tagged availability. Preserve Native Roblox Live and Local Index/where possible exact search and true pagination without auto-advancing a provider cursor.
- On eligible verified official IDs, use native thumbnails only, lazy per mounted view with a finite budget. No raw asset files, gear models/scripts or extra provider verification per card. Pending/unavailable/reference is a factual artwork state, not a fabricated substitute.
- Limit market classification and availability to what the source proves. Limited, Limited U, and Off Sale are distinct facts; reserve OFF SALE for explicit primary-sale evidence and leave separate reseller state intact. “Admin ref” is a curated historical reference, never inferred from Gear or Off Sale.
- Ban Hammer #10468797: historical admin-associated Gear, metadata only; don't call it staff-only or offer wear. Named tablets #98253569/#97886188/#99254437 are contest prize Gear, not “admin-only.” Black Iron Domino Crown of Interns #264611665 and Intern Racing Chair 2014 #169602388 are staff-program references, not permissions. Eggmin #383223827 is an event reference, not staff ownership proof.
- Well-defined current-character Wear continues to require existing exact ID/type/creator verify and unchanged server allowlist. No drops into inventory, ownership claims, RAP, real purchases or publication.

Sources: [Marketplace navigation](https://en.help.roblox.com/hc/en-us/articles/203313300-The-Marketplace), [Limited vs Limited U badges](https://en.help.roblox.com/hc/en-us/articles/203313310-Trading-on-Roblox), Obsidian L2 official coverage/RAP, L3 import evidence and L4 exact family matches. L4 verified baseline: `68dfe5daadfdeb9bde7e753f21e6b2e52d28efcfb5c74bc7db9dc682328b91bc`.

## Accessibility review
Calculated contrast from the actual L5 tokens: Limited 6.99:1, Limited U 8.15:1, Off Sale 7.41:1, Admin reference 8.35:1, Staff 7.60:1, Prize 8.14:1; thumbnail fallback 5.48:1 and active-button white on blue 5.57:1. Each badge includes literal wording; hue is not the sole cue. Independent source review flagged up to three rows on narrow phones, first-card visibility in landscape, and list-position restoration after inspection. Verify each against the final variant, not the first draft. This source evidence is not a visual Studio playtest.

## Packaged test build
[Marketplace Catalogue L5 Review 3](Studio%20Test%20Build/Ticket%20Deck%20v4%20-%20Live%20Catalogue%20L5%20Review%203.rbxlx) SHA-256 `6ad6af063c2b5f9a84a80eef74fdcf9ca289dce1a73abc7f091f9e5aac88c089`. All 46 scripts compiled. The byte-level inverse reproduces exact L4 by replacing only the catalogue client. Dataset stays at 489 IDs. At most 16 thumb cards mount. L5 restores scroll on return, compacts short landscape, reserves three badge rows where necessary, and uses a single-column extreme-width fallback. Existing L3 playtest was not changed. Native desktop/mobile verification of this L5 revision remains to be run after the owner hands over Studio.

- Detached Review 3 fixture passed: 489 references across 31 local pages; 16 grid-card mounts; first/second live slices preserve all 30 rows; tested traits include exact metadata, deny Gear/known-branded/classic-face thumbnails, three chips on a 320 px phone, title and first badge at 749×331, and a scoped Back scroll restore.

## Native Studio QA · 18 December 2026, 23:47 UTC
- Mahmud approved switching. One Studio instance, exact L5 Review 3 loaded. Closed only the disposable L3 playtest without saving. No publication, asset uploads or state-changing Wear requests.
- Desktop verified: 489 matches / 31 pages, at most 16 cards; five distinct native thumbnail artworks visibly loaded with fallback gone. Dominus gave 19 across two pages. Limited 251, Limited U 85, Off Sale 456. Off Sale is primary-sale metadata, not a resale claim.
- Admin refs displayed Ban Hammer as Off Sale + Admin reference, Gear only with no thumbnail or wear. Plad's ROBLOX Tablet showed Limited U + Off Sale + Contest prize on one card, also Gear metadata only.
- iPhone 17 Pro official emulator: portrait two columns, actual native artwork and readable text; no header/search overlap. The Studio viewport clipped the bottom of the simulated frame, so portrait footer was not visually verified. Landscape four columns, 251-result Limited filter and working tap-through to 8-Bit Clockwork Shades title/ID/saved primary-sale detail. Lower detail actions and mobile Wear not verified; no physical handset test.
- Restored the Current device desktop view, focused Client Play, Local Index All and empty query at 489 matches page 1/31. Handed control back to Mahmud.
