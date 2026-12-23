# Case Clicker — Live Test v2.3.3

**NOT READY FOR LAUNCH.** Published to Private Test only. No paid transactions, purchases, uploads, changes to visibility or new places. Do not seed inventory, entitlement or levels. Version 34 is the verified private publication.

**Candidate SHA-256:** `c80e280d1ba5b772fad233771a32dd7ee647f23ae3e4d68f3e2428b308b1f9b7`. **Canonical unchanged.**

## Private publish verified

- **Published v34** in Creator Dashboard with “Show published only,” Dec 20 2026 at 6:54 PM EST. Published from a byte-identical disposable copy via Studio **Publish As → Case Clicker (Private Test) → existing place → Overwrite**. Studio's optional post-publish “Release publicly” path was dismissed without continuing. Closed with **Don't Save**.
- Before (23:51:40 UTC) and after (23:55:30 UTC), Open Cloud showed **PRIVATE**, universe **10791243107**, root place **133744165255328**. Skip Animation **399**, VIP **399**, Radio **149**, Custom Tag **99** Robux; all four `isForSale=false` both times. Exact JSON: [before](../Evidence/v2.3.3-private-v34-before.json), [after](../Evidence/v2.3.3-private-v34-after.json). All **92** hosted Edit scripts matched source lengths and CRC32. Hosted Edit version 35 is not the published version number.
- Verified prior published v27 rollback file SHA `e190c2b2dc4322a8b7e02f043f1b4922851076df118124e50a2acf6825fcf3e6` (Owner QA archive, Admin and Open Again r4). This candidate does not contain the earlier owner Admin panel. Never assume place rollback rolls back player saves: v27 does not round-trip the new Daily ledger.
- **Canonical v2.2.1 not replaced.** Local candidate and canonical rehashed after the upload. No store assets uploaded, name unchanged, sales unchanged.
- [Published history](https://create.roblox.com/dashboard/creations/experiences/10791243107/places/133744165255328/version-history) · [Private Test](https://www.roblox.com/games/133744165255328) · [Client observations and log extracts](../Evidence/v2.3.3-private-v34-client-evidence.txt)

## Observed creator results

| Check | Result | Actual observation |
|---|---|---|
| Hosted join | PASS | Signed-in creator joined this exact private place in Roblox Player. |
| Normal reel and art | PASS (sample); timing target UNTESTED | With Skip off, 1 Common case was already spinning with artwork in the first screen capture, returned within 642 ms of sending the key and requesting that image. This is not first-frame latency, proof of <300 ms, or a cold-CDN test. Zebra Bow Tie ×1 at 4,557 appeared with art in the first captured reward frame. No exact reel-end or veil timing measured. |
| Owned Skip | PASS (sample) | Owned in hosted Shop; opening with Skip on produced two artwork-bearing batches without a reel. Repeated Open Again reused quantity 2, with no stale buttons in this sample. Rapid stress check not run. |
| Existing Multi-Open | PASS actions tested; FAIL layout | Existing level cap 1,052; no seeds. Open ×2 cost 5,000 Case-Bux. Two distinct result rows, Sell All Results paid 3,135, Open Again produced another ×2 receipt, individual Sell paid 2,088 without selling the adjacent row, and Keep All returned to Cases. **FAIL:** persistent blank white wings on both sides of the centered summary occupy most of the desktop width, before and after sales and on a fresh receipt. The one-item panel did not show this. Normal-mode multi-item summary and per-row Equip still UNTESTED. |
| Whole Inventory Sell All | BLOCKED on creator save | Did not liquidate the creator's pre-existing collection. Use an expendable permitted second account, with a locked control item. This is distinct from Sell All Results. |
| Daily | PASS (creator) | 0-day to 1-day streak and “Collected +2,500 Case-Bux!”; retry did not advance the streak or restore Claim. Rejoin persistence separate. |
| Shop | PASS off-sale display; purchasable quote untested | Shop indicated unavailable; all four were marked Owned, with dashes rather than stale hard-coded price quotes. All four are deliberately off sale; configured prices separately verified via Open Cloud. No purchase. |
| Get Plus | UNTESTED | Native prompt was not exercised; no purchase/entitlement changes. |
| Fabergé exclusion | PASS offline; sample no known excluded ID | Four Skip rewards and one normal reward; see exact deny-list comparison below. Do not generalize from this sample. Existing egg-stack rarity/persistence not checked. |
| VIP | PASS overhead; chat UNTESTED | Gold VIP badge drawn on the creator; chat prefix not exercised. |
| Custom Tag | PASS existing tag display; edits UNTESTED | Existing custom tag shown at join; filter, cooldown and new edit persistence not verified in this pass. |
| Radio | UNTESTED | Owned and Open Radio available. Valid/invalid submission, remote hearing and mute not verified. |
| Durable save and rejoin | BLOCKED for comparison | Left through Roblox menu. Rejoin transport succeeded in client log, but no controllable window for post-join balance, inventory, exact Tix or streak. Do not infer durable save. |
| Leaderboards | UNTESTED | Individual hosted and separate-server ranks not captured. |
| Two-account replication, non-owner denial, mute, cross-server boards and session lock | PENDING OWNER | Second account hasn't joined. No seeded accounts, no forced concurrent session. |
| Console | PARTIAL | F9 client counter initially 0 errors and 0 warnings. Local client log later had two mesh-deformer warnings; no F9 Server tab was visible. No save/lock server lines captured. |

### Follow-up evidence

- Summary failure independently traced to `TicketDeckV4.renderStage`: the batch branch returns before the parent is made transparent. The quantity stage sets the same parent to near-opaque white, and render rebuild widens it to the reel envelope while the batch content keeps its narrower width. This is not an artwork veil. Next build: clear that background before the batch branch and retest quantity → batch, both Skip and normal, followed by Sell and Open Again, on desktop and mobile. No game code changed in this pass.
- The batch drops seen were Egg of All-Devouring Darkness (76692291), Vampiric Egg of Twilight (76692831), and GGE (110706992), none of which is one of the 16 excluded Fabergé IDs. The first replaces Charles Babbage Fabergé Egg (76692101). Normal reward was Zebra Bow Tie. Offline test is the exhaustive evidence for the deny list.
- Reused existing Astra review and store workers; active model and effort were not independently attested by the worker runtime in these follow-ups. No T3.

## Remaining owner-assisted checklist

Join a fresh Roblox server (not Studio Play) as the creator in account A, then sign into a permitted non-pass-owning account B separately and use Join to get into the same server. Do not share passwords. Record test time, place version, and whether accounts are in the same server; use a different real server for the two checks that explicitly need it. Report PASS, FAIL, UNTESTED or BLOCKED separately for each row.

| Check | Result | What to do / expected |
|---|---|---|
| Normal reel + art | Pending | A disables Skip Animation in Settings, then opens a Common case as the first action of a fresh join. The reel moves immediately after the successful response; missing art uses rarity-colored tiles. Result is actionable immediately and its art is visible at reveal or follows promptly without covering controls. Note any hitch, blank tile, actual veil duration if observable, and whether this was first open of the session. Repeat on B. |
| Skip entitlement + art | Pending | A enables Skip in Settings through existing real ownership. Open then press Open Again repeatedly at an affordable quantity. No reel; only the picture can show a brief loading veil; no lost artwork, stale buttons, duplicate charge or reward. B cannot enable the pass. Do not buy or grant anything. |
| Real Multi-Open >1 | Pending | Use A's existing legitimately unlocked level only; if level is 1, mark UNTESTED. Select a quantity >1. With Skip off, the reel features the rarest result first, then the summary. Try a per-item sale, Sell All Results, Keep All in a fresh batch, and Open Again; note matching receipts, proceeds and all clicked rows settling once. Repeat with Skip on if available. |
| Inventory Sell All | Pending | Use a designated expendable account only; secure a locked control item. This command sells eligible unlocked inventory, not just selected rows. Invoke Sell All once; if confirmation is enabled accept once. One payout; locked inventory remains. |
| Daily | Pending | A and B use a due claim in Daily. Record amount/streak and attempt a second claim; no second payout. Already-claimed accounts cannot prove first redemption; mark that part UNTESTED if needed. |
| Four leaderboards | Pending | Find Cash, RAP/VALUE, Rebirths and Tix in the plaza. Start the two-minute clock after the durable save, not the click. After profile saves, confirm both accounts' eligible values/ranks as displayed. Make a visible eligible change and check it from a genuinely different server after about two minutes. Record boards individually and wait time. |
| R6, style, VALUE & equipment | Pending | Each account checks the other has R6, correct style tier and VALUE, and visibly wears/unequips an eligible item. |
| No pass perks on B | Pending | Confirm B gets no Skip, VIP, Custom Tag or Radio broadcast without actual entitlements. |
| Durable wallet, inventory, Tix & streak | Pending | Record both accounts' wallet, exact Tix, held items/quantities and streak. Leave cleanly and rejoin a fresh server. Compare each field; a displayed zero Tix is not evidence of a changed Tix write. |
| Session lock | Pending | Use only real supported Roblox clients. If the same account can reach a distinct server while its profile is still active, expect the game's session-lock kick and `load_lock_conflict`. Same-server joins, ordinary reconnects, or Roblox itself closing the first client do not prove the lock; mark BLOCKED if genuine overlap is unavailable. |
| VIP and Custom Tag | Pending | A has a gold overhead VIP tag and [VIP] chat prefix. Change to a harmless custom tag, observe filtering/length and cooldown, then confirm it survives rejoin. |
| Radio and listener mute | Pending | A uses a permitted valid audio ID (e.g. previously allowed `15930255433` if still accessible) and a non-audio ID `19398258` to check rejection. B hears Radio with mute off and doesn't with mute on. |
| Live Shop prices | Pending | On both accounts reopen Shop and check the visible value against the amount their client receives from Roblox’s product lookup, not necessarily the Creator default; off-sale or a failed/unavailable quote can produce an em dash. Do not enable sales. |
| Get Roblox Plus | Pending | Existing subscriber: control hidden. Non-subscriber: tap once to verify Roblox’s native prompt, then dismiss without purchasing. Capture blocked/unsupported responses, not a simulated confirmation. |
| Fabergé rarity/no drops | Pending | If a legitimate existing egg stack is present, verify Unobtainable and unchanged value. Ordinary sample opens must not show an egg; the exhaustive offline pool test verifies absence beyond these samples. Never seed a stack just to test. |
| Player-owned private server at 50 Robux | BLOCKED | Roblox requires public visibility; do not change Private Test. Retest regular hosted saves and global ranks using two ordinary servers. |
| Console | Pending | Use F9 → Server where exposed. Capture relevant timestamped save/lock/rank lines and errors; if the Server tab or log is not accessible, report “not visible.” Avoid exposing unrelated player handles or secrets. |

Afterward send the version, results, timings and any screenshots/logs for the release ledger. No hosted results are inferred from local Studio. Promotion requires gates, review, a verified publish/readback and a real owner checklist without failures; missing evidence stays unverified. Before any promotion, rehash canonical and make a byte-verified v2.2.1 rollback. Public release is not authorized by this test.
