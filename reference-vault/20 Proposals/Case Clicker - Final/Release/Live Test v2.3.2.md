# Case Clicker — Live Test v2.3.2

**NOT READY FOR LAUNCH.** Owner-run and private only. No paid transactions, purchases, uploads, changes to visibility or new places. Do not seed inventory, entitlement or levels. Version 27 is the last previously verified publication, not evidence of this candidate being live.

**Candidate SHA-256:** `f5b2f28368f54dd80698be8791a50a46cab52140a4c8bd3a43454b83dcc260c0`. **Canonical unchanged.**

Pre-publish Open Cloud GETs verified universe 10791243107 PRIVATE, root place 133744165255328, and all four isForSale=false at Skip 399, VIP 399, Radio 149, Custom Tag 99 Robux. Hosted Studio Edit currently reports place version 29; v2.3.2 is not yet published. Post-publish privacy, prices and published version are pending the owner action.

## Owner publish (only after go-ahead)

1. Close any existing Studio place with **Don't Save**. Open a fresh copy of `Studio Test Build/Case Clicker - v2.3.2 validation candidate.rbxlx`, not Final.rbxlx and not the hosted editor. Use the SHA listed in the build note.
2. In Roblox Studio choose **File → Publish to Roblox As… → Case Clicker (Private Test)**, choose its **existing** place `133744165255328` in universe `10791243107`, then **Overwrite**. Stop if the place cannot be matched, the dialog asks to create a place, or offers public release. Do not restart unrelated experiences.
3. Send the new published version shown by Creator Dashboard → Places → Version History with “Published” filtered. Dot repeats read-only Open Cloud checks for PRIVATE and all four prices/off-sale flags before marking this slot passed. Never replace the canonical Final.rbxlx or save a stale Studio session.

[Studio Publish As guide](https://create.roblox.com/docs/production/publishing/publish-games-and-places#change-start-place) · [Private Test](https://www.roblox.com/games/133744165255328) · [Version history](https://create.roblox.com/dashboard/creations/experiences/10791243107/places/133744165255328/version-history)

## Live owner checklist

Join a fresh Roblox server (not Studio Play) as the creator in account A, then sign into a permitted non-pass-owning account B separately and use Join to get into the same server. Do not share passwords. Record test time, place version, and whether accounts are in the same server; use a different real server for the two checks that explicitly need it. Report PASS, FAIL, UNTESTED or BLOCKED separately for each row.

| Check | Result | What to do / expected |
|---|---|---|
| Normal reel + art | Pending | A disables Skip Animation in Settings, then opens a Common case as the first action of a fresh join. The reel moves immediately after the successful response; missing art uses rarity-colored tiles. Result is actionable immediately and its art is visible at reveal or follows promptly without covering controls. Note any hitch, blank tile, actual veil duration if observable, and whether this was first open of the session. Repeat on B. |
| Skip entitlement + art | Pending | A enables Skip in Settings through existing real ownership. Open then press Open Again repeatedly at an affordable quantity. No reel; only the picture can show a brief loading veil; no lost artwork, stale buttons, duplicate charge or reward. B cannot enable the pass. Do not buy or grant anything. |
| Real Multi-Open >1 | Pending | Use A's existing legitimately unlocked level only; if level is 1, mark UNTESTED. Select a quantity >1. With Skip off, the reel features the rarest result first, then the summary. Try a per-item sale, Sell All Results, Keep All in a fresh batch, and Open Again; note matching receipts, proceeds and all clicked rows settling once. Repeat with Skip on if available. |
| Inventory Sell All | Pending | Use only disposable unlocked stacks you intend to liquidate. Invoke Sell All once; if confirmation is enabled accept once. One payout; locked inventory remains. |
| Daily | Pending | A and B use a due claim in Daily. Record amount/streak and attempt a second claim; no second payout. Already-claimed accounts cannot prove first redemption; mark that part UNTESTED if needed. |
| Four leaderboards | Pending | Find Cash, RAP/VALUE, Rebirths and Tix in the plaza. After profile saves, confirm both accounts' eligible values/ranks as displayed. Make a visible eligible change and check it from a genuinely different server after about two minutes. Record boards individually and wait time. |
| R6, style, VALUE & equipment | Pending | Each account checks the other has R6, correct style tier and VALUE, and visibly wears/unequips an eligible item. |
| No pass perks on B | Pending | Confirm B gets no Skip, VIP, Custom Tag or Radio broadcast without actual entitlements. |
| Durable wallet, inventory, Tix & streak | Pending | Record both accounts' wallet, exact Tix, held items/quantities and streak. Leave cleanly and rejoin a fresh server. Compare each field; a displayed zero Tix is not evidence of a changed Tix write. |
| Session lock | Pending | Use only real supported Roblox clients. If the same account can reach a distinct server while its profile is still active, expect the game's session-lock kick and `load_lock_conflict`. Same-server joins, ordinary reconnects, or Roblox itself closing the first client do not prove the lock; mark BLOCKED if genuine overlap is unavailable. |
| VIP and Custom Tag | Pending | A has a gold overhead VIP tag and [VIP] chat prefix. Change to a harmless custom tag, observe filtering/length and cooldown, then confirm it survives rejoin. |
| Radio and listener mute | Pending | A uses a permitted valid audio ID (e.g. previously allowed `15930255433` if still accessible) and a non-audio ID `19398258` to check rejection. B hears Radio with mute off and doesn't with mute on. |
| Console | Pending | Use F9 → Server where exposed. Capture relevant timestamped save/lock/rank lines and errors; if the Server tab or log is not accessible, report “not visible.” Avoid exposing unrelated player handles or secrets. |

Afterward send the version, results, timings and any screenshots/logs for the release ledger. No hosted results are inferred from local Studio. Promotion requires gates, review, a verified publish/readback and a real owner checklist without failures; missing evidence stays unverified. Before any promotion, rehash canonical and make a byte-verified v2.2.1 rollback. Public release is not authorized by this test.
