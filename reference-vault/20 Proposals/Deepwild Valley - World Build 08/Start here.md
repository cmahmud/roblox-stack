# Deepwild Valley • World Build 08
This is a separate local exploration expansion, based on the frozen, byte-verified Wildlight Valley Build 07. Open the `.rbxlx` in Roblox Studio and press Play. No assets or places were published; economy and UI scope are unchanged.

## Where to explore
- **Reedglass Soundings:** Look underwater along the eastern bank of Reedglass Lake. Two swim openings connect through the turquoise and amber grottos. Follow the moving lampweed, moon rays and lantern jellies. Surface water and the boat lane remain open.
- **Lanternfold:** From the eastern end of Bluecap Bridge, follow the path into the oversized flowering grove. Stop near the rocks and roots to spot Rusk and Locket.
- **Frostline:** The eastern transfer joins the mine gallery, Lantern Hoist and cable car with a high landing by Glassmouth. Ride through open automatic gates; walk onto a seat to sit without a prompt. The lake packet is a separate boat connection.
- **Three elder eyries:** Caldera is over Coalheart Kiln; Hoarfrost roosts in Glassmouth; Cumulon favors the Lightning Cradle. The small drakes remain. The elders' breath is visual only, not a weapon or damage system.
- **Rainbell:** Follow the path west of Red Hart Lodge. Step on Rain, then Root, then Bloom to open the chamber. Step on START inside to chase four lights. No currency, items or persistent rewards.
- **Weather:** Seasons cycle every fifteen server minutes and begin in summer. The established twenty-minute day remains. Aurora needs dark, and rare events are timed, not progression unlocks. Winter shelf ice is visual and not traversable as a new bridge. Storm droplets and camera motion stop indoors or when reduced motion is set; no lightning damage.

## Review boundary
This is a local iteration, not artistic or production approval. Studio screenshots are actual views; time, season, and weather were set via Studio-only preview controls for some captures. No claims of production, multiplayer, or mobile coverage.

## Verification notes
- Reopened the exact local 08 file in the same Studio instance. Native cave readback confirmed 903 of 903 sampled points underwater, with no solid intrusions. The legacy writer initially left mixed liquid/solid occupancy; the final Edit installer writes and verifies the three terrain voxel channels.
- Swam the continuous 11-leg route (about 168 studs) from one entrance to the other without repositioning after the initial test start. Studio reported Swimming throughout all 216 sampled frames. All nine new creatures were active near the camera.
- Walked the five glade legs and all 13 temple test legs. Verified wrong-order feedback, unlocking the gate, active target light, four-light victory, and walking back outside. Updated and photographed the readable stone text separately.
- All four transit lines cleared the corridor sample audit (4,320 native terrain rays and independent oriented-box sweeps). Actual in-Studio passenger verification is described below; static clearance does not replace multiplayer testing.
- Tested actual storm/meteor event timing, sheltered rain suppression, color grade above and below water, native reflective water changes, seasonal visuals and the aurora. Harvest, winter and spring are appearance changes, not changes to core routes or rewards.
- Native parallel work: requested GPT-6.3 Astra Persistent for the elders and transit, and Ultra for aquatics, Lanternfold, Rainbell, and independent QA. The runtime did not expose independent model/effort attestation.
- In Studio, the elder rigs showed all three breath counters firing, flights for each, and new landings for Caldera and Cumulon. Hoarfrost began perched and was later seen taking off and gliding. Independent saved-geometry review found no folded-wing intersections in the tested roost poses.
- Final saved audit: 11,524 BaseParts excluding native terrain, zero invisible collidable parts, and eight native transport seats with no prompts. No low-end-device or multiplayer performance pass was done.

### Passenger test
- Frostline cable car: boarded on foot, native seat contact (no prompt) on the outbound run, 99 seated movement samples, and a normal exit on the upper platform. Fresh separate run verified the opposite route while standing: 99 samples, no air or seat state, and a normal exit on the lower platform.
- Minecart, rope lift and lake packet all moved and docked in the live client/server simulation. Passenger trips were verified end-to-end on the cable car; not individually on the other three lines or with multiple players.
- The retained failed diagnostics are not results from the final behavior: early seating shifted the cabin off its target and held the gate closed; revised docking trim corrected it. A chained test left the avatar off the upper car before departure; the standalone return avoids any prior avatar movement.
