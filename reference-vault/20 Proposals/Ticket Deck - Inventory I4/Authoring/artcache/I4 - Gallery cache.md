# Inventory I4 · gallery artwork

## What changed

I3 placed a live ViewportFrame and camera in every bound item. Our seven mock accessories use 6, 9, 30, 18, 11, 17 and 16 authored Parts respectively. Browsing I4 uses **one local image** shared by the virtualized cells. No camera per unselected item; no per-frame pixel writes, downloads or new Roblox uploads. A selected tile, its action preview and the transient inspector still instantiate real ViewportFrames. A recycled slot retires its live selection before returning to the spare pool. The Cases previews and rewards are untouched.

We baked **the actual Part geometry from the local itemView fixtures**, not screenshots or catalog assets. The offline renderer intersects rays against the same oriented boxes, cylinders and ellipsoids, using the same 22° lens, object offsets and rotations. Native Roblox shading is approximated with a warm key, soft ambient, contact darkening and highlights. These are geometric plates, **not identical pixel captures of Roblox rendering**. All seven opaque bounds agree with I3's measured viewport bounds to within 0.002 of the normalized square. The framing fits the measured opaque silhouette, including the cap brim, visor temples and lantern loop, rather than stretching a texture.

The 1008 × 432 RGBA8 atlas has seven columns of 144 × 144 cells, each baked at 4× supersampling per axis. Row 1 is the original paint, row 2 the shaded undercoat, row 3 the tint mask. The first seven mock records use row 1, and the colorways combine rows 2 and 3 with their I3 Color3 pigments. Separating alpha weights preserves partial edge coverage. Rows share a GUI content reference, not one image allocation per card. The raw pixel count is **1,741,824 bytes (1.661 MiB)**, *not* measured client memory or GPU residency. The embedded payload is 94,960 bytes zstd, 126,616 base64 characters. No runtime dependency on Python, Blender, files, uploads, new permissions or a remote service.

## Failure and measurement controls

The gallery lazily builds once, on first browse. On decode, allocation, write or Content binding failure it frees temporary image state and uses the live renderer. The GUI's destruction releases its atlas. Opening and closing inventory does not rebake. A data-only test without rendering cannot prove native visual parity.

In Studio Play, on the client's TicketDeckV4 ScreenGui:

- **InventoryLiveArt** true: force the live gallery with the same improved framing; false or unset: use cached plates if available.
- **InventoryHideArt** true: hide gallery artwork for profiling; false or unset: recover the selected mode.
- **InventoryArtMode**: cached, live, hidden or fallback. **InventoryAtlasError**: diagnostic on fallback. **InventoryAtlasBuilds**: 1 when the atlas exists, otherwise 0. **InventoryAtlasBytes**: raw pixel bytes for the current resident atlas, otherwise 0. Inspect each visible Item# → Stock → Accessory's Artwork attribute for exceptions, e.g. a selected live tile.
- Compare normal cached browsing, all-live, no art, paused effects, controlled scrolling, and closed inventory in the **same foreground Play viewport without recording**. Do not attribute a background 15 fps throttle to inventory or infer actual FPS from detached checks. After warming this comparison, the atlas remains allocated across live and hidden profiles to avoid introducing repeated initialization costs.

## Evidence and regeneration

- I3 source SHA-256: c3da9ffb060575b2bca428326e24b0eaa9947a3224418675451bbcbbb53a7eb1.
- Raw uncompressed RGBA SHA-256: 8110e8bcfd12be0354b2d6640caa8da38b46c8e4808ec1236f129d3842d0e745.
- Decoded all strips, checked nonempty alpha, transparent gutters, exact byte count and digest. Maximum variant/base composite coverage difference **0.004168** on a 0-to-1 alpha scale.
- Headless synthetic adapter tests: 336 fixtures × 7 preview sizes × 3 paths = 7,056 binds over 40 recycled slots. Covered original vs recolor, live selection, independent inspection, live/hidden/cache mode transitions, budget denial, binding failure, cleanup and no repeated allocation. One simulated texture write per successful build. This is a controlled API mock, not a native performance or screenshot test.
- To reproduce in an isolated source directory, use dump.luau (polygon fixture and camera inputs only) with rbx-headless --empty to emit scene.txt. Run bake.py with Python 3.14+ and NumPy. Check atlas.json and plates.png; the raw preview's lower two strips are not intended to appear alone. Recheck artcache.py's payload hash guard and verify.py if deliberately changing the fixture or compressor. Run python3 verify.py <path-to-I3-client.luau> with rbx-headless on PATH. artcache.py's apply(s) returns merged source; it does not overwrite the original. Never run downloaded files as fixtures.
- Re-bake if the fixture geometry, lens, original C/white/ink paint, pigment weights or camera changes. This adapter is local mock UI only, not authorization to use catalog textures, original game assets or production services.

Official API references: [EditableImage](https://create.roblox.com/docs/reference/engine/classes/EditableImage), [EncodingService](https://create.roblox.com/docs/reference/engine/classes/EncodingService), [CompressionAlgorithm](https://create.roblox.com/docs/reference/engine/enums/CompressionAlgorithm).
