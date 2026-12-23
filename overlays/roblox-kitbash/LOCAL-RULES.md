# Local rules (these win over SKILL.md)

Tested 2026-12-22 on one six-wheel truck, Blender 5.2.3 (no without-skill control build).
1. **Interior:** the brief must say "enterable" or "closed shell". The test truck came out solid behind its doors because nobody asked. For enterable models, block out floor, doorway and headroom for a 5-stud character before any detail.
2. **Floating parts:** the skill has no working check for this. Re-import the exported GLB in a fresh Blender and script a contact check across all closed shells (the test found a 0.15-stud gap nobody saw). Also check triangles per mesh, pivots, normals and names.
3. **Studio import is part of done:** check scale in studs, colours/materials, pivots and facing in an empty place, never in the live game place.
4. **Large flat areas:** look at roof and rear on purpose; both came out plain.
5. The optional `build_kit_parts.luau` was left out (its author marks it untested). Ignore references to it.
6. With no reference image, compare against measured ratios from the brief and mark the side-by-side "not checked".
