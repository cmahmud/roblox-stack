# Look Comparison — 2026-12-20

Visual comparison only on **Case Clicker (Private Test)** (placeId `133744165255328`, universeId `10791243107`). No `save_place`, no publish, no uploads, no game settings changes. Edit properties were restored to their exact original values and left unsaved.

## Fixed cameras (Client Play, single player)

- **spot:** `camera_position = [-23.7, 8.7, 61.3]`, `look_at_position = [-10, 6, 20]` (spawn area near wishing well, R6 avatar, water wheel, arches, waterfall)
- **wide:** `camera_position = [-40, 48, 125]`, `look_at_position = [10, 25, -40]` (wide overview of village, cliffs, waterfall, and mountains)

## Original properties recorded in Edit

### MaterialService
- `Use2022Materials`: **unreadable / unwritable** via `execute_luau` (`lacking capability RobloxScript`) in `Edit`, `Server`, and `Client`. Not exposed in `inspect_instance`.
- Children: none (`0`).

### Lighting
- `Technology`: **unreadable / unwritable** via `execute_luau` (`lacking capability RobloxScript`) in `Edit`, `Server`, and `Client`. Not exposed in `inspect_instance`.
- Attributes indicate Unified Lighting migration:
  - `RBX_LightingTechnologyUnifiedMigration = true`
  - `RBX_LightingCompatibilityMigrated = true`
  - `RBX_OriginalTechnologyOnFileLoad = 1` (`Voxel`)
  - `RBX_BackupBrightness = 2.0999999046325685`
  - `RBX_BackupExposureCompensation = 0.019999999552965165`
- Writable Unified Lighting properties:
  - `LightingStyle = Enum.LightingStyle.Soft`
  - `PrioritizeLightingQuality = false`
- Other Lighting properties:
  - `Brightness = 2.5299999713897705`
  - `Ambient = 0.611765, 0.537255, 0.639216`
  - `OutdoorAmbient = 0.65098, 0.607843, 0.701961`
  - `ShadowSoftness = 0.5`
  - `GlobalShadows = true`
  - `EnvironmentDiffuseScale = 0.3499999940395355`
  - `EnvironmentSpecularScale = 0.28999999165534973`
  - `ClockTime = 17.5` (`TimeOfDay = 17:30:00`)
  - `GeographicLatitude = 32`
  - `ExposureCompensation = 0.4300000071525574`
  - `FogColor = 0.75, 0.75, 0.75`, `FogStart = 0`, `FogEnd = 100000`
  - `ColorShift_Top = 0, 0, 0`, `ColorShift_Bottom = 0, 0, 0`
- Lighting children:
  - `Atmosphere 'Creek warm-air depth'`: `Density = 0.205`, `Offset = 0.12`, `Color = (0.847, 0.757, 0.855)`, `Decay = (0.475, 0.451, 0.612)`, `Glare = 0.025`, `Haze = 0.88`
  - `ColorGradingEffect 'ColorGrading'`: `Enabled = true`, `TonemapperPreset = Enum.TonemapperPreset.Retro`
  - `BloomEffect 'Bloom'`: `Enabled = true`, `Intensity = 0`, `Size = 24`, `Threshold = 0.95`
  - `Sky 'Sky'`: `CelestialBodiesShown = true`, `StarCount = 2320`

## Variants tested

| Variant | Status | Grid/checker remains? | Captures | Notes |
|---|---|---|---|---|
| **A. Current (legacy + Voxel)** | Captured (`Soft`, `PrioritizeLightingQuality = false`) | **Yes** | [look-A-spot.jpg](../Evidence/Studio/look-A-spot.jpg) · [look-A-wide.jpg](../Evidence/Studio/look-A-wide.jpg) | Strong 1-stud grid/checker on grass, cliffs, buildings, waterfall, mountains, and R6 avatar limbs. Console: `[PlayerData] event=load_ok saveSeq=21 schemaVersion=1` (no warnings/errors). `PhysicsFPS = 60.0`. |
| **B. 2022 materials + Voxel** | **Blocked** | N/A | — | `MaterialService.Use2022Materials` cannot be read or written from `execute_luau` (`lacking capability RobloxScript`) in `Edit`, `Server`, or `Client`. |
| **C. Legacy + ShadowMap (Unified proxy)** | Captured (`Soft`, `PrioritizeLightingQuality = true`) | **Yes** | [look-C-spot.jpg](../Evidence/Studio/look-C-spot.jpg) · [look-C-wide.jpg](../Evidence/Studio/look-C-wide.jpg) | `Lighting.Technology` is blocked (`RobloxScript`); used writable Unified Lighting proxy. Visually identical grid/checker across ground, avatar, arches, waterfall, and mountains. Console: `load_ok saveSeq=22` (no warnings/errors). |
| **D. 2022 materials + ShadowMap** | **Blocked** | N/A | — | Blocked by `MaterialService.Use2022Materials` (`lacking capability RobloxScript`) and `Lighting.Technology`. |
| **E. 2022 materials + Future** | **Blocked** | N/A | — | Blocked by `MaterialService.Use2022Materials` (`lacking capability RobloxScript`) and `Lighting.Technology`. |
| **Bonus: Legacy + Realistic (Unified Future proxy)** | Captured (`Realistic`, `PrioritizeLightingQuality = true`) | **Yes** | [look-realistic-legacy-spot.jpg](../Evidence/Studio/look-realistic-legacy-spot.jpg) · [look-realistic-legacy-wide.jpg](../Evidence/Studio/look-realistic-legacy-wide.jpg) | Slightly different lighting mood/shadows check only; grid/checker remains completely unchanged on every surface. Console: `load_ok saveSeq=23` (no warnings/errors). `PhysicsFPS = 60.0`. |

## Key finding

Changing Unified Lighting (`LightingStyle` from `Soft` to `Realistic` and `PrioritizeLightingQuality` from `false` to `true`) does **not** remove the grid/checkerboard pattern. Because `MaterialService.Use2022Materials` and `Lighting.Technology` require `RobloxScript` capability, toggling `Use2022Materials` (variants B, D, E) must be done manually in the Roblox Studio Properties panel (or outside MCP `execute_luau`) to test 2022 materials.

## Restoration verification

Stopped Play and restored Edit properties:
- `Lighting.LightingStyle = Enum.LightingStyle.Soft`
- `Lighting.PrioritizeLightingQuality = false`
- All other Lighting properties verified unchanged (`Brightness = 2.5299999713897705`, `Ambient = 0.611765, 0.537255, 0.639216`, `OutdoorAmbient = 0.65098, 0.607843, 0.701961`, `ShadowSoftness = 0.5`, `GlobalShadows = true`, `EnvironmentDiffuseScale = 0.3499999940395355`, `EnvironmentSpecularScale = 0.28999999165534973`, `ClockTime = 17.5`, `ExposureCompensation = 0.4300000071525574`).
- Edit left **unsaved**. No `save_place` or publish called.
