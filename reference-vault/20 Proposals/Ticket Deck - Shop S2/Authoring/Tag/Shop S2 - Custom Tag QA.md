# Shop S2 · Custom Tag editor QA

Applies to the local visual prototype only. The tag never goes to another player, chat, a live nameplate, or the server. It does not create an entitlement. Future public user-entered text requires appropriate Roblox filtering and server-side validation.

## How to use it

1. Open **Shop → Gamepasses → Custom Tag**. A local, fictional HarborGuide avatar previews the tag, username and gold RAP. The blocky figure and lake are native UI pieces, independent of a network, 3D character fetch or public player identity.
2. Edit 1–12 ASCII letters, digits, spaces, hyphens or underscores. Malformed input is not saved. Use drag or tap in the saturation/value field and vertical hue strip, choose a swatch, or type a six-digit hex color with or without #. The color chip and sample update immediately.
3. **Solid** preserves the base color. **Chroma** cycles the spectrum in eight seconds. **Prism** sweeps a bright ribbon through neighboring hues. Reduced motion shows the base color instead of moving highlights. The mode remains available when motion is re-enabled.
4. Previewing is free. Applying the local customization requires the existing simulated VIP and Custom Tag ownership, in that order. The draft survives those two dialogs and reflow. Back without applying discards the edit; reopening after applying restores the local selection during this client session.
5. Camera/screen rotation and leaving the editor release pointer capture. Color drag uses on-screen bounds after scaling; underlying scroll is suspended while dragging. The interaction tests include focus loss and rotation mid-drag.

## Detached verification

The focused test runs tag logic against S1 and the second test runs the combined S2 view and S2 tag patch against the isolated local Shop model. The latter passed 45 measured logical width/height and scale combinations (15 canvas sizes × 90/100/115%). It covers desktop, tablet, portrait and landscape fixtures, 3,330 synthetic activations and 3,420 logical panel checks. A negative control removing the malformed-color guard failed by entering Preview, as intended. These are test-double checks, **not** graphics, touch hardware, actual Studio or sound evidence. See tag-integrated-test.json for hashes and the negative control.

Live review selectors: TagInput, TagHex, TagHue, TagSV, TagSolid, TagChroma, TagPrism, TagSwatch1–6, TagApply, TagBack, PreviewConfirm. Diagnostics ShopTagValid, ShopTagHex and ShopTagMode describe the private editor only. The picker should be checked at full and compressed widths against the native keyboard and scrolling surface.
