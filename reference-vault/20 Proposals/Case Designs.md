# Case designs · three directions · visual approval pending

13 December 2026 · Proposal only · R1 `3f02f7d745f8` · Follows the owner's choice of **Concept A** in [UI Concepts](UI%20Concepts.md) · [Case selection](../10%20Decisions/DEC-003.md)

This pass covers only the seven case visuals. The HUD and other interfaces are unchanged. To view it, open [Case Designs.rbxl](../../UI%20Prototypes/Case%20Designs/Case%20Designs.rbxl) in Studio. The review sheet appears in Edit and in Play. Tabs: Classic · Polished · Premium · All. The approved [Case Study ABC](../../UI%20Prototypes/Case%20Study%20ABC.rbxl) file was not modified (SHA-256 `68fb6c0f…` unchanged).

## Design language

[Art-direction spec](../../UI%20Prototypes/Case%20Designs/DESIGN_SPEC.md). Rarity is shown by object type and silhouette. Color comes second and keeps the Concept A tier paints.

| Tier | Object | Form cue |
|---|---|---|
| Common | Shipping crate | Low flat box, planks, a diagonal brace and a blue band |
| Uncommon | Reinforced crate | Taller, with steel corner brackets, a hasp and end handles |
| Rare | Steel footlocker | Wide and low, with an overhanging lid, top handle, toggle latches and lid ribs |
| Epic | Hard case | Two-step chamfered lid, dark bumpers and a dial lock |
| Legendary | Banded chest | Stepped dome lid, brass bands, keyhole plate and feet |
| Mythical | Vault case | Near-cube with a pyramid lid and a recessed vault door |
| Ultimate | Strongbox on plinth | Tallest, with a plinth, pillars, crowned lid and emblem plate |

Every case is built from Parts and Wedges only. There is no Neon material, lighting, particles, mesh, decal or imported asset, and nothing is placed in Workspace.

| Direction | Finish | Parts per case |
|---|---|---|
| 1 · Classic | Plastic with studded tops and flat colors, in the style of 2008–2015 bricks | 10–18 |
| 2 · Classic polished | Wood and WoodPlanks crates, Metal hardware, chamfered lids, two-tone bodies and inset seams | 23–34 |
| 3 · Slightly premium | Adds DiamondPlate panels, rivets, warm metal trim and emblem plates | 35–57 |

## Side by side

![All directions](Case%20Captures/All.jpg)

### Icon scale (40 × 32, shown at 2×)

![Icons](Case%20Captures/Icons-closeup.jpg)

### Per direction: large renders, 40 × 32 and 64 × 52 icons, and the Concept A list mock

![Classic](Case%20Captures/Classic.jpg)

![Polished](Case%20Captures/Polished.jpg)

![Premium](Case%20Captures/Premium.jpg)

## Recommendation: 2 · Classic polished

- **Nostalgia first.** It keeps the chunky silhouettes and block proportions of Classic. Real wood and metal materials give each tier a material identity that flat plastic lacks, so it reads as an evolution of the classic crate rather than a recolor.
- **Readability.** At 40 × 32, Polished and Premium are almost the same, because rivets, diamond plate and trim lines vanish below roughly 64 px. Premium's extra 10–25 parts per case therefore buy detail that only shows in large previews, such as the opening screen.
- **Restraint.** Premium's warm trim on Legendary through Ultimate starts to move toward the premium loot-box look the brief warns against. Classic is the most nostalgic, but its Mythical and Ultimate look the most toy-like in large renders.
- **Option.** Use Polished in the list and inventory. If a later opening-screen pass wants more detail, borrow Premium's large-render trim for Legendary through Ultimate only.

## Checks

Neon built the cases and captures, and three capture passes fixed clipping, bevel orientation, contrast and the topbar margin. The worker reported 21 models with no hard-limit violations, Workspace and CaseStudy untouched, and Studio left in Edit with the file saved locally. Independent review (Luna, read-only): see [Reviews](../50%20Reviews/Case%20Designs.md).

**Owner review pending.** Choose a direction or request revisions. This note approves no other interface and changes nothing in R1.
