# Shop S1 · view and detached checks

**Boundary:** Shop S1 is a local preview alongside Inventory I4. No Marketplace prompts, remote events, live entitlements, public label edits, wallet changes, odds updates or persistence originate in the view. Close the Play session to reset all local preview state. The parent decides whether Studio can mount this view.

## How to review

1. Select **Shop** from the Ticket Deck. The wide layout presents Skip Animation above a single shelf of the other five passes. Smaller layouts reflow into finger-sized rows; the proposed pricing notice and any post-action feedback stay visible when scrolling. The green price opens a preview, not a Roblox purchase prompt. Choosing Cancel never changes preview ownership.
2. Try **Custom Tag** before VIP. Edit the local sample with up to 12 letters, digits, spaces, hyphens or underscores. Preview color or Chroma. The action explicitly changes from Preview VIP to Preview Custom Tag to Apply preview, and each pass needs its own confirmation. No edit is shown in public chat. Reduced motion leaves the chosen static swatch visible.
3. Try 15 minutes under **Boosts**, wait ten seconds, then confirm another 30 minutes. The remaining time should be about 44:50. The tab shows a countdown while browsing other sections. Closing the panel stops animation work but time still elapses on the single local clock.
4. Preview each **Case-Bux** pack. The package amount is illustrative; the wallet must not change.
5. In **Redeem Codes**, type a wrong code, then try PIER and BLOOM. Each cosmetic can be previewed once per session. The buttons populate the editable field; pressing Enter also submits. Ownership and cosmetic outcomes are illustrative only.

## Integration

- View source SHA-256: `c9dea64df8010a332de25f342c6109fe0749b8ac7ba834bae596680fea7d2f67`.
- `ShopView.luau` returns a mount function taking the I4 host context, preview model and art provider. Reuses I4's geometric paper, Source Sans/Oswald family, touch-safe host, and parent audio/motion settings. The paper is a shared asset; the Shop doesn't load linked artwork from the network.
- Use the host's `show/hide/reflow/back` surface protocol. The selected section and scroll position survive product previews and reopening. One RenderStepped listener exists only while visible. It updates countdown text on second boundaries, not by rebuilding controls. Chroma is sampled at most 20 times a second and respects reduced motion.
- Landscape reserves the top-right player-list lane, moves Close to the left and leaves native movement controls at the sides. On small displays the swatch strip can split around a dedicated Chroma control.
- Diagnostics on the local ScreenGui: ShopS1State, ShopS1Tab, ShopS1Product, ShopS1Owned, ShopS1BoostRemaining, ShopS1CodeStatus. No tag text is emitted by these diagnostics.

## Detached evidence, separate from Studio play

Run `python3 -B test_ui.py` inside the ui directory, with sibling `logic/ShopModel.luau` present. The runner uses the project-pinned local rbx-headless CLI against a synthetic event/geometry host. No world, assets, real game services or live monetization are loaded. The detached evidence JSON includes a deliberately incorrect dock-visibility mutation, which should be rejected.

15 safe viewport sizes × 90/100/115% = 45 combinations. Sizes: 1223×559, 389×704, 749×331, 320×490, 568×268, 768×868, 1194×755, 1920×1012, 3840×2100, 944×486, 844×390, 1024×600, 1450×730, 480×850 and 667×306. The runner checks nominal bounds, ownership gates, local fields and rotation, reduced-motion color, click handling, cancellation, replayed confirmation, clock extension/expiry, mock pack previews, invalid/used codes and cleanup. All 45 passed. A stricter player-list check initially exposed right-side overlap at 667×306 at 90% scale. The final header stays single-row with leading Close on all short landscape screens. The rerun passed 3,480 right-lane comparisons and 20 scroll/drag scenarios across the matrix.

**Limits:** These are repeated assertions over logical rectangles and synthetic inputs, not 45 actual devices or a rendering benchmark. The fixture cannot validate screen pixels, overlays drawn by Roblox, device keyboards, physical touch, audio, frame times, or the art provider. Use the single Studio owner's live captures and trace for those observations.
