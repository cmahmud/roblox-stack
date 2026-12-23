---
name: blender-3d
description: Router for 3D modeling, Blender scenes, materials, animation, game-engine export (Unity/Unreal/Godot), and fast headless GLB generation via forma-3d or Bob. Loads only the matching sub-skill from the 95-skill Blender pack on demand. Use when the task is making, editing, rendering, animating or exporting a 3D model or scene.
---

# Blender & 3D Asset Skills

Full 95-skill pack installed at `~/.agents/skill-packs/blender-skills/<skill>/SKILL.md`.

## How to use
1. For end-to-end 3D pipelines (modeling -> materials -> optimization -> export), read `~/.agents/skill-packs/blender-skills/blender-director/SKILL.md` first.
2. For focused tasks, read only the matching sub-skill's `SKILL.md` from `~/.agents/skill-packs/blender-skills/` (do not load all skills).
3. For quick headless/programmatic `.glb` 3D assets without opening Blender, use `npx -y forma-3d eval --strict --out model.glb script.forma`.
4. **Bob** (`github.com/Bndrwe/bob`, MIT) is an optional simple prop modeler. Not installed. It is an x86-64 Linux binary, so Windows needs WSL and Apple Silicon needs Docker. Its GLBs have no UVs and its Roblox import is untested.
5. **CC0 asset sources:** Kenney, Quaternius, Poly Haven, ambientCG (record source and license per asset).
6. **Direct Blender control** is optional and not installed: `github.com/EL4CTEO/rust-blender-mcp` (Apache-2.0). Pin a release, keep `BMCP_EXEC=off`, and open only trusted `.blend` files. Without it, run Blender scripts with `blender --background --python script.py`.

## Asset spec (put in every game-asset brief)
- **Scale and axes:** real size in target units, origin, forward and up axes.
- **Budget:** max triangles, texture size and material count. For Roblox, check the current import limits in the official docs first; mobile sets the budget.
- **Maps:** PBR base color, normal, roughness, metallic. Put scratches and engravings in the maps, not the geometry.
- **Parts:** separate named objects for anything that moves, correct pivots, empties for attachment points.
- **Output:** `.glb` or `.fbx` plus the `.blend`, and side and three-quarter renders beside the reference. Render, compare, fix the worst mismatch.
- **Roblox lighting:** use Lighting, Atmosphere and `SurfaceAppearance`. Custom renderer features (SSGI, parallax occlusion, virtual texturing) are not available.

## Available sub-skills (95)
analog-found-footage-horror, animation, anime-style, apocalypse-worlds, archviz, asset-optimization, biome-worlds, blender-director, blender-modeler, body-horror-style, brutalist-mood, camera-cinematography, cartoon-style, character-archetypes, character-artist, chibi-style, cloth-sim, collision-proxy, comic-book-style, compositing, cosmic-eldritch-horror, cozy-wholesome-mood, creature-artist, dark-gritty-mood, dream-surreal-mood, dream-weirdcore-style, environment-artist, export-pipeline, fantasy-worlds, folk-horror-style, frutiger-aero-style, genre-action-combat, genre-card-party-idle, genre-metroidvania-roguelike, genre-narrative-vn, genre-open-world-sandbox, genre-puzzle-platformer, genre-racing-sports, genre-rpg, genre-shooter, genre-soulslike, genre-stealth, genre-strategy-sim, genre-survival, geometry-nodes, godot-export, hair-groom, hand-painted-style, hard-surface, hd-2d-style, historical-worlds, horror-style, indie-horror-aesthetics, isometric-style, lighting, liminal-space-style, lod-pipeline, lookdev, lowpoly-style, manga-style, mascot-puppet-horror, materials, meshy-3d, minimalist-style, neon-retrofuturism, noir-style, painterly-style, physics-sim, pixel-art-style, procedural-modeling, prop-artist, psx-horror-style, qa-review, realistic-style, rendering, retopology, retro-16bit-style, retro-8bit-style, rigging, scene-assembly, sci-fi-punk-worlds, sculpting, set-dressing, stop-motion-craft-style, stylized-style, texture-workflow, unity-export, unreal-export, uv-workflow, vector-style, vegetation-artist, vehicle-artist, vfx-fx, visual-console-eras, voxel-style
