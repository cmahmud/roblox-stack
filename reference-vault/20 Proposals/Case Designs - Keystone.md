# Keystone: reinforced-shell case study

**Status: proposed; awaiting approval.** This is a new seven-tier direction. It does not revise Concept A, R1, Polished R2, or the Three Direction Study.

[Local Studio place](../../UI%20Prototypes/Case%20Designs/Case%20Designs%20-%20Keystone.rbxl) · [Actual Studio capture](../../UI%20Prototypes/Keystone%20Case%20Study/Keystone%20-%20Actual%20Studio%20Preview.jpg) · [Large Blender renders](../../UI%20Prototypes/Keystone%20Case%20Study/Keystone%20-%20Blender%20Hero%20Lineup.jpg) · [64 px and 32 px icons](../../UI%20Prototypes/Keystone%20Case%20Study/Keystone%20-%2064%20and%2032%20px%20Icons.png) · [Blender model file](../../UI%20Prototypes/Keystone%20Case%20Study/Case%20Clicker%20-%20Keystone.blend)

## Art direction
A collectible molded shell, with clipped corners, a dark gasket, two stamped flip latches, protective rails and a recessed bridge grip. The split-fold enamel emblem, color blocking, shell geometry and hardware are original. The influence is physical container construction, not Valve logos, exact case geometries, warning graphics, or military-style finishes. Reference context: [Valve's Arms Deal](https://www.counter-strike.net/armsdeal/).

| Tier | Name | Construction cue |
|---|---|---|
| Common | Latchbox | Low cobalt shell and plain silver flip catches |
| Uncommon | Railguard | Emerald body with raised end rails and molded feet |
| Rare | Switchback | Teal shell with pronounced chamfered shoulders and side yokes |
| Epic | Twinlock | Broad raised violet shoulder guards and visible fasteners |
| Legendary | Sunforge | Vermilion shell, brass saddle accents and a rear crown strip |
| Mythical | Crestline | Mulberry silhouette with clipped yokes and champagne rim inlays |
| Ultimate | Keystone Vault | Indigo split shoulders, gold end armor and a wide enamel seal |

## What was verified
- Seven original Blender models, individual GLBs with valid headers, a 2000 px lineup, 768 × 608 hero renders, and transparent icons at exactly 64 × 64 and 32 × 32. Small icons retain the same silhouettes, latches and seal; secondary fasteners and some ribs are omitted.
- Official Roblox Studio MCP built seven matched geometry previews from the same model data and captured the edit-time viewport, using one camera and lighting setup. Its preview uses simplified colored surfaces, not Blender's physically based metal reflections. This was not an importer-material test, a gameplay test, or a verified fresh reopen of the local mesh preview; the separate Blender and GLB files preserve the models.
- Sculta 0.4.6 generated valid strict-mode GLB shell blockouts of Common, Legendary and Ultimate. Those are construction studies, not the source of the final Blender hardware or icons. No new install or Roblox asset upload.
- Visually, the larger gold rails and wide emblem give Ultimate a distinct read. At 32 px, the two catches and shell color are easier to read than the emblem. Common and Rare are the closest pair in grayscale. If this direction is approved, separate that pair by shape before making any production icon swap. No blinded recognition test has been run.
- Parallel native workers accepted requested GPT-6.3 Astra Persistent (construction language) and Ultra (icon constraints). Actual per-worker model, effort and token usage were not independently exposed. No T3Code model was used.

## Rollback
Keep the new local Studio place and Keystone Case Study folder separate. Nothing is published. The three earlier design places and Polished R2 were checked against their prior hashes. No approval is implied by this review.
