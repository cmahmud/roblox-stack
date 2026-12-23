# Whiteout Express · Raised walkthrough V6

22 December 2026, local Studio save at 16:25:44 EST, 36,174,411 bytes. SHA-256 `58d731025690ac46141a7cc3054edaff74664f3be6945accf8122820e943f0dc`. [Pre-raised backup](../backups/Whiteout%20Express%20-%20Walkthrough%20-%20pre-raised.rbxlx) matched the V5 place before import and still hashes to `32774945c4cdb59d2bfca9cdb879e1c1f3f150e6942cc34391a20fbfc17fdf2a`. Play stopped. No place publication or cloud save.

## Import and fit

Studio File → Import, one GLB at a time. Studio Default, Import Only as a Model, Upload to Roblox, Creator Me, Add to Workspace and Set Pivot to Scene Origin enabled. Package, scene position, zero influence bones, cages and importer anchoring off. Verified the Whiteout title before opening each modal. Workspace child count went 7 → 8 Garage → 9 Engine → 10 Storage → 11 Bunk → 12 Medbay. Place1 read-only count remained 4 each time. Input released by 16:17:37 EST. Only the selected v4 files and v5 garage were staged. Studio appended _Node to all 228 source names, with no unmatched names. Each mesh material primitive became a MeshPart.

|Car|Origin X|GLB nodes|Parts expected / observed|Textured|Thin glass fixed|Studio XYZ before posing|Source triangles|
|---|---:|---:|---:|---:|---:|---|---:|
|Engine|282.3|58|73 / 73|60|5|57.862 × 25.440 × 22.194|47,090|
|StorageCar|241.9|47|62 / 62|50|4|40.400 × 18.695 × 22.197|31,498|
|BunkCar|196|51|70 / 70|54|4|51.400 × 20.920 × 21.278|44,074|
|MedbayCar|150.1|38|54 / 54|41|4|40.400 × 20.920 × 22.197|37,036|
|GarageCar|109.7|34|48 / 48|37|3|56.540 × 20.719 × 37.989|31,122|

Applied 180° yaw about world Y to correct Studio import. Engine nose faces +X, near steps +Z. All nine distinct texture IDs returned Success. Corrected 0.001 planes to 0.011 including Wall3 and engine FrontEnd2. Glass uses SmoothPlastic (205,218,227), transparency .86, reflectance .03. Reused V4 light sources and headlight attachment, firebox Neon (255,123,42) 1.4/8, warm lights (255,221,185) .44/19 except V5 Storage .76/22. All 521 active train BaseParts anchored, no colliding MeshParts. Original train with boarding timber and ramps archived in ServerStorage.OldTrainV3. Parked clones and existing seats moved to v5 coordinates, snowmobiles facing −Z. The crawler has no seat in the source walkthrough.

## Movement and cutaway

Deck Y5.5, platform Y1.5. Solid invisible proxies extend below the treads and deck because thin floating edges allowed Humanoid Climbing without a jump. No collision on side headers, handrails or roof trim. The recovery strip now tops at .7. Its walking test went from root Y3.70 at Z11.85 to Y4.50 at Z17.18. Vestibule collision spans 4.4 × 17.5 across each join. Added localized snow banks on the far approaches, measured Y.26–.29 at Z−11. The side ramp has an 18-stud plane pitched −24.624°, with smoothed snow Y−1.984 near (119,−28). Rear ramp is folded. Each leaf model stores Deployed and Folded world CFrames, Axis and IsFolded. These are stationary poses. Garage furniture boxes were moved to the new mesh centres. Vehicle movement and hinge animation remain outside this walkthrough.

Used the actual spawned Studio character, default jump power 50, Humanoid:MoveTo and Jump with the input controller disabled for repeatability. No character teleport. Walking attempts on all six platform treads stopped at root Y5.3–5.4. A separate jump from each arrived at Y8.50. Approach the step before jumping. A standing jump launched back at Z16 can land on the tread instead of the floor. The timed background jump helper was unreliable, so individual live jump commands were used for the final checks. Tested vestibules from snow by walking up to the edge, then jumping. All four reached Y8.50. Also tested the platform side at X262.1 without a tread. These are sampled approaches, not a guarantee for every avatar or angle.

Traversed the cab, Storage centre, sleeper corridor at Z6, Medbay and garage. Entered rooms at X212.1, 201.1, 191.1 and 180.1 to Z−1.2 or farther. Seated in cab at Y9.46 and each sled at Y9.58. Walk around the sled tails at Z5 and use the cross aisle near X115. Walked down to (119,1.02,−30.2) and back to (119,8.5,−9.8). The first pass exposed a misplaced workbench collider, corrected in both Edit and Play. Play console showed a discarded Stats property probe error and Studio camera reset notice from the test harness. No gameplay script errors observed.

TrainCutaway uses local transparency with a 0.35-stud join margin, 8.7/9.6 camera side thresholds and ~0.17 s fade. Readback at Storage confirmed roof hidden, facing wall/glass and sliding door hidden, opposite wall and end visible. Reverse view swapped walls, centre view restored both walls and exit restored roof. No bright roof seam seen in captures. Narrow openings, decorative rail intersections and camera angles directly down the train can still occlude a player. No mobile or separate multiplayer test.

## Play captures and measurements

Scriptable Play camera, 58° FOV, .45 s settling then 60 RenderStepped intervals. Means use Stats.SceneTriangleCount and SceneDrawcallCount, not source triangle sums or a full multipass profile. Bunk sample during movement. Short desktop samples only.

|View|FPS|Scene triangles|Draws|
|---|---:|---:|---:|
|Platform|59.97|421,237|471|
|Storage|60.03|241,715|266|
|Bunk|60.01|221,843|250|

[Platform](../captures/v6-01-platform.jpg) · [Beside car](../captures/v6-02-beside.jpg) · [Jump](../captures/v6-03-boarding.jpg) · [Front](../captures/v6-04-front.jpg) · [Ramp](../captures/v6-05-ramp.jpg) · [Storage](../captures/v6-06-storage.jpg) · [Bunks](../captures/v6-07-bunks.jpg) · [Medbay](../captures/v6-08-medbay.jpg) · [Cab](../captures/v6-09-cab.jpg)
