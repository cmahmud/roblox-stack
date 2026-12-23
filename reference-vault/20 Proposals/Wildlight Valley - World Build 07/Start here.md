# Wildlight Valley · World Build 07

Separate local Roblox development place, not published. The frozen base is **Twilight Canopy Polish 06.1**. No monetization, combat, collection rewards, new economy, UI, commissioned assets, asset uploads or production changes.

## What to explore

- **Reedglass Lake:** two schools (eleven fish), one Fernback terrapin, small surface wakes and occasional breaches. Lake color, wave strength and reflective response vary with the sky. The water is still a secondary exploration feature rather than a ferry hub.
- **Rainshadow and Oldbound:** five grazing deer, ten original butterflies, five gliding swifts and one lookout owl called Lantern. The existing goats remain. Deer graze and flick their tails (no walking behavior in this pass). No animal hitboxes block players.
- **Twilight drakes:** Ember, Rime and Tempest show fire, frost and branching storm breath. Their movement is atmospheric and purely visual: no hits, damage, target selection, equipment or offensive mechanics. They land at authored perches on varied seeded schedules so visits are not all simultaneous.
- **Understory:** added ferns, wildflowers, moss, hanging vines and two mushroom forms across existing terrain with route exclusions. Visual movement uses the existing ambient controls, native geometry only.
- **Bellfall Keep:** small original abandoned stone keep on the Rainshadow branch, with moss, damaged masonry, an intentionally broken upper span, and a dry route around the gap. Existing bridges, cabin footprints and UI decisions remain unchanged.
- **Sky and shelter:** dusk at local test start; a 20-minute synchronized day/night circuit interpolates ambient fill, sky veil, haze and native water reflectance. Light rain and mist, with rain masked under solid roofs. Brighter dusk and night fill preserve the twilight identity without obscuring trails or indoor surfaces. This is native terrain-water reflection, not a true realtime reflection of every mesh.

## Audio and rights

Local positional sounds are bounded by distance. These four Creator Store partner IDs are available for Roblox experience use under the [Creator Hub audio instructions](https://create.roblox.com/docs/audio/assets), and all were checked to load and advance playback in the unpublished place:
- [Waterfall Background Water Roar 1](https://create.roblox.com/store/asset/9120549564/), public Creator Store reference.
- [English Forest 5](https://create.roblox.com/store/asset/9114345047), public Creator Store reference.
- [Fireplace Constant Burning Flame 4](https://create.roblox.com/store/asset/9112780462), public Creator Store reference.
- [Wood Creaks 42](https://create.roblox.com/store/asset/9120835880/Wood-Creaks-42-SFX), public Creator Store reference. Triggered on local traversal at the Oldbound span, with a cooldown; no repeated spam.

The windy pass and small water tails use stock bundled Studio/Roblox sounds. They do not rely on newly uploaded files. The public IDs require Roblox availability in normal use; the place does not distribute their source audio files. The optional locally generated WAV studies are original alternatives for listening outside the place, **not** installed game audio. Studio's AudioStreamWriter diagnostic returned not enabled; no flags were changed. No system volume was changed.

## Ownership, resources and rollback

Six native workers requested: one GPT-6.3 Astra Persistent (dragons), five GPT-6.3 Astra Ultra (aquatics, woodland animals, ruins, understory and spatial audio). Actual worker runtime model and effort are not independently attested. One Studio writer. No T3Code, Pstack, separate Work/Codex task or paid external API.

Before implementation, made a timestamped copy of the exact Polish 06.1 local file and checked SHA-256 against the untouched Obsidian baseline:
`aa0ebc9b0937f1e99e233bdbcb06e8d64ecce226ff6108d67831e8b54f22f3af`.
Roll back by opening the frozen prior place. Only one Roblox Studio process was used; playback is stopped after QA. Continue taking verified backups before each owner-directed implementation pass.

## Verification scope

See QA for live motion, route timestamps, indoor rain/dusk checks, exact place identity, tested audio progression and limitations. Clock/weather overrides are Studio-only and exist to sample visual states without waiting the whole day. Test subjects start at separate measured positions rather than a complete continuous walkthrough. Multiplayer, performance on a low-end phone, and external published permissions remain unverified.


### Recorded outcome

Saved file digest `30a1c58b56595628a19b0a367d131294b049751a54bf317a2c231d8d92375ea7`. 9489 total native map BaseParts excluding Terrain; 0 fully hidden solid volumes.
- Canopy bridge crossing: 4/4 attempted locomotion waypoints passed; 50.6 studs captured.
- Keep north watch: 6/6 attempted locomotion waypoints passed; 73.6 studs captured.
- Keep undercroft south: 4/4 attempted locomotion waypoints passed; 34.0 studs captured.
