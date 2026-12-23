# Staying Busy — Pacing, POIs, and Activities Research

**Prepared:** 2026-12-22 · **Status:** Research input (does not edit Game Plan v0.19)  
**Target game:** *Whiteout Express* (co-op winter train survival, 1–8 players, 45,000 studs at ~30 studs/s, 45–60 min runs)  
**Evidence tags:** `[confirmed]` official page/wiki/source · `[reported]` player threads/videos · `[estimate]` my synthesis or calculation

---

## One-Page Summary (Plain Language)

Players get bored in travel-survival games for two opposite reasons: **empty stretches where nothing happens for minutes**, and **forced chores where the vehicle barely moves**.

Across the eight Roblox games studied, the strongest pattern comes from **Dead Rails** (closest match): it puts a fixed safe zone every 10 km, a random town roughly every 7.5–8 km, and big landmark raids in between—so players always have a reason to keep going `[confirmed]`. Its biggest weakness is **downtime and solo strain**: riding between towns can feel empty, bad RNG leaves trains short on coal, and solo players bounce constantly between driving, fuelling, and fighting `[reported]`. Meanwhile, endless road games like **a dusty trip** and **A desrt** suffer hardest from **dead air, repetitive shacks, and bored passengers** who either goof around or quit `[reported]`.

Non-Roblox games solve the "never bored, never parked forever" balance in four ways:
1. **Always something small to do while moving** (*Raft*'s hook-catching, *Sea of Thieves*' sails/lookout, *FTL*'s crew allocation).
2. **Visible, skippable opportunities** (*Pacific Drive* nodes, *FTL* beacons) so crews *choose* what to raid instead of stopping everywhere.
3. **Hard pressures that punish lingering** (*The Long Dark*'s cold/storm clock and carry weight; *FTL*'s pursuing fleet; *Dead Rails*' night cycle).
4. **Clear roles for every seat** so passengers never wait around watching one driver play.

### Verdict on Our 90-Second Plan
Our Game Plan (`v0.19`, `7c-2`) says "a stop every 90 seconds or so." **That number is right only if it means *visible opportunities every 75–90 seconds of rolling*, not mandatory stops every 90 seconds.**
- At 30 studs/s, one 11,000-stud zone is **6.1 minutes of rolling** (~25 min across all 4 zones).
- A visible stop every 90 s of rolling gives **~4–5 POIs per zone** (16–20 per run).
- If a crew *stops at all of them* for 2 min each, stopped time hits **32–40+ min** plus camps, pushing runs past **60–70 minutes**.
- **Recommended target:** Move **~45–55%** of the run (~25 min rolling in a 52-min run). Show **small on-train or grab-while-moving moments every 25–40 s**, show a **stop opportunity every 75–90 s of rolling**, and push crews to **actually stop at only 2–3 per zone (skipping 1–2)**.

### Top 3 Design Takeaways
1. **Grab-while-moving moments** (trackside mail hooks, hanging supply sacks, coal chutes, ice-brake slowdowns) keep passengers busy at 30 studs/s without halting the train.
2. **Make stopping a choice, not a checklist:** pair an approaching storm front timer, shared fuel/heat drain, and limited pack/sled space so crews intentionally *pass* low-value cabins.
3. **Build the missing Mountain Pass & trackside kit pieces early:** we already have strong Forest (`v6`), Lake (`v7`), and Mining (`v8`) assets, but almost no **trackside interactive props** (switches, mail hooks, fallen trees, avalanches, signal flares) or **Zone 4 Mountain Pass** structures.

---

## 1. Roblox Game Findings (8 Games)

### 1.1 Dead Rails (`116495829188952`) — Closest Match
* **Minute-by-minute loop:** Drive train → shovel fuel → weld armor/loot onto flatcars → watch for towns/POIs → stop, fight zombies/outlaws, haul loot back in a sack → trade at 10 km fortified safe zones → reach 80 km bridge finale `[confirmed]` ([Wiki](https://deadrails.fandom.com/wiki/Dead_Rails), [Gamezebo](https://www.gamezebo.com/guides/dead-rails-how-to-beat/)).
* **POIs & spacing:**
  * **Track length:** 80,000 m (80 km) `[confirmed]` ([Pro Game Guides](https://progameguides.com/roblox/dead-rails-guide/)).
  * **Safezone forts:** Fixed every **10 km** (10–70 km) with walls, turrets, and trading posts `[confirmed]` ([Safezones Wiki](https://deadrails.fandom.com/wiki/Safezone)).
  * **Random towns:** Roughly every **7.5–8 km** starting at 7.5 km, totaling **~9–10 towns** (skipped if overlapped by major landmarks) `[confirmed]` ([Towns Wiki](https://deadrails.fandom.com/wiki/Town)).
  * **Major unique POIs:** *Sterling* (9–70 km, left of track near jagged peaks), *Tesla Lab* (9–75 km, right side, triggers 35-enemy wave for Electrocutioner), *Stillwater Prison* (9–75 km, left side, 20 human knights/archers + mini-boss), *Fort Constitution* (12–75 km, right side, key + cannon), *The Castle* (~38–39 km, right side, vampire/werewolf raid) `[confirmed]` ([Tesla Lab](https://deadrails.fandom.com/wiki/Tesla_Lab), [Stillwater Prison](https://deadrails.fandom.com/wiki/Stillwater_Prison), [Fort Constitution](https://deadrails.fandom.com/wiki/Fort_Constitution), [Gamezebo Castle](https://www.gamezebo.com/guides/dead-rails-castle-guide/)).
  * **Small wild structures:** Cabins/houses near tracks; rare barns far off-track with low reward `[confirmed]` ([Barn Wiki](https://deadrails.fandom.com/wiki/Barn)). Exact stud offsets from rails: *not published*.
* **Train speed, run time & day/night:**
  * Default train top speed **65 km/h** (up to 115 km/h upgraded; Conductor +30%); pure driving takes **~15–20 min** `[confirmed]` ([Trains Wiki](https://deadrails.fandom.com/wiki/Trains)).
  * Full 80 km run: **~30–45 min** (team), **~40–60+ min** (solo; ~35–40 min speedrunners) `[reported]` ([dor.gg](https://dor.gg/guides/dead-rails/)).
  * Day/night cycle: **8 min** total (**5 min day**, **2.5 min night**, 1 in-game hour = 20 s) `[confirmed]` ([Day/Night Wiki](https://deadrails.fandom.com/wiki/Time)).
* **Loot, carry & fuel:**
  * Default **Sack = 10 slots** (15 with gamepass) `[confirmed]` ([Sack Wiki](https://deadrails.fandom.com/wiki/Sack)).
  * Furnace holds **2,400 units**; burns **1 unit / 0.267 s** while moving regardless of speed. **Coal = 600 units (25%)**, barrels 300, chairs 250, paintings/rope 200, books/wheels 150, corpses 100, papers 50 `[confirmed]` ([Fuel Wiki](https://deadrails.fandom.com/wiki/Fuel)).
  * Horses spawn wild in groups of 1–6 (tamed with saddle) for **off-track looting** and pulling carts; players weld horses to trains during transit `[confirmed]` ([Horse Wiki](https://deadrails.fandom.com/wiki/Horse)).
  * Trading posts convert dragged loot into money bags; **Treasury Bonds** (found in banks/POIs + 10/20 per run win) unlock permanent classes `[confirmed]` ([Bonds Wiki](https://deadrails.fandom.com/wiki/Bonds)).
* **Events & ending:** Night brings tougher spawns; **horseback outlaw squads (1–7)** ambush dynamically along tracks and fight zombies too (separate faction) `[confirmed]` ([Outlaw Wiki](https://deadrails.fandom.com/wiki/Outlaw)). **Ending at 80 km:** fight defenders at Outlaw's Town and survive a **4-minute stand** while a drawbridge lowers `[confirmed]` ([Outlaw's Town Wiki](https://deadrails.fandom.com/wiki/Outlaw%27s_Town)).
* **Praise & complaints:** Praised for Wild West train-fortifying vibe and co-op chaos `[reported]`. Criticized for **empty stretches of waiting**, **fuel/coal RNG droughts**, and **brutal solo multitasking** (running back and forth between furnace, turret, and towns) `[reported]` ([r/roblox](https://www.reddit.com/r/roblox/), [r/DeadRailsRoblox](https://www.reddit.com/r/DeadRailsRoblox/)).

### 1.2 Hideout (`126585979330205`) — Closest Theme Match
* **Loop & passengers:** Up to **5 players** live on a frozen-world train ("The Endless Line") `[confirmed]` ([Roblox page](https://www.roblox.com/games/126585979330205/Hideout), [hideoutroblox.org](https://hideoutroblox.org/)). Onboard tasks include **shoveling snow into a hopper for water**, cooking, fishing, growing crops, painting/furnishing carriages, and crafting `[confirmed]`.
* **POIs & train growth:** Stations/towns along the line for looting; **sidings with switch levers** let crews align and attach abandoned carriages (up to 6 cars, 8 varieties) `[confirmed]` ([Roblox page](https://www.roblox.com/games/126585979330205/Hideout)). Exact distance/timing between stations: *not found*.
* **Core tension:** **Heat/light paradox**—fires keep you alive against the cold, *but* attract the "Frostbitten" `[confirmed]`.
* **Praise & complaints:** Praised for cozy-train-in-winter atmosphere and rich onboard chores; limited Reddit review volume found, though video commentary notes **demanding solo pacing** across heating, looting, and defense `[reported]`.

### 1.3 Road to Area 51 (`115862955981341`)
* **Loop:** 51-mile desert truck trip with towns, abandoned houses, and safe zones (e.g., Elder Creek) `[confirmed]` ([Roblox page](https://www.roblox.com/games/115862955981341/Road-to-Area-51)). Before mile 1, crews salvage scrap and craft a flatbed gun; passengers man **mounted bed defenses** while moving `[reported]`.
* **Pacing & pressure:** Day is for looting; **do not get caught indoors at night** when aliens/giant monsters spike `[confirmed]`. Fuel upgrades (Spare Drums, Trucker class −30% fuel) let crews **skip risky stops** `[reported]`. Exact stop distances: *not found*.

### 1.4 Dead Road: RV Escape (`125813586722043`)
* **Loop:** Up to **4 players per RV** (16-player server) repair a broken van (wheels, engine, fuel) and drive through **6 distinct zones** (Canyon, Giant Forest, Swamp, Fog, Crystal Caves, Volcano) `[confirmed]` ([Roblox page](https://www.roblox.com/games/125813586722043/Dead-Road-RV-Escape), [wiki](https://deadroadrvescape.wiki/)).
* **Mechanics worth noting:** Closed doors block zombies (tactical looting breaks); players can **carry small items while holding a weapon**; **5-second revive shield** on co-op recovery `[confirmed]`. Exact POI distances/run times: *not found*.

### 1.5 a dusty trip (`16389395869`)
* **Loop:** Build a car in a starter garage and drive an **endless procedural road** `[confirmed]` ([Wiki](https://adustytrip.fandom.com/)). Random buildings spawn past 300 m (garages, houses, gas stations, bus stops, watchtowers); fixed landmarks include **Power Plant (~7 km)**, **Ghost Town**, and **Ironpass Fortress (~35 km)** `[confirmed]` ([namu.wiki](https://namu.wiki/)).
* **Events:** Sudden **speeding driverless van**, **lightning storms** knocking off car parts and draining fuel, sandstorms/tornadoes forcing shelter inside buildings `[confirmed]` ([Events Wiki](https://adustytrip.fandom.com/wiki/Events)).
* **Complaints:** Major warnings for us—**extreme dead air** (players tell each other to put on music), **copy-pasted shacks**, **isolating solo play**, and **unhelpful passengers** who refuse to fix/loot and just goof around `[reported]` ([r/adustytrip](https://www.reddit.com/r/adustytrip/), [r/roblox](https://www.reddit.com/r/roblox/)).

### 1.6 A desrt (`107467295209358`)
* **Loop:** Procedural desert drive managing **gas vs. diesel**, oil, water, and coolant `[confirmed]` ([A desrt Wiki](https://adesrt.fandom.com/)).
* **POI lesson:** Wiki guides explicitly advise **skipping low-value bus stops and ruins** unless desperate, stopping only at **gas stations, larger buildings, and radio towers** `[confirmed]` ([Wiki](https://adesrt.fandom.com/)).
* **Complaints:** Same desert monotony, night-crash risk, and RNG dry spells as other endless drives `[reported]`. Exact spacing/run times: *not found*.

### 1.7 Cross Country (`89144409092527`)
* **Loop:** Co-op station-wagon trip across Route Nine to a fixed destination ("Mom's house") `[confirmed]` ([Roblox page](https://www.roblox.com/games/89144409092527/Cross-Country)). Pit stops require **grabbing a gas can, filling at a pump, pouring into the wagon**, patching tires/engine, and looting towns (e.g., Millbrook) while fending off zombies `[reported]`. Exact POI distances/run times: *not found*.

### 1.8 A Long Road [BETA] (`18934709778`)
* **Loop:** Solo-dev driving survival (`Beta`) with engine oil (~4 L), coolant/radiator, battery, and gas vs. diesel `[confirmed]` ([Roblox page](https://www.roblox.com/games/18934709778/A-Long-Road-BETA), [Wiki](https://alongroad.fandom.com/)).
* **Notable friction:** Individual gas pumps only hold **0.3–0.7 L**, forcing slow Jerry Can shuttles `[reported]` ([namu.wiki](https://namu.wiki/)). High rate of physics/sync complaints (`Beta` nature) `[reported]`. Exact stop distances/run times: *not found*.

---

## 2. Non-Roblox Pacing References

| Game | How it keeps transit busy | How it prevents stopping everywhere | Source |
|---|---|---|---|
| **The Long Dark** | Micro-loop of heat, water, condition, and route checks | **Cold/blizzard timer**, **carry weight** forcing triage, **Cabin Fever** pushing players out of safe shelter | [haywiremag](https://haywiremag.com/) `[confirmed]` |
| **FTL** | Power allocation, crew healing/repairs, quick risk-reward encounters between jumps | **Pursuing rebel fleet** advances every jump; you literally cannot visit every beacon | `[confirmed]` general design |
| **Pacific Drive** | Monitoring car health, fuel, quirks, and route map | **Junction stability storm** forces grab-and-go looting before a frantic escape race | [Steam](https://steamcommunity.com/) `[confirmed]` |
| **Raft** | **Toss hook to grab floating debris while drifting**, nets, crafting, cooking, shark defense | Continuous drift pulls you past islands unless you drop anchor | `[confirmed]` general design |
| **Sea of Thieves** | Trimming sails, spyglass lookout, cooking, music, emergent storms/monsters | Sails/threats pull you back to the ship; long sails only work when **crew tasks are tactile** | [SoT](https://www.seaofthieves.com/) `[confirmed]` |

---

## 3. Pacing Target for *Whiteout Express*

### Checking Our Current 90-Second Plan Critically
Our plan (`7c-2`) specifies:
* **45,000 studs** at **~30 studs/s** = **25.0 min pure rolling** (4 zones × ~11,000 studs ≈ **6.1 min rolling per zone**).
* **Run length target:** **45–60 min** total (25 min rolling + **20–35 min stopped**).
* If **"a stop every 90 seconds"** meant *halting* every 90 s of rolling: 367 s ÷ 90 s = **~4 stops/zone (16 stops/run)**. At 2 min/stop + 4 camps (2 min each) = **40 min stopped → 65 min total** (too long, feels stop-start).
* If it meant *90 s wall-clock*: crews spend >60% stopped and barely feel like they are traveling.

### Recommended Pacing Numbers (`[estimate]` built on our 45–60 min constraint)

| Metric | Target | Notes |
|---|---|---|
| **% of run moving** | **45–55%** (48% avg) | ~25 min rolling in a 52-min run |
| **Small moment interval (rolling)** | **Every 25–40 s** | Never >45 s of dead air (grab-while-moving, onboard chore, weather beat) |
| **Real stop opportunity interval** | **Every 75–90 s of rolling** | Keeps our v0.19 rule as **visible POIs passed**, ~4–5 per zone |
| **Actual stops taken per zone** | **2–3 stops** | Crews intentionally **skip 1–2** low-value/risky stops per zone |
| **Small stop duration** | **45–75 s** | Cabin, fishing hut, crashed supply crate |
| **Medium stop duration** | **90–150 s** | Lumber mill, wrecked train, small raider camp |
| **Large stop duration** | **180–240 s (3–4 min)** | Mining town, major raider base, island fortress |
| **Camp breather duration** | **60–120 s** | Trader, car hookup, snapshot, storm front pushes departure |

### Run-Time Arithmetic Check (45–60 min Target)
* **Rolling (all 4 zones):** `45,000 ÷ 30 = 25.0 min` (48%)
* **Zone 1 (Frozen Forest, no snowmobile):** 2 small (`2.0`) + 1 medium (`2.0`) = **4.0 min**
* **Zone 2 (Frozen Lake, 1 snowmobile):** 1 small (`1.0`) + 1 medium (`2.0`) + 1 off-line slow-roll (`0.5`) = **3.5 min**
* **Zone 3 (Mining Town, crawler unlocked):** 1 small (`1.0`) + Mining Town stop (`3.5`) + 1 medium (`2.0`) = **6.5 min**
* **Zone 4 (Mountain Pass):** 1 small (`1.0`) + 1 medium (`2.0`) + 1 trackside obstacle (`1.5`) + Summit finale (`2.5`) = **7.0 min**
* **Camps 1–3 breathers:** `3 × 2.0 min` = **6.0 min**
* **Total average run:** `25.0 + 27.0 = 52.0 min` (**48% moving / 52% stopped**). Fast crew skipping detours: **~43–46 min**. Thorough/solo crew: **~56–60 min**.

### How to Stop Crews From Clearing Everything
1. **Moving storm front (FTL / Pacific Drive):** A visible storm wall lags behind the train. Lingering >3 min at a stop turns it into a blizzard/whiteout; camps have a short departure countdown (`7c`).
2. **Continuous heat/fuel drain while idling:** Staying parked burns boiler fuel to keep the train warm (lower than rolling, never zero).
3. **Carry weight / limited sled & locker slots:** Like *Dead Rails*' 10-slot sack and *The Long Dark*'s weight triage, players can't grab every junk prop—force choice between fuel, food, repair parts, and valuables.
4. **Tiered telegraphing:** Make low-tier cabins visually distinct from high-value landmarks (smoke vs. tall beacon + horn) so crews feel smart skipping cabins when fuel/warmth are healthy (*A desrt* lesson).

---

## 4. Minute-by-Minute Example: One Zone (Zone 2 — Frozen Lake, ~11,000 studs)

### Crew of 4 (1 snowmobile unlocked at Camp 1) — ~10 min total (6.1 min moving, ~3.9 min stopped/slow)
| Time | State | What happens |
|---|---|---|
| **0:00–0:45** | Rolling (1,350 studs) | Leave Camp 1. **Stoker** shovels snow into water/boiler hopper; **Defender** checks ramp lock; **Lookout** spots mail hook ahead. |
| **0:45–1:15** | Rolling (900 studs) | **Mail hook grab:** Crew grabs passing fuel/bandages at 30 studs/s. First **Fishing Hut** visible at 180 studs off-line — healthy crew **skips it**. |
| **1:15–2:30** | Slow + Deploy (1,200 studs) | **Frozen Buoy Signal** pings an **Island Cabin** (450 studs out). Train slows to half speed while **2 players launch the snowmobile** off the garage ramp. |
| **2:30–4:00** | Split action (1,500 studs) | Snowmobile team loots cabin + dodges thin ice; **2 onboard players** fend off a **3-raider ice ambush** and clear frost off the boiler valve. |
| **4:00–4:45** | Rolling (1,350 studs) | Snowmobile **catches up to moving train** and docks; team warms up, cooks food, repairs minor damage. |
| **4:45–6:45** | **Medium Stop (120 s)** | **Wrecked Train** on parallel siding (300 studs). Whole crew halts to clear 4 raiders, loot rare parts, and **free a caged Medic**. Whiteout warning ticks down! |
| **6:45–7:45** | Rolling (1,800 studs) | **Frozen Switch / Ice Drift** ahead — one player hops out during a brief 15 s crawl to throw the lever or blast the drift. |
| **7:45–9:15** | Rolling (2,700 studs) | **Whiteout squall:** low visibility, boarders try to climb the doors (no garage ramp open!). Crew defends inside the glowing train. |
| **9:15–10:00** | Dock at Camp 2 | Pull into **Lake Station** platform; drop off Medic for reward, snapshot saved, short departure timer starts. |

### Solo Player (same ~11,000 studs, solo aids active) — ~11.5 min total
* **0:00–1:30:** Rolling with auto-stoker/cruise control. Grabs trackside mail hook from open door; skips Fishing Hut (fuel good).
* **1:30–2:30:** Brief **Small Stop (60 s)** at a quiet **Boathouse** for fuel + food (cannot leave train rolling solo).
* **2:30–4:00:** Rolling; **single-raider scout** fires snowballs/net from ice bank—player uses window hatch while cruise control holds.
* **4:00–6:30:** **Medium Stop (150 s)** at **Wrecked Train**; parks train safely, clears 2 scaled raiders, grabs spare parts + frees Medic (skips the 600-stud Island Cabin to beat the storm front).
* **6:30–8:00:** Rolling; **Frozen Switch** slows train to automatic crawl—player steps out, frees switch, climbs grab step back on.
* **8:00–10:00:** **Whiteout defense** inside warmed train; 1–2 boarders climb slowly at doors so solo player knocks them off easily.
* **10:00–11:30:** Docks at **Lake Station**, turns in Medic, heals, saves snapshot.

---

## 5. Activity & Place Catalog (32 Items)

| # | Activity / Place | Zone | Where it sits | Time cost | Reward | Danger | Players | Inspired by | Priority |
|---|---|---|---|---|---|---|---|---|---|
| 1 | Trackside Mail Hook | 1–4 | Trackside (grab moving) | 0 s (pass) | Coal, bandage, note | Low | 1 | Raft hook | **Must-have** |
| 2 | Passing Crate Chute / Sled Drop | 1–4 | Trackside (grab moving) | 0 s (pass) | Food, scrap, ammo | Low | 1–2 | Raft debris | **Must-have** |
| 3 | Overhead Signal Banner / Horn Trigger | 1–4 | Trackside | 0 s | Earlier storm/POI ping | None | 1 | Dead Rails / SoT | **Must-have** |
| 4 | Shovel Snow into Boiler Hopper | 1–4 | On train | 15 s chore | Water / cooling | None | 1 | Hideout | **Must-have** |
| 5 | Stoking Furnace & Heat Balancing | 1–4 | On train | Ongoing | Heat + speed | Low | 1 | Dead Rails / Hideout | **Must-have** |
| 6 | De-icing Engine Valves / Windows | 1–4 | On train (exterior ledge) | 15–25 s | Restores speed/view | Cold | 1 | Hideout / Pacific Drive | **Must-have** |
| 7 | Boarding Defense (Knock Off Climbers) | 1–4 | On train doors/ramps | 20–60 s | Keeps loot/items safe | Medium | 1–4 | Dead Rails / Road to Area 51 | **Must-have** |
| 8 | Workbench Repair & Prep | 1–4 | On train (garage) | 20–40 s | Fixes parts, crafts gear | None | 1 | Pacific Drive / Hideout | **Must-have** |
| 9 | Cooking / Medbay Triage | 1–4 | On train | 15–30 s | Food buff, clears frostbite | None | 1 | Hideout / SoT | **Must-have** |
| 10 | Spyglass / Lookout Pinging | 1–4 | On train roof/cab | 10–30 s | Tags distant POIs/flares | Cold | 1 | Sea of Thieves | **Must-have** |
| 11 | Trackside Fallen Tree / Avalanche Drift | 1, 4 | On track (forced slow/halt) | 45–90 s | Small firewood/ice loot | Cold/Ambush | 1–3 | Dead Rails / storms | **Must-have** |
| 12 | Frozen Track Switch (Siding Choice) | 2–4 | Trackside (10–25 studs) | 30–60 s | Picks safer vs. richer spur | Low–Med | 1–2 | Hideout switches | **Must-have** |
| 13 | Icicle / Bridge Clearance | 4 | On track / bridge | 45–90 s | Keeps bridge intact | High cold | 1–3 | Dead Rails bridge | **Later** |
| 14 | Quiet Hunter's Cabin | 1 | Short walk (150–250) | 45–75 s | Basic fuel, food, coat | Low | 1–2 | Dead Rails houses | **Must-have** |
| 15 | Lumber Mill | 1 | Medium walk (300–450) | 90–150 s | Bulk wood/fuel, scrap | Medium (2–4 raiders) | 2–4 | Dead Rails towns | **Must-have** |
| 16 | Ranger Tower | 1 | Short/med walk (250–350) | 60–90 s | Map reveal, flare, binoculars | Low | 1–2 | A desrt radio tower | **Must-have** |
| 17 | Small Raider Camp (Cage) | 1 | Medium walk (300–450) | 90–150 s | **Survivor rescue** + loot | Medium | 2–4 | Dead Rails Outlaw Camp | **Must-have** |
| 18 | Fishing Hut Trio | 2 | Short walk (150–250) | 45–60 s | Food, warm lantern, bait | Low (thin ice) | 1–2 | The Long Dark | **Must-have** |
| 19 | Boathouse | 2 | Medium walk (250–350) | 60–90 s | Rope, fuel, repair parts | Low–Med | 1–2 | Dead Rails barn/shed | **Later** |
| 20 | Wrecked Train on Siding | 2 | Medium walk (300–400) | 90–150 s | Parts, **rescue**, valuables | Med (raiders) | 2–4 | Dead Rails POI | **Must-have** |
| 21 | Island Cabin (Detour) | 2 | Snowmobile (600+) | 120–180 s | Rare blueprint/fuel stash | Med (cracking ice) | 1–2 | Dead Rails off-track | **Must-have** |
| 22 | Main Street / Assay Office | 3 | Fixed town stop | 180–240 s | High valuables, gear, parts | High (raiders) | 3–6 | Dead Rails Sterling | **Must-have** |
| 23 | Mine Tunnel Raid (Detour) | 3 | Snowmobile/Crawler (450+) | 180–240 s | Rich coal, ore, crawler parts | High | 2–4 | Dead Rails Sterling Mine | **Must-have** |
| 24 | Ore Yard & Crawler Shed | 3 | Town edge | 120–180 s | **Unlocks Snow Crawler** | Med | 2–4 | Hideout found cars | **Must-have** |
| 25 | Major Raider Base | 3 | Snowmobile/Crawler (600+) | 180–240 s | Survivor + rare gadgets | Very high | 3–6 | Dead Rails Castle/Fort | **Later** |
| 26 | Avalanche Shed | 4 | Trackside / short walk | 60–90 s | Shelter + emergency coal | Low | 1–2 | Pacific Drive shelter | **Must-have** |
| 27 | Weather Station (Optional) | 4 | Snowmobile (500+) | 120–180 s | Storm pause/warning + rare loot | High (deep freeze) | 2–3 | Dead Rails Tesla Lab | **Must-have** |
| 28 | Signal Flare Distress Call | 1–4 | Off-line (300–600) | 90–150 s | **Timed rescue** + bonus | Med–High | 2 | FTL beacon choice | **Must-have** |
| 29 | Crashed Supply Drop | 1–4 | Off-line (400–600+) | 60–120 s | High fuel + medkits | Med (cold/raiders) | 1–2 | Dead Rails / SoT wreck | **Must-have** |
| 30 | Raider Snowmobile Chase | 2–4 | Parallel to moving train | 45–90 s | Dropped fuel/gadgets | High | 2–4 | Dead Rails outlaw riders | **Must-have** |
| 31 | Rival Broken Sled / Barter | 1–3 | Trackside stop | 30–60 s | Trade scrap for coal | None | 1 | FTL encounters | **Later** |
| 32 | Cozy Bunk Decorating / Locker | 1–4 | On train | Anytime | Morale/saved layout | None | 1 | Hideout | **Skip for pacing** (keep existing) |

---

## 6. Top 10 Additions (In Order) & What Not to Copy

### Top 10 Most Valuable Additions
1. **Grab-while-moving trackside mail hooks & crate chutes** — Eliminates dead air at 30 studs/s without adding a single forced stop.
2. **Visible moving storm front timer** — Turns every stop into a tense *stay vs. leave* choice and stops crews from clearing 100% of every zone.
3. **Frozen track switches (forked spur choice)** — Gives crews a real tactical decision (safer route vs. richer/riskier siding) inspired by *Hideout* and *FTL*.
4. **Raider snowmobile chases alongside the moving train** — Brings *Dead Rails*' horseback ambush energy to rolling sections without stopping the train.
5. **Timed signal flare rescue events** — Creates urgent, high-emotion reasons to deploy snowmobiles mid-journey.
6. **Snow-hopper / exterior de-icing chores** — Keeps passengers physically active on board during quiet stretches without turning into dull menus.
7. **Carry-while-armed + closed-door blocking** — Borrowed from *Dead Road: RV Escape* so solo and small-crew looting feels crisp and fair.
8. **Skippable low-tier cabins vs. glowing landmark beacons** — Clear visual tiers (inspired by *A desrt* / *Dead Rails*) let players proudly skip filler stops.
9. **Trackside fallen tree / avalanche drift obstacles** — Breaks up predictable rhythm once per zone and gives Mechanics/De-icers a spotlight moment.
10. **Weather Station / optional high-risk boss-free setpiece (Zone 4)** — Delivers *Dead Rails*' Tesla Lab payoff in a kid-friendly winter theme (survive surge, weaken final storm).

### What We Should NOT Copy
* **Endless, no-destination runs** (*a dusty trip*, *A desrt*) — They cause burnout and dead air; keep our fixed 45–60 min Summit goal.
* **Tiny 0.3–0.7 L gas pump shuttles** (*A Long Road*) — Tedious busywork kills flow.
* **Physics-heavy car/wheel building & flinging parts** (*a dusty trip*, *A Long Road*) — Players rage at hours lost to glitches; keep our unblockable rail train.
* **Punishing night-only standstill** (*Dead Rails* solo) — Don't force solo players to hide doing nothing for 2.5 minutes; keep moving options viable.
* **Dark/horror gore or undead** (*Dead Rails*, *Dead Road*, *Hideout* Frostbitten) — Keep our bright, kid-friendly raider gangs and cold-only stakes.
* **Forced stops every 90 seconds** — Treat 90 s as POI *sighting* cadence, never mandatory halts.

---

## 7. Kit Inventory & Missing Props

### Existing Exported Assets (`exports/*.glb`)

**`Models/v6-forest-kit/exports/` (27 files):**
`Cupboard.glb`, `DeadPine.glb`, `FootBridge.glb`, `ForestLodgeCamp.glb`, `HuntersLodge.glb`, `LogStack_Large.glb`, `LootChest.glb`, `LootSack.glb`, `LumberMill.glb`, `PineCluster_Far.glb`, `RaiderBanner.glb`, `RaiderBarricade.glb`, `RaiderBeacon.glb`, `RaiderCage.glb`, `RaiderGate.glb`, `RaiderTent_Large.glb`, `RaiderTent_Small.glb`, `RaiderWatchPlatform.glb`, `RangerTower.glb`, `RepairShed.glb`, `SnowDrift_A.glb`, `SnowDrift_B.glb`, `Stump.glb`, `SupplyCrate_Open.glb`, `ToolLocker.glb`, `TrailMarker.glb`, `WreckedWagon.glb`.

**`Models/v7-lake-kit/exports/` (20 files):**
`Boathouse.glb`, `Buoy.glb`, `FishRack.glb`, `FishingHut_A.glb`, `FishingHut_B.glb`, `FishingHut_C.glb`, `IceHole.glb`, `IceSlab_A.glb`, `IceSlab_B.glb`, `IceWarningSign.glb`, `IslandCabin.glb`, `LakeSignalTower.glb`, `LakeStationCamp.glb`, `Pier_End.glb`, `Pier_Straight.glb`, `PressureRidge.glb`, `ReedClump.glb`, `RowBoat.glb`, `WreckedTrain_Car.glb`, `WreckedTrain_Engine.glb`.

**`Models/v8-mining-kit/exports/` (33 files):**
`AssayOffice.glb`, `BarrelStack.glb`, `Boardwalk.glb`, `BrokenFence.glb`, `CoalSack.glb`, `CrawlerShed.glb`, `GeneralStore.glb`, `Headframe.glb`, `HighPassOutpostCamp.glb`, `HouseRow_A.glb`, `HouseRow_B.glb`, `MineCart.glb`, `MineCart_Tipped.glb`, `MineEntrance.glb`, `MineTunnel_Chamber.glb`, `MineTunnel_Corner.glb`, `MineTunnel_Junction.glb`, `MineTunnel_Straight.glb`, `MinersBunkhouse.glb`, `MiningStation.glb`, `OreCrane.glb`, `OrePile_A.glb`, `OrePile_B.glb`, `OreTipple.glb`, `PlatformPiece.glb`, `RailTrack_Mine.glb`, `RockSlide.glb`, `Saloon.glb`, `Smelter.glb`, `StreetLamp.glb`, `TownHall.glb`, `WaterTower.glb`, `Workshop.glb`.

### Missing Props / Buildings Needed Only Beyond Existing Kits
* **Trackside interactive props (shared Zones 1–4):**
  1. `MailHookPost` (grab-while-moving gantry + hanging sack/hook)
  2. `CrateChute_Trackside` (passing supply slide/rack)
  3. `TrackSwitch_Lever` + `TrackSwitch_Sign` (animated spur lever)
  4. `FallenTree_Track` (destructible/clearable obstacle for Zone 1)
  5. `SignalFlare_Beacon` (vertical light pillar + smoke canister for distress calls)
  6. `CrashedSupplyDrop` (parachuted pod/crate for off-line detours)
* **On-train / dynamic props:**
  7. `SnowHopper` (feed snow into train boiler/water tank)
  8. `RaiderSnowmobile` (enemy variant for rolling chases)
* **Zone 4 — Mountain Pass (no `v9` kit exported yet):**
  9. `AvalancheShed` (covered timber snowshed over track)
  10. `WeatherStation` (Zone 4 optional setpiece with dish/antenna)
  11. `TunnelPortal` & `TunnelSection` (cliff rail tunnel pieces)
  12. `MountainBridge_Span` (viaduct/cliff trestle)
  13. `SummitRefugeCamp` (destination checkpoint + finale platform)

---

## 8. Evidence Gaps (What Could Not Be Found)
* **Exact stud/meter distances from the road or rails** for POIs in *all eight* Roblox games (only *Dead Rails*' linear km intervals, *a dusty trip*'s 300 m / 7 km / 35 km milestones, and general qualitative descriptions were published).
* **Run completion times and stop counts** for *Hideout*, *Road to Area 51*, *Dead Road: RV Escape*, *A desrt*, *Cross Country*, and *A Long Road*.
* **Detailed player-complaint threads** specifically for *Hideout*, *Cross Country*, and *Road to Area 51* (newer/smaller Reddit footprints compared to *Dead Rails* and *a dusty trip*).
* **Official passenger-idle metrics** (how long players actually wait in vehicles before leaving)—our 25–40 s small-moment target is a design estimate based on qualitative complaints across *Dead Rails* and *a dusty trip*.
