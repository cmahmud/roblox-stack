# Shop S1 · preview state and checks

**Local visual state only.** Make one `ShopModel.new()` per player GUI session. Reuse it through tab switches, closing, reopening and resizing. A new instance clears all owned badges, applied tag samples, timer and code history. No gameplay, inventory, wallet, purchase prompt, server call or saved data is connected.

## What the screens can show

| Gamepasses | Launch concept (Robux) | Proposed regular (Robux) |
|---|---:|---:|
| Skip Animation | 1,499 | 1,999 |
| Unobtainables | 499 | 800 |
| VIP | 499 | 800 |
| Double Case-Bux | 249 | 400 |
| Radio | 249 | 400 |
| Custom Tag | 249 | 400 |

All prices are illustrative, not prices previously charged. Unobtainables is a chance in eligible cases, not a guaranteed item. Double Case-Bux is described in terms of clicks only, not sales or rebirth. 

- **Boosts:** 15 minutes for 15 Robux or 30 minutes for 25 Robux. Two previews, 15 then 30 minutes with 5 minutes elapsed, leave 40 minutes at the same displayed 2×. The timer tracks one end time, not an active multiplier.
- **Case-Bux:** 19 / 49 / 99 / 249 / 499 Robux. Sample amounts in the same order: 1,000 / 3,000 / 7,000 / 20,000 / 50,000. These are layout fixtures, not proposed exchange rates. No balance is touched.
- **Redeem Codes:** PIER → Pier Pennant, BLOOM → Blossom Trail. The names are cosmetic-only samples, neither inventory rewards nor actual promotional codes. Repeating a valid code shows an already-tried message in the current preview.

## Connecting the view

Use `ShopModel.tabs`, `.passes`, `.boosts`, `.packs`, and `.byId` for frozen catalog data. Each item has id, name, description, section, kind and price. Passes add regular, Custom Tag adds requires, boosts add seconds and packages add amount.

1. Call `s:preview(id)`. Read `.ok`, `.status`, `.message` and `.product`. Reject owned passes or a tag without VIP. For a boost, `.remaining` and `.projected` are seconds at preview time.
2. Keep the original returned table. Pass that exact table to `s:confirm(receipt)` or `s:cancel(receipt)`. Closing a preview should cancel it. A newer preview supersedes all older ones. Copies, replays, cross-session confirmations and cancelled previews cannot mutate the model.
3. Draw owned badges from `s:owns(id)`. Read `s:remaining()` and format with `ShopModel.clock(seconds)`; hide the active indicator at zero. Display time, not a per-frame decrement. Preview, confirm and remaining optionally accept the same monotonic time source in seconds; the default is os.clock().
4. Anyone can try `s:previewTag(text,hex,chroma)` on their own screen. `s:applyTag(...)` requires both simulated VIP and Custom Tag. Default `s.tag` is VIP / FFCC63 / solid. Offer swatches from `ShopModel.colors`; tags accept 1–12 ASCII letters, digits, spaces, hyphens or underscores. Keep RichText off. This validation is **not** text moderation and the preview must never be broadcast.
5. `s:checkCode(input)` is non-consuming. `s:redeem(input)` changes just the local used flag. Follow `.status`: valid, redeemed, invalid, empty or used. Whitespace around a code and letter case do not matter.

## Evidence

From this folder run `python3 -B test.py` with the existing project headless CLI. The runner wraps the exact module and its Luau fixture in an isolated empty simulation. **3,136 assertions passed**, including 1,024 mixed extension, cancellation and replay events. Five deliberately broken versions failed as expected: price change, missing VIP gate, restarted timer instead of an extension, invalid receipt acceptance and repeat-code acceptance. These expected failures are test sensitivity checks, not product failures. See `Shop S1 - model checks.json` for per-case source hashes and logs.

This proves only the client preview model. It does not verify GUI hit targets, animation, audio, Studio performance or production policy compliance.

Model SHA-256: `463bd0aaac1eb038b23e46e53204d69bbe9685034f2bee2650bd134c904c94dd`.
