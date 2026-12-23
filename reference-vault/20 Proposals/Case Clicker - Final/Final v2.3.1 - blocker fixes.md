# Final v2.3.1 - blocker fixes

**NOT READY FOR LAUNCH.** This is a separate local validation candidate. The canonical Final.rbxlx remains v2.2.1 and was not replaced. No games were published, no assets were uploaded, no passes were put on sale, and no hosted player or rank data was modified.

## Exact files

- Verified v2.3 backup: `Backups/Final v2.3 candidate - verified before v2.3.1.rbxlx`, SHA-256 `d6a4337528809ae8598ed54438b5ee1a2f68bbcd15245769e082a836919e8930`.
- Local v2.3.1 candidate: `Studio Test Build/Case Clicker - v2.3.1 validation candidate.rbxlx`, SHA-256 `48a87113727decd9e1aa3aa5a7fc3be8b975e0dbe1bd4437ac099f0c3ecebad6`.
- Untouched canonical v2.2.1: `Studio Test Build/Case Clicker - Final.rbxlx`, SHA-256 `de4b555ac47b73382dbc75e7e923ba55ecee989d4337c7761d523eda6b4d6ecd`.
- `Evidence/build_v231.py` uses the byte-verified backup with `--base`, existing Evidence directory with `--evidence`, a temporary absolute directory under `/private/tmp` with `--out`, and repeated `--patch` arguments pointing to `Evidence/v231 support/` in this order: `brands.py`, `v231_actions.py`, `apply_art.py`, `v231_gap.py`, `v231_ranks.py`. The builder verifies that reversing script replacements restores every original byte; no world, UI instance props, place metadata, price, daily amount, sales flag, or whitelist edits.
- `Evidence/v2.3-to-v2.3.1-blocker fixes.diff`, `Evidence/v2.3.1-candidate-place_sources.luau`, CRC32/length manifest, and SHA256SUMS include this exact candidate.

## Fixes and automated evidence

| Requirement | What changed | Result |
| --- | --- | --- |
| Mixed result presses | Receipt-bound FIFO keeps rows mounted, processes each eligible action in arrival order, makes pending status visible, preserves confirmation and protected items, validates active receipt on server. | Actual controller/router headless test passed: 10 distinct row presses by 225 ms, Sell All at 275 ms, simulated 250 ms acknowledgments; 11 commits in order, never paying twice. A repeated duplicate sale did not pay. |
| Stream gap and replay | Queue pauses while syncing, even after the current request times out, then waits for authoritative inventory snapshot before the next action. UI only pays/animates on authenticated matching receipt/action acknowledgment with a valid positive payout. | Short gap and timeout cases passed; no next actions dispatched during uncertainty and no invented SOLD +0; disabling the pause failed the control. Existing snapshot and receipt suites also pass. |
| Leaderboards | Project versioned durable profiles only, never before save success. Active server outbox retains transient read/write/budget failures with 2–60s backoff; revalidates uncached version. Per-player MemoryStore lease serializes participating servers, with an 8s work window, compare-and-clear and 75s expiration. Shutdown drain runs only after durable save. | Tests passed for save failure, late/outdated work, budget/throttle and MemoryStore outage recovery without rejoin, two-server interleaving, and expired callback/release protection. Known failing lease bypass reproduced the stale ordering. A total shutdown/outage can still lose in-memory pending projections; a backend write approved just before a lease expires can still commit very late across independent stores. Live cross-server/persistence are still owner-run. |
| Artwork | Up to 24 eligible picker thumbnails per case; 4-art batches with spacing; switching cancels unsent work. A separate receipt lane prioritizes winner and reel; actual mounted ImageLabel readiness gates normal/fast or falls back after load failure/timeout. Skip times the visible art-only veil; scrolled rows mount lazily with a pending/failure label. | Headless selected/canceled warming, reveal/skip timing instrumentation, virtual row placeholders and failing control passed. Exact Studio evidence is recorded separately below. |
| Branded drops | Confirmed branded tickets and reel decoys excluded; historic ID, metadata, equipment and inventory values preserved. Reassigned weight inside each rarity; prices and rarity proportions unchanged. | Exhaustive eligible-slot, million-copy and holdout tests passed. Existing stacks of all 73 retired IDs reloaded with locks, equipment, quantities and values intact in a headless save/reload test. |
| Daily rewards / sales | One unchanged config: 2,500 / 3,500 / 5,000 / 6,500 / 8,500 / 12,500 / 50,000. The four pass prices and disabled sales are byte-identical to v2.3. | PASS. Values remain provisional pending owner approval. Production sales not enabled. |

All **92/92** scripts compiled; **22/22** headless suites passed with two jobs, including known failing controls. Existing lints pass; luau-lsp reports **0 new non-Roblox unknown globals and 0 syntax errors**. Existing standalone type diagnostics are outside this gate. Full reports are under Evidence.

Built and reviewed using GPT-6.2 Astra Ultra workers on the available runtime; prior GPT-6.3 launches were unsupported. No T3 used.


## Complete branded-item audit and RTP

### Catalogue and brand audit

Scanned all 1,949 draw IDs across all seven original item rarities against locally archived successful Roblox catalogue responses (verified Roblox creator 1). All 1,949 had official names and descriptions. 63 previously registered L9 partner holds: zero intersected v2.3 drops. Remaining-pool eligibility is not rights clearance. No ownership migration, confiscation, grants or value changes. All catalogue scripts, historic item shards and the equipment allowlist are unchanged.

**73 specific IDs removed from new draws and reel decoration; 1876 unique eligible IDs remain.** IDs can still resolve saved stacks. 74 additional uncertain name/description matches listed separately for owner review; they were not automatically treated as sponsors.

All cases retain original exact ticket counts and rarity odds. The removed ticket mass moves to existing items of the same rarity, preserving every retained item’s positive weight. No item receives more than one replacement slot. Transferred weights, including small tier-five correction to bring case five above 156% at max Luck, are in brand-audit.csv.

|Removed ID|Item|Tier|Ground for exclusion|
|---:|---|---:|---|
|[1081240](https://www.roblox.com/catalog/1081240)|Got Milk Visor|6|California Milk Processor Board: official asset description identifies the advertising campaign|
|[1532388](https://www.roblox.com/catalog/1532388)|Legendary Egg of Gygax|6|Roblox description explicitly identifies Gary Gygax and Dungeons & Dragons|
|[5785985](https://www.roblox.com/catalog/5785985)|Rusty Tetramino of Competence|2|Roblox description ties award to a named Tetris game; not asserting an authorized Tetris partnership|
|[5786026](https://www.roblox.com/catalog/5786026)|Silver Tetramino of Accomplishment|2|Roblox description ties award to a named Tetris game; not asserting an authorized Tetris partnership|
|[5786047](https://www.roblox.com/catalog/5786047)|Gold Tetramino of Mastery|2|Roblox description ties award to a named Tetris game; not asserting an authorized Tetris partnership|
|[22823649](https://www.roblox.com/catalog/22823649)|Kindergarten Cop|4|Exact movie title and a line from the film in item description|
|[24830979](https://www.roblox.com/catalog/24830979)|Blue Fabergé Egg|2|Fabergé-branded name; historical egg aesthetic is not being labeled a formal sponsorship|
|[24832618](https://www.roblox.com/catalog/24832618)|Red Fabergé Egg|2|Fabergé-branded name; historical egg aesthetic is not being labeled a formal sponsorship|
|[24832637](https://www.roblox.com/catalog/24832637)|Green Fabergé Egg|2|Fabergé-branded name; historical egg aesthetic is not being labeled a formal sponsorship|
|[31149244](https://www.roblox.com/catalog/31149244)|Golden Fabergé Egg of Hivemind|6|Fabergé-branded name; historical egg aesthetic is not being labeled a formal sponsorship|
|[31149956](https://www.roblox.com/catalog/31149956)|Hot Pink Fabergé Egg|4|Fabergé-branded name; historical egg aesthetic is not being labeled a formal sponsorship|
|[65417509](https://www.roblox.com/catalog/65417509)|Level Up Troll - Level Up Prize|4|Maldark / Level Up tie-in contest identified in Roblox description|
|[76692101](https://www.roblox.com/catalog/76692101)|Charles Babbage Fabergé Egg|1|Fabergé-branded name; historical egg aesthetic is not being labeled a formal sponsorship|
|[76692318](https://www.roblox.com/catalog/76692318)|Azurewrath Fabergé Egg|1|Fabergé-branded name; historical egg aesthetic is not being labeled a formal sponsorship|
|[76692582](https://www.roblox.com/catalog/76692582)|Ruby Filigree Fabergé Egg|1|Fabergé-branded name; historical egg aesthetic is not being labeled a formal sponsorship|
|[93716784](https://www.roblox.com/catalog/93716784)|Jack O' The Mist - A Target Exclusive|4|Target retail exclusive|
|[102614621](https://www.roblox.com/catalog/102614621)|Dreamweaver Fabergé Egg|1|Fabergé-branded name; historical egg aesthetic is not being labeled a formal sponsorship|
|[102618069](https://www.roblox.com/catalog/102618069)|Royal Fabergé Egg|2|Fabergé-branded name; historical egg aesthetic is not being labeled a formal sponsorship|
|[110705006](https://www.roblox.com/catalog/110705006)|Regal Dragon Fabergé Egg|1|Fabergé-branded name; historical egg aesthetic is not being labeled a formal sponsorship|
|[115363212](https://www.roblox.com/catalog/115363212)|The Maker Fedora|6|Maker Faire 2013 attendee promotional fedora; tied by the exact item listing and contemporaneous attendance reporting; not inferred from name alone|
|[151787490](https://www.roblox.com/catalog/151787490)|Brilliant Samurai|2|Roblox description identifies exclusive Walmart card redemption; no claim of a Walmart logo|
|[152980504](https://www.roblox.com/catalog/152980504)|Aqua Fabergé Egg of Never-ending Winter|1|Fabergé-branded name; historical egg aesthetic is not being labeled a formal sponsorship|
|[152980562](https://www.roblox.com/catalog/152980562)|Elegant Fabergé Egg of Fancy Times|1|Fabergé-branded name; historical egg aesthetic is not being labeled a formal sponsorship|
|[152980754](https://www.roblox.com/catalog/152980754)|Black Iron Fabergé Egg|1|Fabergé-branded name; historical egg aesthetic is not being labeled a formal sponsorship|
|[152980818](https://www.roblox.com/catalog/152980818)|Gilded Fabergé Egg of Bygone Days|2|Fabergé-branded name; historical egg aesthetic is not being labeled a formal sponsorship|
|[153563851](https://www.roblox.com/catalog/153563851)|Ruby Fabergé Egg of Sparkle Time|2|Fabergé-branded name; historical egg aesthetic is not being labeled a formal sponsorship|
|[154818967](https://www.roblox.com/catalog/154818967)|Bay Area Maker Top Hat 2014|6|Maker Faire event / official Roblox booth giveaway|
|[173780221](https://www.roblox.com/catalog/173780221)|Cookie Clicker Crown|6|Exact Cookie Clicker game name and cookie-clicking victory text|
|[244097060](https://www.roblox.com/catalog/244097060)|Maker Wrench Pack 2015|5|Maker Faire event / official Roblox booth giveaway|
|[928819079](https://www.roblox.com/catalog/928819079)|Overseer Overload Headphones|1|Roblox description identifies exclusive Walmart card redemption; no claim of a Walmart logo|
|[6803404717](https://www.roblox.com/catalog/6803404717)|GucciGhost Bag|1|Gucci x GucciGhost collaboration|
|[6807139994](https://www.roblox.com/catalog/6807139994)|GucciGhost Bag|1|Gucci x GucciGhost collaboration|
|[8763364938](https://www.roblox.com/catalog/8763364938)|Super Bowl LVI Crown|1|NFL / Super Bowl LVI name or NFL logo|
|[8785277745](https://www.roblox.com/catalog/8785277745)|Cincinnati Bengals Super Bowl LVI Helmet|1|NFL / Super Bowl LVI name or NFL logo|
|[8785294898](https://www.roblox.com/catalog/8785294898)|Los Angeles Rams Super Bowl LVI Helmet|1|NFL / Super Bowl LVI name or NFL logo|
|[10159872338](https://www.roblox.com/catalog/10159872338)|BURBERRY LOLA BAG - GEM 1.0|1|Burberry Lola Bag and Thomas Burberry monogram|
|[10159911699](https://www.roblox.com/catalog/10159911699)|BURBERRY LOLA BAG - GEM 3.0|1|Burberry Lola Bag and Thomas Burberry monogram|
|[10159934779](https://www.roblox.com/catalog/10159934779)|BURBERRY LOLA BAG - NIMBUS 1.0|1|Burberry Lola Bag and Thomas Burberry monogram|
|[10159948454](https://www.roblox.com/catalog/10159948454)|BURBERRY LOLA BAG - NIMBUS 3.0|1|Burberry Lola Bag and Thomas Burberry monogram|
|[10161485821](https://www.roblox.com/catalog/10161485821)|BURBERRY LOLA BAG - HYDRO 1.0|1|Burberry Lola Bag and Thomas Burberry monogram|
|[10161498326](https://www.roblox.com/catalog/10161498326)|BURBERRY LOLA BAG - HYDRO 3.0|1|Burberry Lola Bag and Thomas Burberry monogram|
|[10161512424](https://www.roblox.com/catalog/10161512424)|BURBERRY LOLA BAG - BLOOM 1.0|1|Burberry Lola Bag and Thomas Burberry monogram|
|[10161528810](https://www.roblox.com/catalog/10161528810)|BURBERRY LOLA BAG - BLOOM 3.0|1|Burberry Lola Bag and Thomas Burberry monogram|
|[10161543780](https://www.roblox.com/catalog/10161543780)|BURBERRY LOLA BAG - REFLEX 1.0|2|Burberry Lola Bag and Thomas Burberry monogram|
|[10161556185](https://www.roblox.com/catalog/10161556185)|BURBERRY LOLA BAG - REFLEX 3.0|1|Burberry Lola Bag and Thomas Burberry monogram|
|[10370321127](https://www.roblox.com/catalog/10370321127)|White Fedora - George Ezra|1|George Ezra concert merchandise|
|[10467139030](https://www.roblox.com/catalog/10467139030)|Joaquin's Guitar|2|Change The Ref Guacathon: the event organizer explicitly announced the guitar on Roblox|
|[10467162863](https://www.roblox.com/catalog/10467162863)|XXL Basketball Head|2|Guacathon promotional release (specific asset ID from August 2022), not a ban on generic headphones, wings or basketballs|
|[10467173753](https://www.roblox.com/catalog/10467173753)|Guardian Angel Wings|3|Guacathon promotional release (specific asset ID from August 2022), not a ban on generic headphones, wings or basketballs|
|[10467314620](https://www.roblox.com/catalog/10467314620)|Black Headphones|2|Guacathon promotional release (specific asset ID from August 2022), not a ban on generic headphones, wings or basketballs|
|[10467322128](https://www.roblox.com/catalog/10467322128)|Gold Headphones|1|Guacathon promotional release (specific asset ID from August 2022), not a ban on generic headphones, wings or basketballs|
|[10487204569](https://www.roblox.com/catalog/10487204569)|NARS Lip Crossbody Bag 1.0|5|NARS cosmetics merchandise|
|[10487228860](https://www.roblox.com/catalog/10487228860)|NARS Lip Crossbody Bag 3.0|5|NARS cosmetics merchandise|
|[10714092124](https://www.roblox.com/catalog/10714092124)|NARS Holographic Backpack 1.0|1|NARS cosmetics merchandise|
|[10714116899](https://www.roblox.com/catalog/10714116899)|NARS Holographic Backpack 3.0|1|NARS cosmetics merchandise|
|[10856293131](https://www.roblox.com/catalog/10856293131)|XXL Football Head|1|NFL / Super Bowl LVI name or NFL logo|
|[10857332979](https://www.roblox.com/catalog/10857332979)|NARS Yachiyo Brush Back Accessory|1|NARS cosmetics merchandise|
|[10927612825](https://www.roblox.com/catalog/10927612825)|NARS Black Sunglasses with Spikes|1|NARS cosmetics merchandise|
|[11123556756](https://www.roblox.com/catalog/11123556756)|Lip Guard Grills|1|NFL Tycoon / MELON (team-branded accessory release; project-developer announcement dated 2022-10-03)|
|[11235114092](https://www.roblox.com/catalog/11235114092)|TH Calavera Bag|1|TH branded bag: official TH accessory line / Tommy Play|
|[11394133357](https://www.roblox.com/catalog/11394133357)|Elton John - Feather Neck Piece|2|Elton John/Karlie Kloss artist or fashion merchandise|
|[11452955059](https://www.roblox.com/catalog/11452955059)|Elton John - Classic Hair|2|Elton John/Karlie Kloss artist or fashion merchandise|
|[11453075278](https://www.roblox.com/catalog/11453075278)|Elton John Eyewear - The Elton|1|Elton John/Karlie Kloss artist or fashion merchandise|
|[11530449367](https://www.roblox.com/catalog/11530449367)|Elton John - Elton Earring|1|Elton John/Karlie Kloss artist or fashion merchandise|
|[11564129929](https://www.roblox.com/catalog/11564129929)|Elton John x Karlie Kloss Headphones|1|Elton John/Karlie Kloss artist or fashion merchandise|
|[11631083376](https://www.roblox.com/catalog/11631083376)|Gobble Gobble Googly Eyes|2|NFL Quarterback Simulator limited-time event release (direct contemporaneous gameplay evidence)|
|[11814935276](https://www.roblox.com/catalog/11814935276)|Karlie’s Winter Krown|6|Elton John/Karlie Kloss artist or fashion merchandise|
|[11821652461](https://www.roblox.com/catalog/11821652461)|Queen's Winter Tiara - Mariah Carey|4|Mariah Carey concert merchandise|
|[11821664799](https://www.roblox.com/catalog/11821664799)|Golden Sleigh - Mariah Carey|1|Mariah Carey concert merchandise|
|[11821667294](https://www.roblox.com/catalog/11821667294)|Golden Butterfly Wings - Mariah Carey|1|Mariah Carey concert merchandise|
|[11829528061](https://www.roblox.com/catalog/11829528061)|Googly Eye Shark Hat|2|NFL Quarterback Simulator limited-time event release (direct contemporaneous gameplay evidence)|
|[12279887415](https://www.roblox.com/catalog/12279887415)|2 Baddies Fur Hat - NCT 127|1|NCT 127 / 2 Baddies event|
|[12716490360](https://www.roblox.com/catalog/12716490360)|Man City Crown|1|Manchester City F.C. / Blue Moon|

#### Evidence & boundaries

Primary metadata: archived official Roblox search/items/details name, description, creator, IDs, full source page URL in brand-audit.csv. Named products, teams, artists, campaigns, direct named media/IP and stated retail or event prize tie-ins are included, even with no assertion of legal infringement or formal endorsement. Fabergé egg names use the actual historic jewellery house name; ordinary Roblox eggs and historical persons are not excluded just because they are nostalgic. The Target Hat (1051578) is a sniper target by explicit Roblox description, unlike the Target-exclusive event hat. Reese’s Mystery Pony Pinata refers to Roblox staff member ReeseMcBlox, not a confectionery tie-in. Primary/context sources: [Fabergé](https://www.faberge.com/pages/the-imperial-eggs), [Guacathon organizer announcement](https://www.prnewswire.com/news-releases/party-with-a-purpose-change-the-ref-brings-guacathon-into-the-metaverse-a-celebration-of-joaquin-guac-olivers-life-301598109.html), [Guacathon event](https://www.roblox.com/games/10146432319/Guacathon), [contemporaneous first-hand item tracking](https://www.rolimons.com/article/guacathon-with-denzel-curry), [Tommy Play](https://www.roblox.com/tommyplay), [George Ezra label](https://www.sonymusic.co.uk/creative/george-ezragold-rush-kid-roblox/), [MELON Lip Guard announcement](https://twitter.com/Melonverse/status/1577057706497622017), [NFL shark](https://www.youtube.com/watch?v=PKazcrDYMao) and [turkey](https://www.youtube.com/watch?v=EniGKaNWsCc) event footage, [Maker Fedora contemporaneous report](https://rblxnn.blogspot.com/2013/05/the-maker-fedora-mesh-i-think-this-is.html). Generic products in these events were matched using exact record IDs, names, dates and event records, not blanket name bans.

#### RTP verification on actual Luau roll implementation

Independent (non-Studio), deterministic 3,000,000 draws per case per luck endpoint: 42M base-line, 42M revised, plus 2 × 42M holdout. Rows report expected and sampled return as percentages of case price. RNG inside the suite uses Random.new(100) for the original sample path and new independent seeds 17317/84957 for holdouts. All three revised seeds passed the existing statistical limits; short-run payout is not guaranteed to equal expected return. The analytical floor/ceiling gate targets 156% and 195% exactly; ordinary starting EV tolerance is 138 ± 0.5 percentage points. Rare extreme-value outcomes give a larger natural spread for Divine and Mythical.

|Case|Luck|v2.3 expected|v2.3 sampled|v2.3.1 expected|v2.3.1 sampled|holdout 17317|holdout 84957|1 SE, pp|
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
|1|0|137.9987|137.9468|137.9987|137.9464|137.8209|138.1232|0.0858|
|1|100|186.4356|186.3780|186.4353|186.3773|186.4405|186.4338|0.1485|
|2|0|137.9995|137.8446|137.9994|137.8446|138.0520|137.9751|0.0788|
|2|100|178.2544|178.3264|178.2540|178.3258|178.1947|178.1211|0.1073|
|3|0|138.0000|137.9963|137.9994|137.9960|138.1378|138.1021|0.0735|
|3|100|173.3959|173.5140|173.3953|173.5134|173.5261|173.4553|0.0942|
|4|0|138.0000|138.0025|138.0649|138.0670|138.0047|137.9770|0.0774|
|4|100|169.3895|169.2421|169.5513|169.4011|169.6532|169.5659|0.0987|
|5|0|138.0000|138.0194|138.3640|138.3840|138.4192|138.5616|0.0758|
|5|100|155.7698|155.6676|156.1639|156.0564|156.1286|156.0764|0.0861|
|6|0|138.0000|137.8193|138.0651|137.8849|138.0145|138.2979|0.2621|
|6|100|194.5971|194.7037|194.6278|194.7342|194.9680|194.7603|0.4038|
|7|0|138.0000|138.0971|138.0065|138.1034|137.9873|137.4801|0.2168|
|7|100|172.4805|172.1169|172.4822|172.1184|172.0078|172.6987|0.2440|

Exhaustive original row-ID/filtered drawing tests covered all seven tiers and cases, both luck endpoints, the two exact endpoints of every nonzero ticket interval, ordinary and million-item batches, all decorative reel indices, quantity conservation, and a deliberately injected prohibited draw failing. Independently reloaded all 73 previously equipped/locked or unlocked item stacks across the old-to-new in-memory save/rejoin path: values, quantities, IDs, names, locks and equipped flags retained; unaffected fresh account received no inventory. These are headless tests, not hosted save or Studio evidence.

## Independent review and exact Studio checklist

- **Review 1 (GPT-6.2 Astra Ultra):** found the first combined patch had lost the queue declarations where the artwork transform overlapped them. Also found a stale rank projection could overtake a newer server. The reviewed revision isolates the queue at a stable insertion point and adds a per-player MemoryStore lease before reading the durable revision and writing ranks.
- **Review 2 (same independent worker):** verified the queue, replay checks, snapshot recovery and post-save rank-lease path in the exact revised diff. Flagged lost ACK followed by a late commit for a runtime test; the shared timeout handler locks reconciliation before notifying the queue. The added deterministic integrated test commits the sale after the client timeout, drops the ACK, and proves the remaining FIFO waits for the snapshot, pays once, and avoids fake payout text. Its no-pause mutant fails. Platform semantics and shutdown durability were explicitly not cleared by diff review.
- **Exact Studio file:** Studio 0.751.0.7511598, local unpublished, GameId=0 and PlaceId=0; 92/92 in-editor script CRC32 and UTF-8 lengths matched the saved candidate before Play. No fixture or entitlement override. Client LogService reported **0 error entries** at boot and at the end. Simulator restored to Current device. Studio returned to Home after choosing **Don't Save**.

| Requested check | Exact local Studio result |
| --- | --- |
| Normal first opening art | **Visible art passed; timing did not.** First Common opened for 2,500, ending at 7,500. Reward was Elevated Egg of the Eyrie, value 1,411. Its native image was loaded at reveal, but preloading hit the 12-second limit: 12,012 ms before the reel. This was the first opening of the Play session; it does not establish an empty device/CDN cache. |
| Faster opening art | **Visible art passed; timing did not.** Three legitimately purchased speed levels gave a nominal 7.7 s opening. The second reward’s native image loaded at reveal, but again only after the preload phase timed out at 12,030 ms before the reel. The added wait makes the speed upgrade ineffective at reducing total friction; max-speed 3.0 s was not exercised. |
| Mixed result rows, exact native Multi-Open desktop / mobile portrait / mobile landscape | **Not run in exact Studio.** Fresh local profile has 0 Tix and maximum quantity 1. The delayed mixed FIFO and very large batches passed headlessly, not in the native local file with a real multi-item receipt. No seeded profile or disguised fixture. |
| Skip veil | **Not measured** (not 0 ms). Real local session has no Roblox universe mapping; Skip ownership was false. The exact build does not override it. Timing instrumentation passes headless only. |
| Inventory Sell All | **PASS**, using the legitimately earned item. After the real confirmation, inventory was empty and the wallet moved 7,500 → 8,911, exactly +1,411. Full stack and stress counts are headless, not this native inventory size. |
| Daily | **PASS.** Two rapid claim clicks paid 2,500 once (8,911 → 11,411), with the correct one-day streak and timer. Portrait and landscape both rendered the panel with the unchanged seven amounts. |
| Shop prices | **PASS** for 399 / 399 / 149 / 99 off sale in desktop and phone portrait views. Landscape layout rendered; Custom Tag is below the visible fold in the captured scroller, not separately scrolled into view. |
| Leaderboards | **PASS for local rendering.** All four boards loaded and showed local-session ranks; captured desktop plus iPhone portrait (401×778 viewport) and landscape (750×381). Cross-server top-50, hosted saves and live two-account test remain owner-run. |

Screenshots and exact raw measurements are in Evidence/Studio and Evidence. The file named v2.3.1-common-reel.jpg is a capture taken before the animation completed and documents the preload delay, not proof of a fully loaded moving reel.

**Do not promote.** Prioritize removing the observed 12-second pre-roll stall without revealing blank winner art. Then verify exact-file mixed/Skip behavior through a separately approved valid account context if available; do not add release overrides or publish without permission. Review ambiguous items and daily amounts separately.

