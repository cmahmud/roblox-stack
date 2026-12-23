# Local vs Cloud Look Comparison — 2026-12-20

Visual comparison between the published cloud place **Case Clicker (Private Test)** (placeId `133744165255328`, universeId `10791243107`) and an isolated local copy of the canonical `.rbxlx` (`/private/tmp/cc-compare/Case Clicker - Local Compare.rbxlx`, SHA-256 `72479c2b7e5fc7a09d6cd984b448b9774eb61f6b40723f31487889dbd8413b59`).

No `save_place`, no publish, no uploads, and no game settings/permissions changes.

## Verdict

**Textures are NOT present locally either — both the published cloud place and the local `.rbxlx` render with the exact same flat colours and 1-stud grid/checkerboard across ground, cliffs, waterfall, arches, buildings, and trees.**

The grid is therefore **not** caused by publishing to the cloud.

### Character body difference (why cloud body shows a grid and local does not)

- **Cloud (`cmp-cloud-char.jpg`):** DataStore loaded saved state (`6,418 VALUE`, `10/30` discoveries, `9` Case-Bux), so the R6 character styler applied `Enum.Material.Fabric` (dark green). Because non-Terrain BasePart material textures are rendering as a 1-stud grid/checkerboard in this Studio session, the `Fabric` body shows the grid.
- **Local (`cmp-local-char.jpg`):** DataStore is unavailable locally (`0 VALUE`, `0/30` discoveries, `10,000` Case-Bux), so the R6 character stayed `Enum.Material.Plastic` (plain flat light gray/lavender, no texture/grid applied).
- **Terrain:** Distant smooth Terrain mountains still display terrain mottling/texture in both runs, while blocky cliff BaseParts beside them display the checkerboard/grid in both runs.

## Environment & quality settings (identical across both runs)

- `settings().Rendering.QualityLevel`: `Enum.QualityLevel.Automatic`
- `settings().Rendering.EditQualityLevel`: `Enum.QualityLevel.Level21`
- `UserSettings():GetService("UserGameSettings").SavedQualityLevel`: `Enum.SavedQualitySetting.Automatic`
- `workspace:FindFirstChildWhichIsA("BasePart").Material`: `Enum.Material.Plastic`
- Spawn `HumanoidRootPart`: `(-23.70, 4.00, 49.20)`, look `(0, 0, -1)`
- Fixed camera CFrames (Client Play, single player):
  - **spot:** `camera_position = [-23.7, 8.7, 61.3]`, `look_at_position = [-10, 6, 20]`
  - **wide:** `camera_position = [-40, 48, 125]`, `look_at_position = [10, 25, -40]`
  - **char:** `camera_position = [-23.7, 4.5, 53.5]`, `look_at_position = [-23.7, 4.0, 49.2]`

## Side-by-side captures

| View | Published Cloud Place | Local `.rbxlx` Copy |
|---|---|---|
| **spot** | ![cmp-cloud-spot](../Evidence/Studio/cmp-cloud-spot.jpg) ([file](../Evidence/Studio/cmp-cloud-spot.jpg)) | ![cmp-local-spot](../Evidence/Studio/cmp-local-spot.jpg) ([file](../Evidence/Studio/cmp-local-spot.jpg)) |
| **wide** | ![cmp-cloud-wide](../Evidence/Studio/cmp-cloud-wide.jpg) ([file](../Evidence/Studio/cmp-cloud-wide.jpg)) | ![cmp-local-wide](../Evidence/Studio/cmp-local-wide.jpg) ([file](../Evidence/Studio/cmp-local-wide.jpg)) |
| **char** | ![cmp-cloud-char](../Evidence/Studio/cmp-cloud-char.jpg) ([file](../Evidence/Studio/cmp-cloud-char.jpg)) | ![cmp-local-char](../Evidence/Studio/cmp-local-char.jpg) ([file](../Evidence/Studio/cmp-local-char.jpg)) |

## Baseline reference comparison

- Earlier local capture with legacy textures intact: [v2.0-r6-all8-front.jpg](../Evidence/Studio/v2.0-r6-all8-front.jpg) (grass, rock, knitted fabric visible).
- Earlier cloud capture with grid: [v2.1-boot.jpg](../Evidence/Studio/v2.1-boot.jpg).

## Teardown

- Local copy stopped Play and closed via `Don't Save` (canonical file untouched, SHA-256 verified before copy: `72479c2b7e5fc7a09d6cd984b448b9774eb61f6b40723f31487889dbd8413b59`).
- Cloud place **Case Clicker (Private Test)** (placeId `133744165255328`, universeId `10791243107`) reopened in Studio.

## Follow-up: controlled Grid Material test (04:11–04:14 EST)

**Verdict: Studio’s View → Show Grid Material visualization caused the reproduced grid. Keep the legacy materials.** On the same Studio build, turning only that setting off restored textured grass, rock, masonry, leaves and wood on the unchanged backup. Turning it back on reproduced the grid with the 2022 materials too. The flag did not fix the grid. The original local/cloud symptom above was observed in Studio; this follow-up did not independently run the published place in the standalone Roblox Player.

All captures are native Studio Play screenshots from the default spawn framing at the same viewport size; no gameplay inputs were used to reposition the camera. This is not a pixel-locked lighting comparison (idle pose/ambient animation can vary). The local default rank-0 avatar is Plastic, so this does not independently retest a higher-value Fabric avatar.

| Disposable copy | Grid Material ON | Grid Material OFF |
|---|---|---|
| A: byte-exact v2.0.3 legacy backup | [Grid](../Evidence/Studio/look-grid-test-A-legacy-on.png) | [Texture restored](../Evidence/Studio/look-grid-test-A-legacy-off.png) |
| B: byte-exact canonical v2.1.6 legacy | Previously reproduced locally in the comparison above | [Legacy textures intact](../Evidence/Studio/look-grid-test-B-legacy-off.png) |
| C: canonical v2.1.6 with only `Use2022MaterialsXml=true` | [Grid remains](../Evidence/Studio/look-grid-test-C-2022-on.png) | [2022 materials rendered](../Evidence/Studio/look-grid-test-C-2022-off.png) |

![Same legacy backup with Grid Material on and off](../Evidence/Studio/look-grid-test-side-by-side-legacy.png)

![Same 2022 variant with Grid Material on and off](../Evidence/Studio/look-grid-test-side-by-side-2022.png)

![Legacy and 2022 with Grid Material off](../Evidence/Studio/look-grid-test-side-by-side-materials.png)

**Look assessment:** The 2022 materials look usable (not washed out or excessively dark at spawn), but noticeably different: lighter and more mottled grass, different masonry and vegetation surface patterns, and changed distant rock/terrain breakup. Legacy with the grid off is the closer match to the existing art. Do not migrate materials to fix a viewport diagnostic mode.

**Version and announcements:** A tiny separate unpublished Play place logged `CC_LOOK_RUNTIME_VERSION 0.751.0.7511598 placeId=0` at 09:13:55.132 UTC from Luau `version()`. Historical Studio logs correlate both earlier looks with that same build. Roblox still documents the [legacy/2022 material switch](https://create.roblox.com/docs/reference/engine/classes/MaterialService#Use2022Materials), and its [December 14 week release notes](https://create.roblox.com/docs/updates/2026-12-14) do not announce legacy-material removal. The [2022 rollout announcement](https://devforum.roblox.com/t/ugc-material-variants-upgraded-built-in-materials-release/1886517) described migration as optional for existing experiences. The controlled reproduction does not require a Studio update to explain the observed change.

**Recommended fix:** In Studio Edit mode, uncheck **View → Show Grid Material**, then start a fresh Play session. This is separate from **View → Show Grid**. No place save, XML change, upload or republish needed. For launch confidence, check the private place once in the standalone Roblox Player using an authorized test account.

**Teardown and integrity:** The test restored the starting Studio visualization (on), declined Save for the disposable places, and reopened **Case Clicker (Private Test)**, place `133744165255328`, in Edit mode without starting cloud Play. The disposable 2022 variant’s SHA-256 is `c01f25ba7d14bcd66767f748fb4a63f97f8a091196ee521dee0819b0b9863dd3`; reversing its single flag edit reproduces the canonical bytes. The canonical `72479c2b…` and backup `9fb1c6f8…` hashes were reverified; neither was changed or published.
