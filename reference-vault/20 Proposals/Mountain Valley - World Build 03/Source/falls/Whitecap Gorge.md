# Whitecap Gorge · west field notes

**Branch:** Mountain Valley Build 03, local only. The existing high walk behind the Blue Heron leads out between the two levels of railing. The lamp that stood at its center now marks the waterside edge. The Build 02 file is not an edit target.

## Why the crossing is here

The small public [Waterfall badge](https://www.roblox.com/badges/928840322/The-Waterfall) suggests a warm-colored arch, a darker horizontal cap, and blue-green water below. The image is too blurred to establish geometry. The new walk uses a **pair** of sandstone arches below a russet timber rail so a player approaching along the lake can see the two-stage watercourse and the crossing in one view. It is an original route, not a map reconstruction. The owner's 2017 reference, `isotoxic.mp4`, is stronger evidence than the icon. At 04:11–04:50 there is a side route into the upper water and down to a vaulted room with a bridge over orange rock. At 08:23–09:12 the upper crossing is itself walkable. See [[Valley 03 - Historical geography]]. This version borrows the idea of an explorable back passage, not that room, route, reward or an exact historic crossing. The grotto, switchback, spindle and two falls are an original layout.

## Player route

Begin on the upper timber walkway behind Blue Heron, not down at the wharf. Coordinates are **x, floor y, z** in studs.

| Walk | Stations |
| --- | --- |
| Existing climb | −83.37, 3.1, −63 → −83.37, 10.1, −91.04 |
| Crossing | −99, 10.1, −91.04 → −117.6, 12.32, −91.04 → −136.5, 10.1, −91.04 |
| High turn | Head toward the lake, up 12 timber treads to −136.5, 15.5, −69.2. Turn east to −128, 15.5, −69.2. |
| Lookout | Ascend 21 treads over the crossing to −128, 24.95, −102. Look back at Signal Pier. Retrace to the west end of the crossing. |
| Low loop | Walk north to −136.5, 10.1, −116.8, then east behind the veil to −99, 10.1, −116.8. The handwheel is on the north wall. Go south to the bridge at −99, 10.1, −91.04. |

## Review checks

- Verify no jump, warp or ferry is required. Compare the warm arch/water silhouette from the watercourse with the view from the deck. At eye level, the boardwalk above must not obstruct passage below.
- Both falls are composed of native, static low-poly water ribbons, not a fluid simulation. Only the mist moves. The two local spray sources are named **CCValleySpray** and are eligible for distance and Reduce FX handling by the existing weather client. No streamed models or uploads are needed for the waterfall geometry.
- The authoring source checks a three-track dry route and 5.85-stud upward ray, and rolls back the surveyed gate changes on failure. **check_west.py** independently samples five lanes of the saved place's oriented boxes, including visible non-colliding details. It does not assess terrain voxels, smoke visibility, actual character movement or artistic approval.
- Install sequence in the **fresh** local development copy: `whitecap.luau`, `trim.luau`, `polish.luau`. Do not replay these in the saved build. The first live Studio pass walked 13 legs, 260 studs from a test placement at the top of the original walkway, on wood and cobblestone. The walkway video covers the outward climb; the complete loop is in `waterfall-native.log`.
- Trim then squared the west approach rail end and recessed the handwheel axle. The art pass shifted two western conifers onto projecting slate-and-grass shoulders, broke up the regular cliff columns, and changed the lower foam spacing. The saved XML passed 4,780 sampled stations after these edits: 1,125 base parts, 33 treads, 2 sprays, 0 scripts in the falls group. Studio reopened the place. The final Whitecap view shows both western trunks leading into the turf; the upper cataract still reads as a stylized sheet. This is not an assertion that the entire player walk was repeated after trim. Nothing here adds rewards, UI, boats or monetization.
