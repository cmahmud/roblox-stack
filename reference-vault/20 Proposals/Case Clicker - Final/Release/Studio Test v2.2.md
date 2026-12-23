# Studio Test v2.2

- Date: 2026-12-20. Studio build 0.751.0.7511598.
- Tested byte-exact disposable copy of canonical v2.2, SHA-256 `e4eeebccfe83dae23dfdd24dd8a4b5c9452910afd91a2b2c8e0627a6ca183163`. Official local Studio MCP, no T3.
- Requested place: **Case Clicker (Private Test)**, universe 10791243107, place 133744165255328. It was opened and inspected read-only. Studio logs report `IsTeamCreate: true`; [Roblox documents Team Create autosaves](https://create.roblox.com/docs/projects/collaboration). Did not sync edits, commit drafts, save, change Team Create, or publish. Ran functional checks in the exact disposable local file instead.

| Check | Result | Evidence |
|---|---|---|
| All scripts by UTF-8 byte length and CRC32 | PASS locally, BLOCKED in private Edit | 90/90 exact, no extras; [readback](../Evidence/v2.2-studio-source-crc32.json) |
| Clean one-player boot | PASS locally | R6, 10,000 initial wallet, zero Server LogService errors; [boot](../Evidence/Studio/v2.2-local-boot.jpg) |
| Real configured ownership | PASS for direct read-only Roblox ownership lookup on the actual creator in the private place | Skip, VIP, Radio and Tag each true; no activation or purchase. End-to-end v2.2 real-owner benefits **BLOCKED** by Team Create autosave; local v2.2 correctly has no eligible passes (unpublished game ID 0). |
| Old QA attributes and grant endpoints | PASS locally | On Server, both retired ServerStorage attrs had no effect on four false entitlements; removed both attrs after test. Neither equip-grant BindableFunction existed. Headless verifies retired commands/seed inputs cannot grant. |
| Equip | PASS locally | One natural Common reward, Extinct Egg of Dino On Ice, earned for 2,500 Case-Bux. Reward Equip showed Unequip and server avatar contained WallEgg. [Equip](../Evidence/Studio/v2.2-earned-equip.jpg) |
| Respawn | PASS locally | New R6 character, WallEgg attached again, no Server LogService errors. [Respawn](../Evidence/Studio/v2.2-respawn.jpg) |
| VIP, Custom Tag, Radio and Skip actual perks | BLOCKED in exact v2.2 hosted context | Direct ownership passed; no substitute/fake entitlement. Local [off-sale shop](../Evidence/Studio/v2.2-off-sale-shop.jpg). |
| Studio local 2-player shutdown | PASS for both synthetic final saves/lock releases; direct BindToClose save with active players not exercised natively | Server & Clients launched with 2 players; Server Output pane was not accessible separately through MCP; authoritative server file log read before and after End Session. Both player removals flushed to memory before BindToClose, so BindToClose correctly had zero profiles left. Headless additionally covers active-profile flush. |
| Live 2-account shutdown and owner approvals | NOT RUN / REQUIRED | Cannot be inferred from negative UIDs and in-memory receipts. |

## Native two-player shutdown log (UTC)

```
09:31:47.236Z [PlayerData] event=save_ok bytes=865 releaseLock=true saveSeq=2 storage=memory studioTestUser=-1
09:31:47.238Z [PlayerData] event=save_ok bytes=865 releaseLock=true saveSeq=2 storage=memory studioTestUser=-2
09:31:47.238Z [PlayerData] event=bind_to_close_start timeoutSec=5 total=0
09:31:47.239Z [PlayerData] event=bind_to_close_done failed=0 saved=0 timedOut=false total=0
```

No cloud DataStore keys were written by the synthetic profiles. **NOT READY FOR LAUNCH.**
