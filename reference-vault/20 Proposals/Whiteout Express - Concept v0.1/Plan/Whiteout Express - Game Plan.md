# Whiteout Express — Game Plan

**Version:** 0.22 · **Updated:** 2026-12-22 · **Status:** Draft proposal (not approved)
*"Whiteout Express" is a working title.*

## 1. Pitch

A frozen world and one last train. It is your transport, your home and your shelter. Cross an endless winter, survive brutal storms, fend off raider gangs and rescue stranded survivors who join your crew. Play solo or with up to 8 players: the bigger the crew, the harsher the journey.

## 2. Pillars

| Pillar | What it means |
|---|---|
| Weather is the enemy | Storms are live events you prepare for and survive, not a backdrop. |
| The train is home | Heat it, fuel it, repair it, upgrade it, decorate it. |
| Explore off the line | Deploy snowmobiles to reach places the rails can't. |
| Rescue builds your crew | Every survivor saved makes the vehicle stronger, and hungrier. |
| Scales 1–8 | Friendly solo; harder and richer with more players. |

## 3. Audience and tone

- Kids and modern Roblox players. Bright, stylized, cozy-winter adventure with danger.
- No blood or death. Defeated enemies are knocked out, frozen or poof away.
- Target maturity rating: Minimal or Mild.

## 4. Decisions so far

| Topic | Decision | Status |
|---|---|---|
| Players | Solo and co-op up to 8; difficulty scales with player count | Decided |
| Main threat | Harsh weather | Decided |
| Mobs | Human raider gangs (standard Roblox characters, no gore) | Decided |
| Rescues | Freed survivors join as NPC crew with perks | Decided |
| Launch setting | Winter only; other weather regions later | Decided |
| Run structure | Fresh vehicle every run; permanent upgrades and vehicle types between runs | Decided |
| Monetization | Revives, extra storage, weapons, paid vehicle types, upgrade credits | Decided (details open) |
| Main vehicle | Train on a fixed line; obstacles are cleared by the crew, never a dead end | Decided |
| Side vehicle | Deployable snowmobiles with limited fuel for off-line trips | Decided |
| Run length | 45–60 minutes to a fixed destination at launch; endless mode as an update | Decided |
| Map | Four zones; track sections and loot spots are shuffled each run, camps stay fixed | Decided |
| Checkpoints | Mountain-style camps along the line; progress snapshot at each camp | Decided |
| Team wipe | Vote: continue from last camp (2 free, then Robux) or restart from the beginning (free) | Decided |
| Knocked out | Robux revive on the spot, bandage revive (injured), or carry to the train medbay (free) | Decided |
| Train cars | Engine, storage/fuel, bunk car, medbay, garage | Decided |
| Personal bunks | Random spot each run; your furniture layout saves; starting kit goes in your locker | Decided (8-player layout proposed) |
| Injuries | Legs, arms, head, frostbite and freezing effects | Proposed |
| Disconnects | Easy rejoin to the same run; progress kept; camp snapshots also saved to DataStore | Decided |
| Train wear | Weather wears the train down; crews maintain it. The closer the storm, the faster it wears | Decided (numbers open) |
| Chasing storm | A visible storm follows the train, so crews can't loot everything | Decided (numbers open) |
| Staying busy | Nine activities: grabs, storm, switches, chases, flares, chores, blocked track, readable places, weather station | Decided |
| Loose items | Useful items lie around in the world, not only in chests | Decided |
| Character needs | Players watch their own health, warmth, hunger and thirst; staying well fed gives small boosts, running low weakens you | Decided (numbers open) |
| Backpack | Worn on the back; holds what you pick up | Decided (size proposed) |
| Barricades | Picked-up materials can block doors and openings; they have durability by tier and raiders can break them, doors too | Decided (numbers open) |
| Name | — | **Open** |

## 5. Core loop

Travel → storm warning → prepare the train → survive the storm and raiders → stop, or send snowmobiles out to loot and rescue → upgrade → repeat. Distance is progress; reach the destination to win the run.

**Between runs:** spend earned currency on permanent upgrades and new vehicle types, then start a fresh run.

## 6. Weather (launch: winter)

| Event | Effect |
|---|---|
| Snowfall | Baseline cold; drifts slowly build up on the route |
| Blizzard | Fast body-heat loss outside; engine and heater strain |
| Whiteout | Near-zero visibility; raider ambushes more likely |
| Ice storm | Parts ice over; must de-ice to keep moving |
| Deep freeze | Everything drains faster; heaters are critical |

**Player survival:** health, warmth, hunger and thirst; see 7h. Screen frost instead of graphic frostbite. Going outside is a timed risk.

## 7. Vehicle and crew jobs

| Job | Role |
|---|---|
| Driver | Controls speed and stops (automatic on a train) |
| Stoker | Keeps the engine and heaters hot |
| Mechanic | Repairs worn and broken parts |
| De-icer | Clears ice and snow drifts |
| Defender | Turrets and fighting off boarders |
| Looter | Runs into stops for supplies and rescues |

More players means more cars or modules, and more systems that can fail.

**Why a train:** a clear path, no steering physics, and nobody stuck driving, so everyone has a job.

## 7-2. Train wear and maintenance

The train starts each run in working order. Weather slowly wears it down, and the crew keeps it alive.

**How fast it wears (proposed)**

| Situation | Wear |
|---|---|
| Clear weather, well ahead of the storm | Slow |
| Blizzard, ice storm or deep freeze | Faster |
| Storm close behind | About twice as fast |
| Inside the storm | About three times as fast, plus sudden breaks |
| Docked at a camp | None |

**What wears (proposed)**

| Part | Worn | Broken | Fix |
|---|---|---|---|
| Windows | Cracks and frost | Cold air blows in, the car cools | Glass or boards |
| Doors | Stick and rattle | Raiders open them faster | Wood and scrap |
| Roof and walls | Drips and drafts | That car loses heat faster | Scrap plates |
| Boiler and pipes | Steam leaks | Burns more fuel, lower top speed | Metal parts |
| Lamps | Flicker | Darker, harder to see ahead | Lamp oil or bulbs |

- **You can see it:** cracks, steam, frost and flickering lamps show what needs work. No menu needed.
- **Quick fix or good fix:** a patch from scrap holds for a while. A proper repair needs better parts and lasts longer.
- **Reinforce:** rare parts from big loot places add storm shutters, stronger doors or plating. These start stronger and wear more slowly for the rest of the run.
- **Fair to kids and solo players:** a broken part makes life harder but never ends the run or stops the train. The train always keeps a minimum speed, so one mistake can't snowball. Solo trains wear more slowly.
- **Camps** offer a paid full repair.

## 7a. Train cars and personal bunks

| Car | What's in it |
|---|---|
| Engine | Driver controls, furnace |
| Storage car | Fuel, food, shared loot |
| Bunk car | Four personal rooms you can furnish, along a side walkway |
| Medbay | Beds, heater, medical supplies |
| Garage car | Always last. Workbench, a side door with a fold-down ramp for two snowmobiles, and a rear ramp for the big snow crawler |

**What you start with**

| When | What you get |
|---|---|
| Start | Engine, half-empty storage car, bunk car with just beds and lockers (your saved furniture still loads) |
| Camp 1 | Garage car and one snowmobile |
| Camp 2 | Medbay car and the second snowmobile (proposed) |
| Mining town | The broken-down snow crawler |

- **Earning cars:** new cars sit broken down at camps. Gather parts to fix them and hook them up, so the train visibly grows.
- **Before the medbay:** a basic cot in the bunk car handles respawns and recovery, but slower.
- **Permanent upgrades** can let you start with a bit more, like one snowmobile.
- **Crews of 5 to 8** still start with a second bunk car.

**Getting on board**

- The train floor sits high, about 5.5 studs above the rails. Players jump in, with a grab step at each side door for spots where the ground is lower.
- Raiders can't walk in. They climb slowly at a door, so you can see them coming and knock them off.
- The garage ramps are the weak spot: leave one down and raiders can walk right in.

**Fitting 8 players (proposed):** each bunk car holds 4 players, one room each, with a walkway along one side. Crews of 5 to 8 get a second bunk car. Each room is about 11 x 13 studs with solid side walls and a wide open front, so the car feels roomy. A curtain closes the front when you want privacy.

**Sizes (proposed):** carriages are 35 x 18 studs inside (widened after the first walkthrough); the bunk car is about 46 long to fit the rooms. The engine is a full locomotive with a long boiler and a smaller cab. The older plans in `Sketches/train-floor-plans.png` still show 15 wide.

**Your bunk**

- You get a random bunk each run, and your saved layout loads into it. All bunks are the same size, so every layout fits every spot.
- The layout and the furniture you own are permanent and carry over between runs.
- If you rejoin mid-run, you get the same bunk back.
- Only you can move your furniture.

**Your locker**

- Each bunk has a personal locker. Your starting kit and bought items appear there at the start of a run.
- You can store loot in it. Slots are limited, and raiders can't steal from it (proposed).
- Contents are part of the camp save, then reset with a new run. Furniture does not reset.

## 7b. Snow vehicles (deployable)

Fixes the classic rail problem: lots of interesting places, but the train can only stay on one line.

| Vehicle | Seats | Storage | Best for |
|---|---|---|---|
| Snow crawler (one) | 1, driver only | Very large open cargo bed; can carry an injured teammate lying down | Hauling big loot and rescues. Slow, and burns far more fuel than a snowmobile |
| Snowmobile (two, up to four with upgrades) | 2 | Box and rack at the back, optional tow sled | Fast scouting and small loot runs |

- Launched from a garage car on the train; the train can keep moving while crews are out.
- **No crawler-only runs:** the crawler has its own small tank, burns fuel fast and seats only the driver, so it is for planned hauls. If the tank runs dry it stops until someone brings fuel.
- **Limited fuel:** a range meter shows how far you can go and still get back. Fuel is shared with the train, so every trip costs the crew.
- Used to reach off-line raider camps, cabins, crashed supply drops and stranded survivors.
- **Risk:** storms cut range and visibility; run out of fuel and you walk back in the cold. Carry space is limited, so which vehicle you take is a choice.
- **Return:** catch up with the moving train, or a teammate slows it down for you.
- **Scaling:** none at the start. You earn the garage and first snowmobile at Camp 1, a second snowmobile at Camp 2 (proposed) and the crawler in the mining town. Upgrades raise it to four snowmobiles (proposed) and add fuel tanks, cargo sleds and headlights.
- **Solo:** the train can be parked safely while you go out.

## 7c. Camps (checkpoints)

Mountain-expedition style: real camps you would expect on a long climb, one at the end of each zone.

| Camp | Zone it ends |
|---|---|
| Base Camp (start) | — |
| Camp 1: Forest Lodge | Frozen forest |
| Camp 2: Lake Station | Frozen lake |
| Camp 3: High Pass Outpost | Abandoned mining town |
| Destination: The Summit Refuge | Mountain pass; run complete |

At each camp:

- **Safe zone:** no storms or raids while docked; warm up and heal.
- **Trader:** refuel, repair, buy and sell; drop off rescued survivors for rewards.
- **Revive:** knocked-out teammates come back.
- **Checkpoint:** reaching a camp saves a snapshot of the run (see below).
- **Short timer:** a storm front pushes you to leave, so camps are a breather, not a hideout.

## 7c-2. The route

**Size (proposed):** about 45,000 studs. At roughly 30 studs a second that is 25 minutes of rolling, plus 20 to 35 minutes of stops. Each zone is about 11,000 studs.

| Zone | Places to stop | New danger |
|---|---|---|
| 1. Frozen Forest | Cabins, lumber mill, ranger tower, small raider camp | Snowfall and first blizzard |
| 2. Frozen Lake | Fishing huts, wrecked train, boathouse, island | Cracking ice, whiteout |
| 3. Abandoned mining town | Main street, mine tunnels, ore yard, raider base, broken-down crawler | Big raids, ice storm |
| 4. Mountain Pass | Tunnels, cliffs, bridges, avalanche shed, weather station | Deep freeze, worst storms |

**Where loot places sit**

- Lootable houses and raider camps are visible from the train but never right beside the track. Reaching one means leaving safety.
- Camps are the exception: they have a platform at the track.

| Place | Distance from the track (proposed) | How you get there |
|---|---|---|
| Small cabins | 150–250 studs | 10–15 second walk |
| Lumber mill, raider camp | 300–450 studs | 20–30 second walk, or a snowmobile |
| Rare big loot | 600+ studs | Snowmobile |

- No published distances were found for similar games, so these get tested by walking them.
- **A place to loot every 75–90 seconds of travel**, with small finds between. Crews should stop at only 2–3 per zone and skip the rest. Long empty gaps are a common complaint in similar games.
- **Two signals per place:** something tall or glowing you can see (tower, chimney smoke, lit windows), plus a trackside sign or the horn, because storms hide the view.
- **Something different inside:** each building type needs its own shape, and rooms and loot change between runs. Repeated buildings are the other common complaint.
- **More loot, more danger:** cabins are quiet, mills have a few raiders, big camps are guarded.

**How shuffling works (proposed)**

- The line is made of hand-built sections about 1,000 studs long. Every section starts and ends the same way, so any two in a zone can join.
- Quiet sections and stop sections are mixed so the crew always gets a breather between stops.
- Always there: the camps, the mining town, and enough fuel and parts to reach the next camp.
- Shuffled: section order, which stops appear, loot spots, raider spots and rescues.
- The order is saved with the run, so rejoining or continuing from a camp gives you the same map.
- For launch: about six section designs per zone, plus the camps, the town and the pieces between zones.
- Only the area near you loads. Dropped backpacks and thieves are remembered even when the train has moved on.

## 7c-3. Staying busy

Goal: always something to do, without a train that barely moves. Based on research into the eight reference games ([report](../Research/Staying%20Busy%20-%20Research.md)). Timings are estimates to playtest.

| Target | Number |
|---|---|
| Moving / stopped | About half and half in a 52-minute run |
| Something small while rolling | Every 25–40 seconds |
| Small stop (cabin, hut) | About 1 minute |
| Medium stop (mill, wreck, raider camp) | About 2 minutes |
| Mining town | 5–6 minutes |
| Camp | 1–2 minutes |

**The nine activities**

1. **Grab while moving:** mail hooks and hanging supply sacks beside the track.
2. **The chasing storm:** a storm wall you can see behind you. Linger and it catches up: more wear, more cold, less visibility. You always get a clear warning first, and camps hold it back.
3. **Track switches:** choose the safe line or the richer, riskier one. Launch with one per run; add more if it is fun.
4. **Raider snowmobile chases** beside the moving train.
5. **Distress flares:** a timed rescue away from the track.
6. **Passenger jobs:** repairs, shovelling snow for the boiler, scraping ice, lookout, cooking.
7. **Blocked track:** a fallen tree or snow drift the crew clears, about once per zone.
8. **Readable places:** plain cabins are easy to skip; tall or glowing places are worth a stop.
9. **Weather Station** in the Mountain Pass: a hard optional raid that weakens the final storm.

**Loose items**

- Useful things lie around in plain sight: coal lumps, firewood, cans, scrap, tools, blankets, lamp oil.
- **Where:** beside the track at slow spots, on paths to loot places, inside buildings, around wrecks and at camps.
- Small loose items fill the walk between big rewards; chests keep the better loot.
- They are shuffled each run, easy to spot against the snow, and limited by what you can carry.
- Bulky items such as logs and coal sacks are carried by hand or loaded on a snowmobile.

## 7d. Checkpoint saves and team wipes

**Snapshot saved on arriving at each camp:**

- Train: cars, upgrades, damage, fuel, heat
- Every player's inventory and equipped weapons
- Rescued survivors on board
- Snowmobiles and their fuel
- Distance, zone, run timer, revives used

**When the whole team is knocked out**, a short vote timer offers:

| Option | Cost | Result |
|---|---|---|
| Continue from last camp | 2 free per run for the team, then Robux | Run reloads from the last camp snapshot |
| Restart from the beginning | Free | Fresh run from Base Camp |

Rules:

- Majority vote; if the timer runs out with no Robux purchase available, the default is restart from the beginning.
- One player can buy the Robux continue for the whole team (developer product).
- No forced purchase prompts, important for a kids audience.

## 7e. Disconnects and rejoining

Goal: a connection drop never costs a player their progress.

- **Each run is its own private server** for that crew.
- **Rejoin button:** if you drop, the lobby shows "Rejoin your run" and sends you straight back to the same server.
- **Your spot is held:** your character's inventory and stats are kept on the server for a few minutes, and you respawn on the train.
- **Whole crew drops or the server crashes:** the last camp snapshot is also saved to a DataStore, so the crew can resume from that camp.
- **Host leaves:** another player takes over; the run carries on.

## 7f. Knocked out (one player down)

When a player is knocked out but teammates are still up, they have three ways back:

| Way back | Cost | Result |
|---|---|---|
| Revive on the spot | Robux (developer product) | Back up immediately, full health |
| Bandage revive | A bandage item; a teammate holds a button for a few seconds | Back up on the spot, but low health and injured |
| Medbay | Free | A teammate carries them, usually on a snowmobile, to the train's medbay car; full revive and injuries treated. Before you have a medbay, the bunk car cot does this more slowly |

- Knocked-out players get colder over time and show a timer; teammates see a marker.

**If nobody helps before the timer runs out:**

- The player respawns in the train's **medbay** (or on the bunk car cot before you have one), injured, and is still counted as **down**.
- **Recovery timer:** while it runs they can walk around the train but cannot interact with anything (no using items, looting, fighting or driving).
- **Lying in a medbay bed** makes the recovery timer run faster.
- **Their backpack** (worn on their back, holding their inventory) drops where they went down. It is a physical object teammates can drag back to the train or load onto a snowmobile.
- **Raider steal:** if raiders knock you out, one raider grabs 1–2 random items from your backpack and runs back toward its camp. Knock that raider out to get the items back (it drops a loot sack). Weather knockouts steal nothing.
- **Never stolen:** equipped weapon and anything bought with Robux.
- **Backpacks never disappear**, even if the train leaves them behind.
- **Markers:** your dropped backpack and any raider carrying your items show an on-screen marker with distance. Teammates see them too.
- **Thieves stay put:** a raider holding stolen items does not despawn unless the crew is very far away (for example, a full zone behind). If that happens, those items are lost.
- **Wipe rule:** players recovering in the medbay count as down. If everyone else goes down too, it's a team wipe and the vote (7d) starts.

## 7g. Injuries and cold effects

Stylized and kid-friendly: limp animations, screen effects and icons, no blood.

| Injury | Effect | Main cause |
|---|---|---|
| Legs hurt | Walk slower, can't sprint | Falls, raider melee, bandage revive |
| Arms hurt | Slower aim and actions, can't carry heavy loot | Raider hits |
| Head hurt | Blurry edges, dizzy wobble | Heavy hits |
| Frostbite (hands) | Slower interactions, weapon sway | Long time outside |
| Frostbite (feet) | Slower movement | Long time outside, deep snow |
| Freezing (body) | Take more damage, slower stamina recovery | Low body temperature |

Treatment: bandages fix one injury partly, medkits fully, and the medbay or a camp fixes everything. Warming up by a heater removes frostbite over time.

Scope note: launch with these 6 effects only. More detail per body part can come later if players like it.

## 7h. Character needs

Four meters for each player, always on screen (proposed):

| Meter | Goes down when | Goes up when | At zero |
|---|---|---|---|
| Health | Raider hits, falls, freezing, starving | Bandages, medkits, medbay; slowly when warm and fed | Knocked out |
| Warmth | Outside, in storms, in a cold or leaking car | Heaters, campfires, coats, blankets, hot cocoa | Freezing: health drops slowly |
| Hunger | Slowly all the time, faster when sprinting | Food; cooked food fills more | Weakest stats, then health drops slowly |
| Thirst | Slowly all the time, faster when sprinting or fighting | Melted snow, tea, soup, hot cocoa | Weakest stats, then health drops slowly |

**Rewards for looking after yourself (proposed numbers)**

| Hunger and thirst | Effect |
|---|---|
| Both above 75% for 2 minutes | **Well fed:** +5% speed, +10% stamina, warmth drops 10% slower |
| Kept up for 6 minutes | **Thriving:** +8% speed, +20% stamina, warmth drops 20% slower, 10% faster repairs, slow healing |
| 40–75% | Normal |
| 15–40% | -5% speed, -15% stamina, slower healing |
| Under 15% | -12% speed, -30% stamina, no healing, warmth drops faster |

- The lower of the two decides your level, so both matter.
- Drop below 75% and the bonus fades after about 20 seconds, so one late meal doesn't throw it away.
- **Good food matters:** a cooked meal at the train gives a longer boost than a can. Hot drinks fill thirst and warm you up. Eating together adds a little extra time.
- **Slow meters:** about one or two meals and drinks per zone. Snow is everywhere, so water only needs a warm stove.
- Boosts stay small, so they help without being required, and they can't be bought with Robux.
- Warmth stays the main pressure.
- Clear warnings before anything hurts: icons, a shiver, frost at the screen edge, a rumbling stomach.
- Sprinting uses a short stamina bar that refills by itself. It replaces the earlier energy meter.

## 7i. Backpack and carrying

- Everyone wears a backpack that holds what they pick up. **Start size (proposed): 10 slots**; bigger packs can be found or unlocked.
- Small things stack: cans, coal lumps, bandages, nails.
- **Bulky things don't fit:** logs, sheet metal and coal sacks are carried in your hands or on a snowmobile. You move slower and can't fight while holding one.
- The pack is visible on your character and fills out as it gets full.
- Empty it into the storage car or your locker. Storage is shared; lockers are personal.
- If you are knocked out it drops, following the rules in 7f.

## 7j. Barricades and durability

Materials you pick up can be used to block doors, windows and openings, on the train and in buildings. Raiders can break them, and can break doors too.

| Tier | Material | Strength (proposed, wood = 1) | Found |
|---|---|---|---|
| 1 | Furniture, crates | 0.5 | Everywhere |
| 2 | Wood planks, logs | 1 | Cabins, mill, forest |
| 3 | Scrap metal | 2 | Wrecks, workshops |
| 4 | Sheet metal | 3.5 | Mining town, raider bases |
| 5 | Reinforced steel | 6 | Rare: smelter, weather station |

- **Doors use the same tiers:** the train starts with wooden doors and can be upgraded.
- **You can see the damage:** dents, cracks, then loose pieces before it breaks.
- **Repair** with the same material or better. Broken pieces drop a little scrap.
- **Place it:** hold the item, see an outline, place it. It snaps into doorways and windows, and can stand on open ground as cover.
- **Your crew is never locked in or out:** any crew member can open or take down a barricade. Raiders have to break it.
- **It buys time, not safety:** bigger raiders hit harder, and groups break things faster. A barricade should give the crew time to fight back, repair or get the train moving.
- A limit on placed pieces per crew keeps the game running smoothly.
- Tools and gadget weapons also wear down with use and can be repaired at the workbench. Bought weapons never break for good.

## 8. Raiders

- Desperate survivor gangs with a clear look: goggles, scarves, team colours.
- They attack hardest when you are weakest: during storms or while stopped.
- **Waves:** big raids come in groups that try doors and windows, and break through barricades at the weakest spot.
- Gadget weapons: snowball launchers, freeze rays, net and foam guns, shovels, frying pans.
- Launch with 2–3 raider types (for example: scout, brute, boarder).

## 9. Rescue system

Raider camps hold survivors in cages or ice blocks. Free them, then walk them back through the cold.

| Survivor | Perk |
|---|---|
| Mechanic | Slower breakdowns |
| Cook | Better food |
| Medic | Treats cold damage |
| Stoker | Holds heat during storms |
| Scout | Earlier storm warnings |

Trade-off: survivors also need heat and food. The key decision: risk a rescue, or outrun the storm?

## 10. Scaling (1–8 players)

- **Harder:** storm intensity, raider count and toughness, resource drain.
- **Easier:** more hands for simultaneous jobs; extra cars or modules.
- **Solo help:** auto-stoker or cruise control, smaller vehicle, longer storm warnings.
- **Rewards:** bonus loot per extra player so big crews feel worth it.

## 11. Monetization

| Item | Type | Note |
|---|---|---|
| Solo revive on the spot | Developer product | When knocked out and teammates are still up |
| Team continue | Developer product | After the 2 free continues; one player buys for the whole team |
| Extra inventory storage | Game pass | Permanent |
| Weapons | Product or pass | Side-grades, so free players can still win |
| Premium train types | Game pass | Paid only |
| Snowmobile skins / models | Game pass | Cosmetic or side-grade |
| Upgrade credits | Developer product | Speeds up permanent upgrades |

No paid random crates. If ever added: published odds and a policy check.

## 12. Launch scope (MVP)

- One winter route with 4 zones: forest, frozen lake, abandoned mining town, mountain pass. Shuffled sections.
- 5 weather events, 1 starter train (engine, storage, bunk car) that gains a garage car and a medbay car during the run.
- 1 snow crawler and 1 snowmobile type, with fuel, range meter and cargo.
- 2–3 raider types plus camps; 5 survivor perks.
- Health, warmth, hunger and thirst with small boosts; backpacks; barricades with material tiers.
- Train wear and repair, the chasing storm, loose items and the nine activities in 7c-3 (one track switch per run).
- Lobby → run → results screen; 1–8 player scaling.
- Permanent upgrades, 2–3 vehicle types, the shop.

## 13. Development phases

| Phase | Goal | Done when |
|---|---|---|
| 0. Pre-production | Lock vehicle, run length, name; greybox route | Decisions signed off; route greybox walkable |
| 1. Core prototype | Vehicle moves along the route; interior is a shelter; body temperature; one storm | 1 and 4 players can ride, go outside and freeze |
| 2. Survival systems | All 5 weather events, crew jobs, fuel, heat, repairs, loot stops | A full run is possible without enemies |
| 3. Raiders and rescue | Raider AI, camps, knockouts, survivor perks | Raids and rescues work at 1, 4 and 8 players |
| 4. Meta and shop | Currency, upgrades, vehicle types, products, passes, saving | Progress saves; purchases verified in Studio |
| 5. Content and polish | 4 zones, art, audio, UI, mobile, performance | Playable on phone and PC at target FPS |
| 6. Test and launch | Private test, balance, launch | Playtests at 1/4/8 pass the launch checklist |

## 14. Post-launch roadmap

- Endless mode.
- New weather regions: sandstorm desert, acid-rain swamp, heatwave badlands.
- More vehicles, cars and cosmetics; boss storms; seasonal events.

## 15. Tools

- **Roblox Studio MCP:** building, scripts, playtests, captures.
- **Blender MCP:** vehicle, props and environment models.
- **rbx-headless:** testing pure logic (economy, scaling, inventory).
- **Official Studio:** final checks for visuals, mobile, multiplayer and saving.

## 16. Risks

| Risk | Mitigation |
|---|---|
| Too similar to Hideout / Dead Rails | Weather as the enemy, raiders, rescues, 8 players, snowmobile exploration |
| Players lost off the line | Range meter, train beacon, safe return rules |
| 8-player performance | Bounded raider counts; budget testing early |
| Pay-to-win perception | Side-grade weapons; free path to every non-premium vehicle |
| Repairs feel like a chore | Slow wear, quick visible fixes, shared between players, slower for solo |
| Falling behind can't be recovered | Minimum train speed, storm slows near the train, camps push it back |
| Scope creep | Winter only at launch; stick to the MVP list |

## 17. Open questions

1. Final name.
2. Exact prices (revives, team continue), currency name and upgrade tree.
3. Whether the second snowmobile comes at Camp 2 (proposed).
4. Wear speed, storm speed and repair costs (tuned in the prototype).
5. Meter speeds, backpack size and barricade strength (tuned in the prototype).

## Change log

| Version | Date | Change |
|---|---|---|
| 0.1 | 2026-12-21 | One-page concept |
| 0.2 | 2026-12-21 | Full plan: decisions, monetization, phases, risks |
| 0.3 | 2026-12-21 | Train chosen; deployable snowmobiles added |
| 0.4 | 2026-12-21 | Fixed destination; mountain-style camps as checkpoints |
| 0.5 | 2026-12-21 | Checkpoint snapshots; 2 free team revives then Robux; free restart from last camp |
| 0.6 | 2026-12-21 | Wipe vote (continue from camp or restart); disconnect rejoin and saved progress |
| 0.7 | 2026-12-21 | Knocked-out options (Robux, bandage, medbay); injury and cold effects |
| 0.8 | 2026-12-21 | Medbay respawn with recovery timer; dropped physical backpacks; medbay counts as down |
| 0.9 | 2026-12-21 | Raiders steal 1–2 random backpack items on knockout; recoverable; paid items protected |
| 0.10 | 2026-12-21 | Backpacks never disappear; markers with distance for backpacks and thieves; thieves persist unless very far |
| 0.11 | 2026-12-21 | Car list set; furnishable personal bunks that save; personal lockers |
| 0.12 | 2026-12-21 | Scaled floor plans; bunks 14 x 5 studs; garage ramp moved to the rear |
| 0.13 | 2026-12-22 | Cars widened to 18 studs; real locomotive engine; 8-seat snow crawler plus 2-seat snowmobiles with storage |
| 0.14 | 2026-12-22 | Bunk car changed to four open-front rooms, 11 x 13; crawler is now a one-seat cargo hauler with heavy fuel use |
| 0.15 | 2026-12-22 | Train raised so you jump in and raiders must climb; smaller starting train, with cars and vehicles earned at camps |
| 0.16 | 2026-12-22 | Garage gets a side door and ramp for snowmobiles; the crawler keeps the rear ramp |
| 0.17 | 2026-12-22 | Map: four zones with the mining town, shuffled sections, 45–60 minute runs; crawler found in the mining town |
| 0.18 | 2026-12-22 | Route and mining town sketches approved; loot places visible from the train but set back from the track |
| 0.19 | 2026-12-22 | Loot place distances, stop spacing and signals added from research into 12 travel games |
| 0.20 | 2026-12-22 | Train wear and maintenance, chasing storm, loose items and nine activities added; crews skip some loot places |
| 0.21 | 2026-12-22 | Character needs (health, warmth, hunger), backpack rules, barricades and doors with durability tiers |
| 0.22 | 2026-12-22 | Thirst added; staying fed and hydrated gives small stat boosts, running low weakens you |
