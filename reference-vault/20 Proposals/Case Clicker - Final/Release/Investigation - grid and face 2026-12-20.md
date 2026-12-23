# Grid and face investigation · 20 December 2026

Private Test 133744165255328, supplied v2.1.4 session. One solo Play, stopped back in Edit. No saves, QA attributes, setting changes or fixes.

## Grid — reproduced before gameplay

[Edit overview](../Evidence/Studio/invest-edit.jpg) · [Edit town](../Evidence/Studio/invest-edit-town.jpg) · [Solo rear](../Evidence/Studio/invest-play.jpg) · [Solo front](../Evidence/Studio/invest-front.jpg)

The square pattern follows flat part surfaces in Edit and Play, including smooth R6 limbs in Play. The rounded head, grass slopes and some rock textures do not show the same lines. The older v2.1-vip-overhead.jpg already shows gridded walls and trees. No evidence of a v2.1.3/4 regression. Most consistent with a Studio rendering or material visualization issue. The exact renderer switch or texture fallback remains unconfirmed. No evidence the game deliberately draws these lines.

Parsed the verified-before-R6 v2.1.2 backup and Final XML separately. Both have 18,879 Parts and zero Texture, MaterialVariant, SurfaceAppearance or Decal instances. Ordered (name,text) lists for Material, MaterialVariantSerialized, Materials, MaterialColors, SmoothGrid and names ending in Surface matched across 159,171 fields (Python str SHA256 eef52bb859f9a4c44f8c04d8f8e0679275cfdfc724d39e2840f7758be446308e). Edit MaterialService has zero children. Live Workspace had zero Textures or SurfaceAppearances. Smooth front surfaces also show lines, ruling out Studs as a common cause.

Studio quality Automatic, Edit Level21. Client SettingsGraphicsPreset Auto, shadows and effective shadows true, environment effects true, seven managed environment objects. Evidence/place_sources.luau lines 29959–60, 30022, 30724–75 tie presets to shadows, particles and clouds/post effects. They cannot explain Edit. No quality A/B performed. First compare a clean Studio baseplate with smooth Plastic and Fabric against this viewport and check Studio visualization toggles before changing world assets. No map or preset patch recommended.

## Face — front visible, rear blank

The supplied oblique screenshot is consistent with looking from behind. Solo rear is blank and the same avatar has a clear smile from the front (head look vector approximately 0,0,-1). No face regression reproduced. The original multiplayer camera direction was not recorded, so a separate front-facing multiplayer failure remains unverified.

Client and server both had Head Part 2×1×1 and Torso Part 2×2×1, transparency 0, smooth front, empty material variant. Head contains Mesh (SpecialMesh, Head, scale 1.25 each axis, no image) and face (Decal, Front, transparency 0, rbxasset://textures/face.png). Torso contains roblox (Decal, Front, transparency 0, empty texture). No other parts, accessories, clothing, Textures or SurfaceAppearances covering either. Attachments, overhead GUI, joints and local listener do not replace the face.

Server six parts black Plastic, Body Colors black. Client Body Colors still black but all six actual parts #6A9361 Fabric at 6,418 VALUE, ClassicLookTier Sage wool. Owner's 4,778 falls in Honey wool (#B98E49 Fabric, 3,600–5,199), consistent with tan under scene lighting. Evidence/place_sources.luau lines 21195–21266 paint named R6 parts locally using own InventoryRAP and zero for other players. Black BodyColors alone cannot diagnose rendered contrast.

Before v2.1.3 automatic spawning with appearance disabled depended on place rig settings. The backup already calls ClassicStyle.paint. It requires R6 and named parts, no clothing, BodyColors, mesh or face attributes. Forced empty-description R6 supplies the mesh and decal. v2.0.3-all8-r6.jpg and v2.1-vip-overhead.jpg show smiles, v2.0.3-boot.jpg shows the back and v2.0.3-cantwear-fit.jpg obscures the avatar.

No spawn or decal change recommended. For any recurrence capture the affected client's front and actual Head.Color, Material and decal transparency together before considering a contrast fix.

## Resolution (Dot, 2026-12-20)
Cause: Studio View > **Show Grid Material** was on (Studio-only visualization). Turning it off restored legacy grass/stone/leaf textures on the untouched v2.0.3 backup. Not a game or publishing issue; live players are unaffected. Keep legacy materials (2022 materials looked less faithful). Studio version 0.751.0.7511598. No game change needed.
