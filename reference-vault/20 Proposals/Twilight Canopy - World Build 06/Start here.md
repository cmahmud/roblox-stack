# Twilight Canopy · World Build 06

Independent local development place based on the frozen Enchanted Escarpment build. Orientation is still land-first and the old well, bridges, lake, cliff village and main waterfall remain. No new UI, economy, ferry, purchase, network or publishing behavior.

## Visual contract for this pass
- Dense stepped ridges and uneven shoulders form the skyline. Warm stratified stone, actual rough rock and soil carry into slopes; do not interpret “blocky” as floating disconnected plates or simple boxes.
- Twilight should be purple-blue and navigable, with warm materials and lamps as wayfinding. Affects the whole place, not a postprocessing filter that makes an untested path dark.
- Elder oaks are real destinations: enter the hollows, climb internal switchbacks to usable timber treehouses, step onto side branches and cross the suspended footbridge. Visible static boards and anchors keep the route safe; ropes, foliage and ornaments move without moving collision.
- Bluecap Saddle crosses a supported footbridge over a flowing narrow burn. Lower western fern woodland and meadow are separate from the darker eastern Bluecap grove. Herbs and caps provide scale, muted animations add life.
- Red Hart is an accessible mountain lodge with warm fireplace, porch, furnished room and side exit. Mosswell's surviving red arch, weathered masonry and well nod to the 2017 walkthrough ([08:31](https://www.youtube.com/watch?v=71iXhtdRgAI&t=511s), [09:36](https://www.youtube.com/watch?v=71iXhtdRgAI&t=576s)), without copying others’ assets. The two are a single land route.
- Sundial Hollow extends the existing walk-behind waterfall with a dry cavern loop and a hidden wading branch, recalling the original [04:19–04:42](https://www.youtube.com/watch?v=71iXhtdRgAI&t=259s) shift from water to shelter. New shapes are original and not advertised as a true historical reconstruction.
- Three native meadow goats have terrain-aware hoof placement, fast bounded movement and periodically lower their heads to graze. Movement is decorative and confers no rewards.
- Moving cloud bands, individual falling leaves, spores that pulse as they rise, current ribbons, moving falls, ivy, lanterns, chimney smoke and shallow bridge motion. Noncolliding animation is client-side where appropriate; native scenery and collision remain saved. Motion cap/culling and reduced-motion support retained.

## Ownership and rollback
Four separate native workers requested GPT-6.3 Astra Ultra (lodge/ruins, caverns, goats, integration critique). Two requested GPT-6.3 Astra Persistent (canopy, forest and ambient motion). Actual backend model and effort not attested. One writer, one Roblox Studio instance. No T3Code, Pstack, paid APIs, asset uploads or publication. No previous place or Visual Contract edited.

Before every implementation pass, preserve the exact current local authorized place and verify a timestamped backup before launching workers or mutating it. The frozen Build 05 fallback for this pass is in Backups; original and backup SHA‑256 `95d1debdaa7a7446014221ed565b99b8fd86d19cd7ba01c14ba2e572bf963363`. Build 06 is a separate place and should not overwrite it.

## Review notes
Independent review compared actual 2017 frames and Build 06 screenshots. Reworked peak silhouettes, removed snow remnants from the inner rim, brightened dusk fill, added visible cliff supports and connected the old grove to its new lower biome. Each main route is meant to work on foot; branch jumps, far mountain perimeters, wild animal behavior and reduced motion require wider acceptance tests beyond local single-client checks. Nothing is finalized or published.


## Live evidence

- Old shore to canopy: 6/6 attempted legs reached the expected XZ and height, grounded; 143.0 studs traveled. Each run has a separate start; playback is not a seamless from-spawn walkthrough.
- West hollow trunk: 13/13 attempted legs reached the expected XZ and height, grounded; 179.7 studs traveled. Each run has a separate start; playback is not a seamless from-spawn walkthrough.
- Suspended bridge: 7/7 attempted legs reached the expected XZ and height, grounded; 49.9 studs traveled. Each run has a separate start; playback is not a seamless from-spawn walkthrough.
- East treehouse to trunk: 13/13 attempted legs reached the expected XZ and height, grounded; 209.7 studs traveled. Each run has a separate start; playback is not a seamless from-spawn walkthrough.
- Lodge interior and ruins: 15/15 attempted legs reached the expected XZ and height, grounded; 214.1 studs traveled. Each run has a separate start; playback is not a seamless from-spawn walkthrough.
- Behind falls full cavern loop: 16/16 attempted legs reached the expected XZ and height, grounded; 215.0 studs traveled. Each run has a separate start; playback is not a seamless from-spawn walkthrough.
- Bluecap Saddle: 10/10 attempted legs reached the expected XZ and height, grounded; 120.1 studs traveled. Each run has a separate start; playback is not a seamless from-spawn walkthrough.
- Recorded bridge: 6/6 attempted legs reached the expected XZ and height, grounded; 48.6 studs traveled. Each run has a separate start; playback is not a seamless from-spawn walkthrough.
- Red Hart floorboard recheck: 10/10 attempted legs reached the expected XZ and height, grounded; 142.0 studs traveled. Each run has a separate start; playback is not a seamless from-spawn walkthrough.
- West hollow entry recheck: 5/5 attempted legs reached the expected XZ and height, grounded; 72.6 studs traveled. Each run has a separate start; playback is not a seamless from-spawn walkthrough.
- East hollow exit recheck: 4/4 attempted legs reached the expected XZ and height, grounded; 75.0 studs traveled. Each run has a separate start; playback is not a seamless from-spawn walkthrough.
- Sundial secret out and back: 10/10 attempted legs reached the expected XZ and height, grounded; 88.8 studs traveled. Each run has a separate start; playback is not a seamless from-spawn walkthrough.
- West walkable branch: 4/4 attempted legs reached the expected XZ and height, grounded; 33.2 studs traveled. Each run has a separate start; playback is not a seamless from-spawn walkthrough.
- East walkable branch: 4/4 attempted legs reached the expected XZ and height, grounded; 33.2 studs traveled. Each run has a separate start; playback is not a seamless from-spawn walkthrough.

8053 native Workspace BaseParts (Terrain counted separately); 0 hidden collidable BaseParts. See QA for exact motion/goat snapshots and activity by location. File SHA-256: `ccea85405dc722662ae700656dcb6e1af4e6049a58621203dbf2d73e5914c8bb`.
