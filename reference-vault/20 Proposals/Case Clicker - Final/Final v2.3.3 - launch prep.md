# Final v2.3.3 - launch prep

**NOT READY FOR LAUNCH.** Working title: **Case Game (TBD)**. Local validation candidate; not publicly released. v2.2.1 canonical was not changed. No asset uploads, sales changes, subscriptions or public visibility changes.

- Verified rollback: `Backups/Final v2.3.2 candidate - verified before v2.3.3.rbxlx`, SHA-256 `f5b2f28368f54dd80698be8791a50a46cab52140a4c8bd3a43454b83dcc260c0`, byte-compared to v2.3.2.
- Candidate: `Studio Test Build/Case Clicker - v2.3.3 validation candidate.rbxlx`, SHA-256 `c80e280d1ba5b772fad233771a32dd7ee647f23ae3e4d68f3e2428b308b1f9b7`.
- Canonical v2.2.1 SHA-256: `de4b555ac47b73382dbc75e7e923ba55ecee989d4337c7761d523eda6b4d6ecd` unchanged.
- Rebuild with `Evidence/build_v233.py`, verified rollback, Evidence, scratch output, and `--patch` in order: `Evidence/v233 support/apply_eggs.py`, `Evidence/v233 support/apply_shop.py`. Reverse patch restores original bytes; changes limited to PoolRegistry and TicketDeckV4.

## Approved item change

Decision 2026-12-20 17:41 Eastern supersedes the earlier erroneous 13 count. **All 16 audited Fabergé eggs** are Unobtainable (display tier 8); old item identity, quantity, unit/stack value, locks and equipment retained. All **73** exclusions stay outside drops/reels; remaining **57** exclusions unchanged and **74** uncertain rows retained as the owner directed. Unobtainables remains off-sale. No additions to case pools.

```
24830979 Blue Fabergé Egg
24832618 Red Fabergé Egg
24832637 Green Fabergé Egg
31149244 Golden Fabergé Egg of Hivemind
31149956 Hot Pink Fabergé Egg
76692101 Charles Babbage Fabergé Egg
76692318 Azurewrath Fabergé Egg
76692582 Ruby Filigree Fabergé Egg
102614621 Dreamweaver Fabergé Egg
102618069 Royal Fabergé Egg
110705006 Regal Dragon Fabergé Egg
152980504 Aqua Fabergé Egg of Never-ending Winter
152980562 Elegant Fabergé Egg of Fancy Times
152980754 Black Iron Fabergé Egg
152980818 Gilded Fabergé Egg of Bygone Days
153563851 Ruby Fabergé Egg of Sparkle Time
```

Before/after actual simulations used 42 million draws each and matched identically. Expected RTP remains **137.9987–138.3640% at base Luck** and **156.1639–194.6278% at cap**. Existing full slot/reel checks and save-rehydration regression passed. Detailed logs under Evidence.

## Shop

Price captions and detail use local per-player GamePass ProductInfo, cache scoped to this client, asynchronous bounded retry, refreshed on Shop reopen; unknown/unavailable becomes an em dash, never fake config price. PassConfig and entitlement/purchase rules unchanged. Optional non-subscriber Get Roblox Plus footer calls native prompt only on tap. No offered subscriber perk or MembershipType gate. See Obsidian N0374, N0378, N0369, N0733 and [Creator Hub regional pricing](https://create.roblox.com/docs/production/monetization/regional-pricing) / [Roblox Plus](https://create.roblox.com/docs/production/monetization/roblox-plus).

PASS: existing lints, luau-lsp zero new non-Roblox unknown globals and syntax errors, rbx-headless 0.6.1 --check 92/92 and all 24/24 suites with --empty --jobs 2. Deliberate controls caught fabricated Shop price or forbidden draw/reclassification errors.

Independent GPT-6.2 Astra Ultra diff review, round 1: PASS, no blocking finding. Low priority: a rejected native Plus prompt provides no UI explanation before the five-second retry guard expires. No T3 used; runtime rejected GPT-6.3 on this account.

Exact local Studio 0.751.0.7511598, 92/92 script CRC32 and length matched; clean Shop load with four em dashes (unpublished place has no hosted ID mapping), two intentionally unavailable cards, non-subscriber has Get Roblox Plus footer; zero client errors. No purchase or prompt invoked. Real regional/account price and subscriber visibility remain hosted checks.

## Private publish and live checklist

Read-only Open Cloud preflight 2026-12-20T22:45:02.964726+00:00: exact universe 10791243107 PRIVATE, root place 133744165255328, all four passes are isForSale=false at Skip 399, VIP 399, Radio 149, Custom Tag 99. Hosted Studio Edit reported version 30; this is not evidence of any v2.3.3 publication. Post-publish reads and actual published version are pending.

Roblox requires a **public** game before player-owned private servers can be enabled, so the 50 Robux/month private-server setting and real player-owned private-server runtime are BLOCKED in Private Test. Keep the private universe private; neither setting nor subscription touched. [Creator Hub](https://create.roblox.com/docs/production/monetization/private-servers). No reason to block the regular private experience playtest on paid servers.

Owner: [live checklist and exact publish steps](Release/Live%20Test%20v2.3.3.md). Do not promote canonical before exact published readback and live checklist, and then only after byte-verifying the v2.2.1 rollback. No hosted F9 logs yet.

## Store page / public readiness

[Store drafts](Release/Store%20Drafts): five name options, copy, original graphical drafts and a questionnaire worksheet. Working title stays unchanged. Public launch still needs the name, artwork/rights and exact SHA approved, accurate content-rating answers and selected launch experience/audience, with the live check and any regressions resolved. Marketplace and Trading remain out of scope.
