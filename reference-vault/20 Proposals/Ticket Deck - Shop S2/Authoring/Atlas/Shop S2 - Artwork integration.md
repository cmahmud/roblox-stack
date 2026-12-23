# Shop S2 · local artwork integration

Scope: a local, mock-only Studio prototype. No artwork upload or marketplace dependency. This is not an entitlement, and it is not a production asset-persistence claim.

## Why it survives a new session

The place carries compressed pixel data in the existing Ticket Deck LocalScript. It does **not** serialize a live `EditableImage` or an object ID. The first illustrated control of each Play session decodes the bytes and creates one shared, session-local texture; later controls reuse it with their own source rectangles. Four-pixel clear margins on **each** side isolate neighboring art. The renderer takes no input and schedules no animation work. A live instance participates only in the session that created it.

- [EncodingService](https://create.roblox.com/docs/reference/engine/classes/EncodingService) handles Base64 and Zstd.
- [EditableImage](https://create.roblox.com/docs/reference/engine/classes/EditableImage) receives a full straight RGBA buffer. The diagnostic reads back every byte once, not on every view update.
- [ImageLabel](https://create.roblox.com/docs/reference/engine/classes/ImageLabel) binds the object via `Content.fromObject`, each label using `ImageRectOffset`, `ImageRectSize` and Fit.
- The transport ledger records crop, sampling and RGB565 handoff. The atlas packer preserves the **resulting** 16 local PNG sprites byte-for-byte in RGBA; this does not imply the resized art equals the original full-resolution generation.
- If decode, allocation, writing or binding fails, affected controls fall back to the prior native vector artwork, not blank controls. This is a degraded state, not artistic success.

## Rebuild offline

With the generated files in `input/`, and Homebrew Python 3.14 with PIL available, run `python3 -B build_atlas.py` then `python3 -B test_atlas.py` inside this folder. The test uses the pinned local `rbx-headless` for detached service doubles; it does not open the place or substitute for actual Play. `atlas.json` contains atlas dimensions, hashes, guard size and all source rectangles. `atlas-qa.json` describes the isolated check. Do not link a temp-directory image from the place; integrate `ShopArt.luau` as a block and call `ShopArt.observe(sf)` to enable diagnostics.

## Studio verification to record separately

1. Save the local S2 place and close the document. Reopen the same file, start fresh Play, inspect all four sections and a compact product window. Repeat mobile emulation. No live asset upload is needed.
2. On `SafeCanvas`, check `ShopArtState=Ready`, `ShopArtReadback=Exact`, `ShopArtFallback` empty, and `ShopArtDigest` matching the packed RGBA digest in the manifest. The digest identifies the bundled payload; readback compares runtime texture bytes with the payload.
3. `ShopArtMounted` / `ShopArtBound` aggregate successful image bindings by distinct key in that Play session. They are not visible-icon counts. Check all 13 product keys. Auxiliary art (`redeem`, `gift`, `owned`) may be conditional.
4. Inspect real screenshots for correct crops, no neighboring bleed, legibility, mobile scaling and contrast, including black/silver and gold products. A successful pixel readback proves texture contents, **not** presence on-screen.

