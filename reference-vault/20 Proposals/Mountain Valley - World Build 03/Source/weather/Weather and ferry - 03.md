# Mountain Valley · Weather and ferry clearance

The saved Build 03 weather variant is **weather.v4a.client.luau**. It replaces the existing **CCWeatherClient** source only. Do not install the earlier v4 colour trial, either inspector, or the Edit checks as extra scripts. The parent clock, weather HUD, day length, ferry schedule and server authority stay in the existing code. All effects are local visuals. No new rewards, remotes, uploads or asset IDs.

## What changed

- The lead lake colour is #0F6368 in clear daylight, #24586B under full cloud and #12384C at a normal night. Rain, Lost Signal and aurora blend against that palette. This is an authored colour, not an assertion about measured on-screen pixels.
- Two existing low mist banks now cross the lake north of Greenfinch. They appear at Lost Signal and lightly at dawn. The nearest possible edge including drift and full width lies more than 19 studs beyond the conservative rectangular hull envelope. The farther strip runs under the Crossing Timbers bridge, not across the ferry lane. Ascending from 9 to 86 studs thins the global haze without moving the local banks.
- Aurora curtains are farther back and higher than the prior sea-level version. The lighthouse sweep stops at solid Terrain. It does not trace every decorative Part. The practical lamp budget remains eight nearest eligible lamps. Rain checks the avatar and camera for cover out to 224 studs and skips invisible guards on the way up, with bounded raycasts.
- Whitecap’s existing CCValleySpray emitters run at authored rate up close, ease out between 140 and 225 studs and switch off for reduced effects. This is a client override of existing emitters, not another spray controller. Full effects depend on the user’s reduced-motion preference.

## Rechecking the retained behavior

Use the Studio Play server’s temporary **CCWeather02.StudioPhaseSeconds attribute**, not a new script. Clear it after the check. In the Play client, wait for streaming and a weather refresh, then run **inspect-valley.client.luau** as a read-only snippet. The compact **inspect.client.luau** is the earlier version. Compare screenshots as well as numbers.

| Phase | Expected observation |
| --- | --- |
| 0 | Clear; check enclosing ridges have actually loaded. |
| 86 | Rain outdoors; beneath the Parasol arcade, the lodge or a queryable cave roof, local rain should clear. |
| 221 | Lost Signal; compare the same shore from camera Y=8 and Y=100. Full effects: density/haze approximately 0.3515/1.2425 below, 0.18185/0.38255 above. Check the view down the long span for low fog over the boards. |
| 347 | Aurora above the north rim. Reduce FX: no curtain, no moving sweep, no waterfall particles, steady beacon retained. |
| 570 | Dawn; light wisps, no global Lost Signal fog. |
| 690 | Full overcast; daylight lake #24586B. |

These are expected values unless backed by a matching Play readback. A source-guarded numerical sweep sampled the 900-second cycle at 50 ms intervals, including wrap, across 3 camera heights and both effects settings. Full-effect density ranged from 0.1000 to 0.3515, haze from 0.1400 to 1.2425 and wave size from 0.065 to 0.167. No reduced-mode mist banks were enabled in the calculations. This is not a frame-time or multiplayer test.

## Why four wharf candidates are not four collisions

Run **check_lane.edit.luau** and **check_hull.edit.luau** separately in Studio Edit on this branch. The first samples both-direction track geometry (same return rail), water, keel relief, dry exit candidates and fog paths. The original native readback covered 129 poses × 13 positions: 1,677 water hits, none shallow, all eight candidate landing footprints clear and all 104 fog probes over water. Its oversized square-corner box flagged four solids at TrestleSteps. This deliberately cautious broad check is not a contact test.

The second check resolves those candidates without moving the ship. It asks [Roblox for the closest surface point](https://create.roblox.com/docs/reference/engine/classes/BasePart#GetClosestPointOnSurface) on each wedge to keep the six real corners, refuses unexpected corner counts, and bounds other parts conservatively. The curved leg rotates about (94.1, −33), so all vessel points remain within the greatest measured radius. The two straight legs use the full half-width and length. Static solids are conservatively expanded to their enclosing boxes.

Independent saved-place geometry arithmetic gave a vessel radius of 17.65748 studs and nearest static wharf radius of 18.08619, for a 0.42871-stud radial gap. The straight-line worst-case horizontal separations were about 0.12 at Signal Pier and 0.34 at Crossing Timbers. The closest clearance is small; repeat both checks after changing pile positions, fenders, the keel or the path. Do not shorten the wharf or remove guards merely to silence box candidates. The geometry tests do not certify multiple moving avatars, client interpolation or every submerged voxel. Preserve actual round-trip boarding evidence separately.

### Studio readback

The recorded Edit geometry follow-up (lake-hull-audit.log) identified 165 vessel parts, 24 wedge prisms and 12 nearby solids. All four broad candidates separated, with zero unresolved overlaps. Studio returned minimum turn separation 0.428718 studs and minimum straight separation 0.119998 studs. The four Larch upward roof probes also reached queryable solid roofs (two pitched, one cross-gable and the lookout). These are geometry observations, not simultaneous passenger tests or proof that a weather particle was seen in every viewpoint.
