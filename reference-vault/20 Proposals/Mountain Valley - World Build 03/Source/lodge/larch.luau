-- World 03 • Larch Rise. Run ONCE in Studio Edit on the local Build 03 branch.
-- Units in studs. All construction is native, anchored, embedded geometry.
-- New original village above the existing east gallery, not a historical replica.
local W = workspace
local RS = game:GetService("RunService")
assert(RS:IsStudio() and not RS:IsRunning() and game.PlaceId == 0, "Local edit only")
assert(W:GetAttribute("CCWorldBuild") == 3 and not W:FindFirstChild("CCWorld03Larch"), "Requires clean Build 03")
local garden = assert(W.CCWorld02Parasol:FindFirstChild("New east garden • original extension"))
local V, H, CF, A = Vector3.new, Color3.fromHex, CFrame.new, CFrame.Angles
local function findGatePart(name, y, depth)
  local found
  for _, p in ipairs(garden:GetChildren()) do
    if
      p:IsA("BasePart")
      and p.Name == name
      and (p.Position - V(172.2, y, 68.15)).Magnitude < 0.1
      and math.abs(p.Size.Z - depth) < 0.1
      and p.CanCollide
    then
      assert(not found, "Ambiguous east gate")
      found = p
    end
  end
  return assert(found, "Missing original " .. name)
end
local curb = findGatePart("East retaining curb", 2.9, 31.28)
local wall = findGatePart("Invisible cliff safety plane", 8.55, 31.33)
local function group(parent, name)
  local g = Instance.new("Model")
  g.Name = name
  g.Parent = parent
  return g
end
local district = group(nil, "CCWorld03Larch")
local lane = group(district, "01 • Gallery threshold and larch lane")
local lodge = group(district, "02 • Marten Lodge")
local survey = group(district, "03 • Chart house")
local lookout = group(district, "04 • Trestle and fire lookout")
local forest = group(district, "05 • Larch and fir garden")
local woodstore = group(district, "06 • Split-wood byre")
local count, solids = 0, 0
local wood = "593C31"
local deep = "3E302A"
local cedar = "936043"
local fir = "215458"
local lime = "F1D59C"
local iron = "354349"
local stone = "81796A"
local brick = "A53F2B"
local function part(g, n, cf, size, c, m, solid, kind)
  local p = Instance.new(kind or "Part")
  p.Name = n
  p.Size = size
  p.CFrame = cf
  p.Color = H(c)
  p.Material = Enum.Material[m or "Wood"]
  p.Anchored = true
  p.CanCollide = solid == true
  p.CanQuery = solid == true
  p.CanTouch = kind == "Seat"
  p.TopSurface = Enum.SurfaceType.Smooth
  p.BottomSurface = Enum.SurfaceType.Smooth
  if solid then
    solids = solids + 1
  end
  if size.X * size.Y * size.Z < 0.4 then
    p.CastShadow = false
  end
  count = count + 1
  p.Parent = g
  return p
end
local function builder(g, frame)
  local function b(n, x, y, z, w, h, d, c, m, solid, rot, kind)
    return part(g, n, frame * CF(x, y, z) * (rot or CFrame.identity), V(w, h, d), c, m, solid, kind)
  end
  local function line(n, a, t, w, h, c, m, solid)
    local delta = t - a
    local up = math.abs(delta.Unit.Y) > 0.999 and Vector3.xAxis or Vector3.yAxis
    return part(g, n, frame * CFrame.lookAt((t + a) * 0.5, t, up), V(w, h, delta.Magnitude), c, m, solid)
  end
  return b, line
end
local function grade(x)
  return math.clamp(1.8 + (x - 177) * 0.18, 1.8, 7.95)
end
local function letter(p, msg, face, size)
  local gui = Instance.new("SurfaceGui")
  gui.Face = face
  gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
  gui.PixelsPerStud = 32
  gui.LightInfluence = 0.18
  gui.MaxDistance = 112
  gui.Parent = p
  local txt = Instance.new("TextLabel")
  txt.Position = UDim2.fromScale(0.04, 0.06)
  txt.Size = UDim2.fromScale(0.92, 0.88)
  txt.Text = msg
  txt.TextColor3 = H("F8DFAC")
  txt.BackgroundTransparency = 1
  txt.TextScaled = true
  txt.Font = size or Enum.Font.Garamond
  txt.Parent = gui
end
local function lamp(b, x, y, z, s)
  b("Cast iron crown", x, y + 0.56 * s, z, 1.08 * s, 0.24 * s, 1.08 * s, iron, "Metal")
  local lens = b("Lamp amber lens", x, y, z, 0.78 * s, 1.02 * s, 0.78 * s, "FFD283", "Neon")
  lens.CastShadow = false
  b("Lantern base", x, y - 0.58 * s, z, 0.97 * s, 0.21 * s, 0.97 * s, iron, "Metal")
end
local function bench(b, x, y, z, w, back)
  b("Bench seat", x, y + 1.36, z, w, 0.34, 1.58, "84432E", "Wood", true)
  b("Painted back", x, y + 2.24, z + back * 0.72, w, 1.32, 0.23, fir, "Wood", true)
  for _, s in ipairs({ -1, 1 }) do
    b("Bench shoe", x + s * (w * 0.5 - 0.68), y + 0.62, z, 0.47, 1.25, 1.23, deep, "Wood")
  end
end
-- A 12.4 stud dry seam. Curbs close only the two shoulders; the opening lies
-- south of the Parasol interpretive board and north of the last pillar.
do
  local b, line = builder(lane, CFrame.identity)
  for _, ends in ipairs({ { 52.55, 64.3 }, { 76.7, 83.75 } }) do
    local z = (ends[1] + ends[2]) * 0.5
    local len = ends[2] - ends[1]
    b("Old curb return", 172.2, 2.9, z, 0.65, 0.50, len + 0.08, "D0BC95", "Sandstone", true)
    local guard = b("Shoulder return safety", 172.2, 8.55, z, 0.22, 11.8, len + 0.13, "FFFFFF", "SmoothPlastic", true)
    guard.Transparency = 1
    guard.CastShadow = false
  end
  b("Threshold • broad sandstone", 174.05, 1.826, 70.5, 6.12, 1.98, 12.4, "B1A083", "Sandstone", true)
  -- A single smooth sloped collider; separate weathered mineral strips articulate its edges.
  local a, t = V(177, 2.8, 70.5), V(212, 9, 70.5)
  local function slope(name, s, e, width, h, c, m, solid)
    local cf = CFrame.lookAt((s + e) * 0.5, e)
    return part(lane, name, cf * CF(0, -h * 0.5, 0), V(width, h, (e - s).Magnitude + 0.12), c, m, solid)
  end
  slope("Continuous uphill grade", a, t, 11.7, 1.98, "B7A07B", "Sandstone", true)
  for _, s in ipairs({ -1, 1 }) do
    local edge = V(0, 0.075, s * 5.66)
    slope("Weathered lane edging", a + edge, t + edge, 0.6, 1.98, "877B69", "Slate", false)
    for i = 0, 8 do
      local p = a:Lerp(t, (i + 0.5) / 9)
      b(
        "Limestone widening",
        p.X,
        p.Y - 0.82,
        p.Z + s * (6.06 + 0.45 * math.sin(i * 3.4)),
        3.7,
        1.54,
        1.7,
        i % 3 == 2 and "B9A685" or "A29370",
        "Sandstone",
        true,
        A(0, 0, math.atan(6.2 / 35))
      )
    end
  end
  b("Village flagstone apron", 219.15, 7.97, 70.47, 14.65, 2.06, 13.18, "B59E7F", "Sandstone", true)
  b("Chart house footway", 220.5, 7.97, 61.42, 10.6, 2.06, 6.6, "B9A584", "Sandstone", true)
  for _, x in ipairs({ 179, 196, 210 }) do
    local s = x == 196 and -1 or 1
    local y = grade(x)
    b("Waylamp post", x, y + 3.47, 70.5 + s * 7.3, 0.53, 7.75, 0.53, wood, "Wood", true)
    b("Flagstone socket", x, y + 0.55, 70.5 + s * 7.3, 1.16, 1.9, 1.16, stone, "Slate", true)
    lamp(b, x, y + 7.9, 70.5 + s * 7.3, 1)
  end
  -- Tied two-beam route marker on the south side of the fork.
  b("Trail oak", 215, 11.75, 78.42, 0.57, 7.75, 0.57, deep, "Wood", true)
  letter(b("Trail marker", 214.57, 14.09, 78.42, 0.34, 1.46, 7.4, fir, "Wood"), "MARTEN LODGE", Enum.NormalId.Left, Enum.Font.GothamBold)
  letter(b("Trail marker", 214.57, 12.34, 78.42, 0.34, 1.25, 7.4, brick, "Wood"), "‹  LOOKOUT", Enum.NormalId.Left, Enum.Font.GothamBold)
  line("Sign arm", V(215, 15, 76.8), V(215, 15, 80.12), 0.39, 0.3, wood)
end
-- Two place-specific buildings on independent local axes; local +Z faces the arrival.
-- Real window holes and rain-queryable roofs, not printed facades.
local function alpine(g, frame, big)
  local b, line = builder(g, frame)
  local span = big and 13.25 or 9.45
  local depth = big and 25.6 or 14.8
  local height = big and 11.65 or 10.35
  local rise = big and 11.75 or 7.85
  local door = big and 4.05 or 3.62
  local porch = big and 6.65 or 5.5
  local peak = height + rise
  local plaster = big and "E4C390" or "D29445"
  local paint = big and "275961" or "943E32"
  local roof = big and "A43A28" or "245357"
  local ridges = big and "742E25" or "193B42"
  local win = big and 5.95 or 3.56
  local winMid = (door + span) * 0.5
  local length = depth + porch + 2.27
  local centerZ = (porch + 1.14 - depth - 1.13) * 0.5
  b("Battered stone base", 0, -1.69, -depth * 0.5, 2 * span + 0.63, 2.5, depth + 0.66, "766E60", "Slate", true)
  b("Fitted floor", 0, -0.28, -depth * 0.5, 2 * span + 0.33, 0.56, depth + 0.38, big and "AB7748" or "99673E", "WoodPlanks", true)
  b("Verandah planks", 0, -0.30, porch * 0.5, 2 * span + 0.56, 0.58, porch + 0.25, "976240", "WoodPlanks", true)
  b("Sawn verandah rim", 0, -0.65, porch, 2 * span + 0.8, 1.20, 0.34, wood, "Wood", true)
  for _, s in ipairs({ -1, 1 }) do
    b("Porch sill", s * span, -0.56, porch * 0.5, 0.52, 0.96, porch, deep, "Wood", true)
    b("Outside pier", s * span, -1.65, porch - 0.32, 1.48, 2.66, 1.46, stone, "Slate", true)
    -- The hut's west edge is deliberately open for the crossing trestle.
    if big or s == 1 then
      b("Posted canopy", s * span, height * 0.5, porch - 0.32, 0.75, height, 0.75, wood, "Wood", true)
      b("Porch plinth", s * span, 0.71, porch - 0.32, 1.05, 1.42, 1.04, stone, "Slate", true)
      line("Knee brace", V(s * span, height - 3, porch - 0.32), V(s * (span - 3), height, porch - 0.32), 0.58, 0.53, wood)
      line("Return brace", V(s * span, height - 2.47, porch - 0.32), V(s * span, height, porch - 2.89), 0.52, 0.52, wood)
    else
      line("West canopy cantilever", V(-span, height - 2.78, 0), V(-span, height, porch - 0.3), 0.65, 0.68, wood)
    end
    -- Front facade around an open doorway and two glazed openings.
    local edgeWidth = (span - door - win) * 0.5
    b("Front upright plaster", s * (door + edgeWidth * 0.5), height * 0.5, 0, edgeWidth, height, 0.74, plaster, "Concrete", true)
    b("Front upright plaster", s * (span - edgeWidth * 0.5), height * 0.5, 0, edgeWidth, height, 0.74, plaster, "Concrete", true)
    b("Low coursed skirt", s * winMid, 1.47, 0, win, 2.94, 0.76, "99826D", "Slate", true)
    b("Window crown", s * winMid, (height + 7.49) * 0.5, 0, win, height - 7.49, 0.74, plaster, "Concrete", true)
    local glass = b("Amber sky glass", s * winMid, 5.215, 0, win, 4.55, 0.17, "FFD589", "SmoothPlastic", true)
    glass.Transparency = 0.46
    glass.CastShadow = false
    glass.Reflectance = 0.055
    for _, p in ipairs({ -1, 1 }) do
      b("Window trim", s * winMid + p * (win * 0.5), 5.20, 0.11, 0.33, 5.08, 1.03, deep)
      b("Painted shutter", s * winMid + p * (win * 0.5 + 0.61), 5.18, 0.47, big and 0.92 or 0.76, 4.84, 0.33, paint, "WoodPlanks")
      b("Frame rail", s * winMid, 5.21 + p * 2.32, 0.12, win + 0.36, 0.34, 1.12, wood)
    end
    b("Window mullion", s * winMid, 5.21, 0.03, 0.18, 4.42, 0.29, lime)
    b("Window transom", s * winMid, 5.79, 0.02, win, 0.15, 0.31, lime)
    b("Threshold jamb", s * door, 4.37, 0, 0.56, 8.74, 1.27, wood, "Wood", true)
    b("Handle-height brass latch", s * (door - 0.04), 3.66, 0.69, 0.21, 0.74, 0.13, "DDA03D", "Metal")
    -- Side walls: an uninterrupted forest view inside, shadowed vertical posts outside.
    local sideSpan = big and 12.3 or 6.12
    local segment = (depth - sideSpan) * 0.5
    for _, k in ipairs({ -1, 1 }) do
      b("Gable post", s * span, height * 0.5, k == -1 and -depth or 0, 0.94, height + 0.26, 0.91, wood, "Wood", true)
      b(
        "Plaster infill",
        s * span,
        height * 0.5,
        -depth * 0.5 + k * (sideSpan + segment) * 0.5,
        0.76,
        height,
        segment,
        plaster,
        "Concrete",
        true
      )
      b("Larch jamb", s * span, 5.25, -depth * 0.5 + k * sideSpan * 0.5, 0.97, 5.23, 0.41, wood)
    end
    if big and s == 1 then
      b("Wing lintel", s * span, 10.17, -depth * 0.5, 0.97, 2.96, sideSpan, "E6C68A", "Concrete", true)
      b("Opening beam", s * span, 8.85, -depth * 0.5, 1.25, 0.51, sideSpan + 0.85, wood, "Wood", true)
    else
      b("Side stone base", s * span, 1.43, -depth * 0.5, 0.76, 2.86, sideSpan, "917B66", "Slate", true)
      b("High beam infill", s * span, (height + 7.62) * 0.5, -depth * 0.5, 0.77, height - 7.62, sideSpan, plaster, "Concrete", true)
      local pane = b("Forest glass", s * span, 5.24, -depth * 0.5, 0.16, 4.76, sideSpan, "99C0B7", "SmoothPlastic", true)
      pane.Transparency = 0.49
      pane.CastShadow = false
      for _, dy in ipairs({ 2.86, 7.62 }) do
        b("Side sill", s * span, dy, -depth * 0.5, 1.16, 0.34, sideSpan + 0.54, wood)
      end
      for j = 1, (big and 3 or 1) do
        b("Casement", s * span, 5.24, -segment - j * sideSpan / (big and 4 or 2), 0.42, 4.75, 0.26, deep)
      end
    end
    b("Sway beam", s * span, height, -depth * 0.5 + porch * 0.5, 0.92, 0.89, length, wood, "Wood", true)
    -- Two triangles per gable, open under ridge inside.
    for _, z in ipairs({ 0, -depth }) do
      b(
        "Gable Limewash",
        s * span * 0.5,
        height + rise * 0.5,
        z,
        0.71,
        rise,
        span,
        plaster,
        "Concrete",
        true,
        A(0, -s * math.pi / 2, 0),
        "WedgePart"
      )
      line("Gable trim", V(s * span, height, z + 0.42), V(0, peak, z + 0.42), 0.54, 0.61, wood)
    end
    local theta = math.atan(rise / span)
    local half = span + 1.67
    local roofY = peak - half * 0.5 * rise / span + 0.38
    b(
      "Pitched weather roof",
      s * half * 0.5,
      roofY,
      centerZ,
      half / math.cos(theta) + 0.46,
      0.76,
      length,
      roof,
      "Slate",
      true,
      A(0, 0, -s * theta)
    )
    for j = 0, (big and 7 or 5) do
      local z = porch + 1.14 - j * length / (big and 7 or 5)
      b("Folded seam", s * half * 0.5, roofY + 0.57, z, half / math.cos(theta), 0.19, 0.23, ridges, "Metal", false, A(0, 0, -s * theta))
    end
    b("Eaves gutter", s * half, peak - half * rise / span + 0.09, centerZ, 0.49, 0.83, length + 0.36, ridges, "Metal")
    for _, z in ipairs({ porch + 1.14, -depth - 1.13 }) do
      b("Carved verge", s * half * 0.5, roofY - 0.33, z, half / math.cos(theta) + 0.66, 1.06, 0.56, deep, "Wood", false, A(0, 0, -s * theta))
      b(
        "Gilt weather edge",
        s * half * 0.5,
        roofY - 0.21,
        z + (z > 0 and 0.33 or -0.33),
        half / math.cos(theta) + 0.52,
        0.22,
        0.10,
        "D8AC69",
        "Wood",
        false,
        A(0, 0, -s * theta)
      )
    end
    line("Forecourt truss", V(s * (span - 0.58), height, porch - 0.32), V(0, peak - 0.29, porch - 0.32), 0.71, 0.77, wood)
    line("Rising brace", V(s * (span * 0.68), height, porch - 0.32), V(0, height + rise * 0.48, porch - 0.32), 0.58, 0.61, wood)
  end
  b("Rear plaster wall", 0, height * 0.5, -depth, 2 * span, height, 0.74, plaster, "Concrete", true)
  b("Door soffit", 0, (height + 8.66) * 0.5, 0, 2 * door, height - 8.66, 0.74, plaster, "Concrete", true)
  b("Door lintel", 0, 8.68, 0, 2 * door + 1, 0.66, 1.29, wood, "Wood", true)
  b("Ridge roll", 0, peak + 0.91, centerZ, 0.97, 0.73, length + 1.03, ridges, "Metal")
  for _, z in ipairs({ -depth, -depth * 0.53, 0.25, porch - 0.32 }) do
    b("Tie beam", 0, height, z, 2 * span + 1.45, 0.8, 0.74, wood, "Wood", true)
    b("King post", 0, height + rise * 0.5, z, 0.72, rise, 0.72, wood, "Wood", true)
  end
  for _, s in ipairs({ -1, 1 }) do
    line("Open interior truss", V(s * span, height, -depth * 0.53), V(0, peak, -depth * 0.53), 0.65, 0.88, wood)
    line("Angled strut", V(s * span * 0.63, height + rise * 0.37, -depth * 0.53), V(0, height, -depth * 0.53), 0.54, 0.64, wood)
  end
  local signZ = porch + 0.33
  local plaque = b("Cut oak plaque", 0, height - 1.56, signZ, big and 13.1 or 10.06, big and 2.35 or 1.90, 0.48, paint, "Wood", true)
  letter(plaque, big and "MARTEN LODGE" or "CHART HOUSE", Enum.NormalId.Back)
  for _, s in ipairs({ -1, 1 }) do
    b("Wrought hanger", s * (big and 5.6 or 4.6), height - 0.67, signZ, 0.16, 1.89, 0.17, iron, "Metal")
  end
  b("Lantern chain", 0, height - 0.99, -depth * 0.53, 0.115, 2, 0.115, iron, "Metal")
  lamp(b, 0, height - 2.34, -depth * 0.53, 1.05)
  -- Warm lamp, no automated gameplay. Practical weather controller may augment this at night.
  local glow = Instance.new("PointLight")
  glow.Color = H("FFD8A0")
  glow.Brightness = 0.63
  glow.Range = 19
  glow.Shadows = false
  glow.Parent = g:FindFirstChild("Lamp amber lens")
  if big then
    -- Recessed sunwheel in main gable, visible from the lane through the open truss.
    local hub = height + rise * 0.51
    local function medallion(name, z, dia, col)
      local disc = b(name, 0, hub, z, 0.29, dia, dia, col, "Wood", false, A(0, -math.pi / 2, 0))
      disc.Shape = Enum.PartType.Cylinder
    end
    medallion("Carved weather disk", porch + 0.18, 4.35, deep)
    medallion("Gilt ring", porch + 0.38, 3.86, "D9AB51")
    medallion("Painted center", porch + 0.56, 3.23, fir)
    for j = 0, 3 do
      b("Compass rose", 0, hub, porch + 0.76, 0.21, 2.95, 0.11, lime, "Wood", false, A(0, 0, j * math.pi / 4))
    end
    medallion("Rivet", porch + 0.86, 0.67, "E0A743")
    bench(b, -8.85, 0, 2.15, 5.64, -1)
    for _, s in ipairs({ -1, 1 }) do
      b("Loft casement", s * 4.31, height + 3.26, 0.41, 3.23, 4.28, 0.35, deep)
      local pane = b("Loft lamplight", s * 4.31, height + 3.26, 0.66, 2.68, 3.58, 0.17, "FFE6A2", "Neon")
      pane.Transparency = 0.39
      pane.CastShadow = false
      b("Loft crossbar", s * 4.31, height + 3.26, 0.85, 2.85, 0.22, 0.22, wood)
      b("Loft muntin", s * 4.31, height + 3.26, 0.84, 0.22, 3.67, 0.24, wood)
      b("Wrought lantern arm", s * 5.64, 7.56, 1.05, 0.24, 0.23, 1.73, iron, "Metal")
      lamp(b, s * 5.64, 6.95, 1.77, 0.86)
    end
    -- Chimney stack rises through the sloped roof on the far gable.
    b("Hearth stack", 0, 12.5, -depth + 1.79, 7.65, 25, 3.97, "74675B", "Slate", true)
    b("Stack crown", 0, 25.11, -depth + 1.79, 8.28, 0.65, 4.5, "453C36", "Slate", true)
    for _, x in ipairs({ -2.18, 0, 2.18 }) do
      b("Clay chimney pot", x, 26.15, -depth + 1.79, 1.4, 1.56, 1.35, "9C4429", "Brick")
      b("Pot lip", x, 27, -depth + 1.79, 1.68, 0.36, 1.6, "633528", "Brick")
    end
    b("Hearth stone", 0, 0.28, -20.78, 10.45, 0.56, 3.47, "6A685F", "Slate", true)
    b("Smoke black", 0, 2.63, -21.77, 6.2, 4.62, 0.29, "28201D", "Slate", true)
    for _, s in ipairs({ -1, 1 }) do
      b("Mantel pier", 3.47 * s, 2.39, -21.31, 1.36, 4.78, 1.46, "9E9079", "Slate", true)
      line("Birch log", V(-2.17, 0.99, -20.19 + s * 0.52), V(2.17, 1.05, -20.19 - s * 0.52), 0.62, 0.67, "4A2B1C")
    end
    b("Solid sawn mantel", 0, 5.29, -21.3, 9.68, 0.89, 2.17, wood, "Wood", true)
    for j = -2, 2 do
      local k = 1.28 + 0.5 * math.cos(j)
      b(
        "Amber hearth",
        j * 0.69,
        1.36 + k * 0.42,
        -20.97,
        0.75,
        k,
        0.34,
        j % 2 == 0 and "EF8522" or "D74C1C",
        "Neon",
        false,
        A(0, 0, j * 0.15),
        "WedgePart"
      )
    end
    local hearthLight = Instance.new("PointLight")
    hearthLight.Color = H("FFB05A")
    hearthLight.Range = 14
    hearthLight.Brightness = 1.46
    hearthLight.Parent = g:FindFirstChild("Amber hearth")
    -- Handwoven floor runner and dark timber settle seats. Keep the central aisle open.
    b("Red floor runner", 0, 0.038, -10.77, 7.14, 0.065, 15.7, "9C392D", "Fabric")
    for _, s in ipairs({ -1, 1 }) do
      b("Runner border", s * 3.17, 0.081, -10.77, 0.19, 0.03, 15.37, "EDBB64", "Fabric")
      local sit =
        builder(g, frame * CF(s == 1 and 8.92 or -7.52, 0, s == 1 and -22.76 or -13.45) * A(0, s == 1 and math.pi or -math.pi / 2, 0))
      bench(sit, 0, 0, 0, 7.54, 1)
      sit("Warm wool pillow", -2.3, 1.85, 0.21, 1.9, 1.08, 0.87, "BE7228", "Fabric", false, A(0.17, 0, 0.28))
      b("Timber table", s * 9.38, 2.51, -5.42, 4.36, 0.47, 2.87, cedar, "Wood", true)
      for _, j in ipairs({ -1, 1 }) do
        b("Trestle end", s * 9.38 + j * 1.53, 1.18, -5.42, 0.42, 2.35, 2.16, deep, "Wood", true)
      end
      b("Folded coverlet", s * 9.38, 2.97, -5.42, 2.08, 0.43, 1.85, s == 1 and fir or brick, "Fabric")
    end
  else
    -- Chart house: warm workroom with a freestanding survey model and hand cut relief.
    b("Chart case", 0, 5.55, -depth + 0.48, 12.57, 5.9, 0.51, wood, "Wood", true)
    b("Chart water", 0, 5.55, -depth + 0.78, 11.92, 5.4, 0.16, "437779", "Wood")
    for _, v in ipairs({
      { -3.4, 6.2, 4.5, 3.1, 0.23 },
      { 1.7, 4, 6.29, 1.1, 0.06 },
      { 4.1, 6.6, 2.21, 2.44, -0.13 },
      {
        -0.8,
        7.32,
        2.75,
        1.14,
        -0.20,
      },
    }) do
      b("Shore relief", v[1], v[2], -depth + 0.9, v[3], v[4], 0.18, "B5AA60", "Wood", false, A(0, 0, v[5]))
    end
    for j = 0, 5 do
      b("Route pin", j * 1.2 - 3.22, 5.02 + 0.56 * math.sin(j * 0.47), -depth + 1.09, 0.21, 0.21, 0.21, "FFCD63", "Metal")
    end
    b("Chart table", 0, 2.75, -11.49, 9.47, 0.48, 3.78, cedar, "Wood", true)
    for _, x in ipairs({ -3.87, 3.87 }) do
      b("Slab leg", x, 1.29, -11.49, 0.53, 2.59, 3.05, wood, "Wood", true)
    end
    b("Lake survey", -0.47, 3.04, -11.4, 4.76, 0.12, 2.65, lime, "Sandstone", false, A(0, 0.13, 0))
    for j = 1, 2 do
      local scroll = b("Chart roll", 2.12 + j * 0.62, 3.25, -11.4, 2.95, 0.47, 0.47, lime, "Wood", false, A(0, -math.pi / 2, 0))
      scroll.Shape = Enum.PartType.Cylinder
    end
    bench(b, -5.9, 0, -2.51, 4.54, 1)
  end
end
alpine(lodge, CFrame.fromMatrix(V(232.5, 9, 70.5), Vector3.zAxis, Vector3.yAxis), true)
alpine(survey, CF(220.5, 9, 53), false)
-- Cross gable turns the lake-facing lodge into a small L-plan. The side room
-- has a separate long view up-valley and opens directly into the main hall.
do
  local b, line = builder(lodge, CF(245.3, 9, 83.75))
  b("Reading room footing", 0, -1.36, 5.54, 13.15, 2.17, 11.45, stone, "Slate", true)
  b("Book room floor", 0, -0.27, 5.53, 12.94, 0.54, 11.14, "AB7748", "WoodPlanks", true)
  for _, s in ipairs({ -1, 1 }) do
    b("Side return", s * 6.15, 5.17, 5.57, 0.75, 10.34, 11.10, "E4C390", "Concrete", true)
    b("Paneled corner", s * 6.15, 5.22, 11.1, 0.95, 10.59, 0.98, wood, "Wood", true)
    b("Porch timber", s * 6.15, 5.22, 5.15, 0.94, 10.47, 0.74, wood)
    b("End panel", s * 5.18, 5.17, 11.1, 2.01, 10.34, 0.74, "E4C390", "Concrete", true)
    b("Annex gable", s * 3.075, 13.45, 11.1, 0.76, 6.22, 6.15, "E4C390", "Concrete", true, A(0, -s * math.pi / 2, 0), "WedgePart")
    b("Cross-gable roof", s * 3.78, 13.19, 3.43, 11.12, 0.76, 18.66, "AE402D", "Slate", true, A(0, 0, -s * math.atan(6.22 / 6.15)))
    for _, z in ipairs({ -3.96, 1.02, 6.52, 11.4 }) do
      b("Cross-gable standing seam", s * 3.78, 13.89, z, 10.91, 0.19, 0.19, "742E25", "Metal", false, A(0, 0, -s * math.atan(6.22 / 6.15)))
    end
    line("Annex bargeboard", V(0, 16.93, 12.86), V(s * 7.78, 9.07, 12.86), 0.55, 0.87, deep)
    b("Annex purlin", s * 6.15, 10.21, 5.66, 1, 0.79, 14.86, wood)
    b("Return bookcase", s * 5.39, 3.61, 3.66, 1.28, 7.22, 5.32, deep, "Wood", true)
    for i = 1, 3 do
      b("Book ledge", s * 5.16, i * 1.74, 3.66, 1.28, 0.29, 5.32, cedar)
      for j = -1, 1 do
        local h = 1.09 + 0.09 * ((i + j) % 4)
        b(
          "Bound collection",
          s * 4.73,
          i * 1.74 + 0.12 + h * 0.5,
          3.66 + j * 1.53,
          0.51,
          h,
          1.32,
          ({ "89472D", "AF752E", "2C6662" })[(i + j) % 3 + 1],
          "Fabric"
        )
      end
    end
  end
  b("Gable rider", 0, 17.4, 3.43, 0.94, 0.75, 19.33, "742E25", "Metal")
  b("Rock skirt", 0, 1.20, 11.1, 8.38, 2.40, 0.76, "917B66", "Slate", true)
  b("End beam", 0, 9.04, 11.1, 8.41, 2.60, 0.76, "E4C390", "Concrete", true)
  local glass = b("Picture glass", 0, 5.08, 11.10, 8.4, 5.4, 0.17, "A3C8C9", "SmoothPlastic", true)
  glass.Transparency = 0.62
  for j = -2, 2 do
    b("Picture mullion", j * 2.06, 5.10, 11.1, 0.24, 5.56, 0.39, wood)
  end
  b("Transom", 0, 5.93, 11.1, 8.46, 0.31, 0.39, wood)
  b("Picture sill", 0, 2.40, 11.12, 9.18, 0.36, 1.32, wood)
  b("Verge beam", 0, 10.28, 11.16, 13.57, 0.68, 1.27, wood)
  b("Reading pendant", 0, 9.89, 5.19, 0.16, 2.55, 0.16, iron, "Metal")
  lamp(b, 0, 8.4, 5.19, 1.08)
  local seat = b("Valley reading seat", -3.77, 1.48, 8.14, 2.56, 0.47, 2.33, fir, "Wood", true, A(0, -math.pi / 2, 0), "Seat")
  seat:SetAttribute("CCWorld03ReadingSeat", true)
  b("Seat pedestal", -3.77, 0.64, 8.14, 1.63, 1.25, 1.74, wood, "Wood", true)
  b("Seat back", -4.94, 2.58, 8.14, 0.31, 2.42, 2.38, wood, "Wood", true)
  b("Seat table", 3.49, 2.43, 8.06, 3.22, 0.4, 2.74, cedar, "Wood", true)
  b("Seat table pedestal", 3.49, 1.14, 8.06, 1.27, 2.26, 1.3, deep, "Wood", true)
  b("Open almanac", 3.61, 2.69, 8.1, 2.16, 0.15, 1.58, lime, "Sandstone", false, A(0, 0.17, 0))
end
-- The original plaza reference shows warm tiles, banded barrels and close-set lamps.
-- Use our own supply stack at the lodge's threshold; no purchased/uploaded assets.
local function cask(g, cf, s)
  local b = builder(g, cf)
  local function piece(n, y, h, w, col, m, solid)
    local q = b(n, 0, y * s, 0, h * s, w * s, w * s, col, m, solid, A(0, 0, math.pi / 2))
    q.Shape = Enum.PartType.Cylinder
  end
  piece("Oak cask", 1.42, 2.84, 2.56, "95552F", "WoodPlanks", true)
  piece("Hoop", 0.50, 0.19, 2.69, "9B9582", "Metal")
  piece("Hoop", 2.32, 0.19, 2.69, "9B9582", "Metal")
  piece("Cask lid", 2.86, 0.08, 2.31, "A97047", "Wood")
end
cask(lodge, CF(229.48, 9, 80.7), 1.04)
cask(lodge, CF(229.28, 9, 77.74), 0.86)
cask(lodge, CF(226.84, 9, 79.81), 0.90)
do
  local b = builder(lane, CFrame.identity)
  for i = 0, 4 do
    for j = 0, 3 do
      b(
        "Warm-set paver",
        213.40 + 2.82 * i,
        9.027,
        65.64 + 3.22 * j,
        2.79,
        0.046,
        3.19,
        (i + j) % 2 == 0 and "C69565" or "D4A871",
        "Sandstone"
      )
    end
  end
end
-- Climbing trestle, protected on both sides, drawn as a visible plank bridge
-- over the slope. Only the continuous walkable deck bears the avatar.
do
  local b, line = builder(lookout, CFrame.identity)
  local a, e = V(211, 9, 56), V(190, 17, 56)
  local base = CFrame.lookAt((a + e) * 0.5, e)
  local len = (e - a).Magnitude
  part(lookout, "Trestle smooth grade", base * CF(0, -0.41, 0), V(7.57, 0.82, len + 0.22), "8D5737", "WoodPlanks", true)
  for j = 1, 17 do
    part(
      lookout,
      "Dressed bridge timber",
      base * CF(0, 0.027, len * ((j - 0.5) / 17 - 0.5)),
      V(7.75, 0.095, len / 17 - 0.05),
      j % 3 == 0 and "985E3B" or "A56844",
      "Wood",
      false
    )
  end
  for _, s in ipairs({ -1, 1 }) do
    local side = V(0, 0, s * 3.52)
    for _, h in ipairs({ -0.58, 1.3, 3.44 }) do
      local offset = side + V(0, h, 0)
      line("Hand-hewn handrail", a + offset, e + offset, h < 0 and 0.62 or 0.34, h < 0 and 0.72 or 0.42, h < 0 and deep or wood, "Wood", true)
    end
    for j = 0, 4 do
      local p = a:Lerp(e, j / 4) + side
      local foot = grade(p.X) - 0.8
      local tall = p.Y - foot + 3.83
      b("Sawn trestle post", p.X, foot + tall * 0.5, p.Z, 0.55, tall, 0.55, wood, "Wood", true)
      b("Weather cap", p.X, p.Y + 3.95, p.Z, 0.72, 0.25, 0.72, iron, "Metal")
      b("Masonry footing", p.X, foot + 1.15, p.Z, 1.24, 2.3, 1.26, stone, "Slate", true)
      if j >= 2 then
        line("Diagonal bracing", a:Lerp(e, (j - 1) / 4) + side - V(0, 0.66, 0), V(p.X, foot + 1.80, p.Z), 0.38, 0.37, deep)
      end
    end
  end
  local xs = { 178.53, 184.25, 190 }
  local zs = { 49.84, 52.48, 59.52, 62.16 }
  b("Lookout platform", 184.21, 16.55, 56, 12.01, 0.9, 12.84, "96613C", "WoodPlanks", true)
  for _, x in ipairs({ 178.53, 190 }) do
    for _, z in ipairs({ 49.84, 62.16 }) do
      local foot = grade(x) - 1.3
      local top = x < 180 and 26.41 or 25.02
      b("Fir bollard", x, (foot + top) * 0.5, z, 0.76, top - foot, 0.76, wood, "Wood", true)
      b("Stone pier", x, foot + 1.46, z, 1.85, 2.91, 1.85, stone, "Slate", true)
      b("Black iron shoe", x, 16.44, z, 1.05, 0.67, 1.05, iron, "Metal")
      line("Knee below deck", V(x, 11.41, z), V(184.25, 16.12, z), 0.55, 0.55, deep)
      line("Knee under eave", V(x, top - 2.97, z), V(x + (x < 180 and 2.89 or -2.89), top - 0.29, z), 0.43, 0.44, cedar)
    end
  end
  for _, z in ipairs({ 49.84, 62.16 }) do
    b("Lower sill", 184.26, 16.15, z, 12.7, 0.97, 0.68, deep, "Wood", true)
    b("Guard staple", 184.26, 18.88, z, 0.44, 3.85, 0.45, wood, "Wood", true)
    for _, y in ipairs({ 18.25, 20.26 }) do
      b("Lookout rails", 184.26, y, z, 11.52, 0.41, 0.39, wood, "Wood", true)
    end
    for j = 1, 2 do
      line("Lookout lattice", V(xs[j], 18.25, z), V(xs[j + 1], 20.26, z), 0.25, 0.24, cedar)
    end
    line("Bargeboard", V(177.3, 26.46, z), V(191.2, 24.74, z), 0.77, 0.83, wood)
  end
  for i = 1, 3 do
    if i ~= 2 then
      b("Return rail", 190, 18.78, (zs[i] + zs[i + 1]) * 0.5, 0.41, 3.75, zs[i + 1] - zs[i], wood, "Wood", true)
    end
  end
  for _, y in ipairs({ 18.25, 20.26 }) do
    b("Lake rail", 178.53, y, 56, 0.41, 0.36, 12.6, wood, "Wood", true)
  end
  b("Twinned west post", 178.53, 18.76, 56, 0.39, 3.82, 0.39, wood, "Wood", true)
  b("Lookout copper roof", 184.25, 25.99, 56, 14.49, 0.57, 14.48, "225F5E", "Metal", true, A(0, 0, -0.123))
  for j = 0, 3 do
    b("Copper lap", 184.25, 26.32, 49.51 + j * 4.32, 14.36, 0.22, 0.26, "193F3D", "Metal", false, A(0, 0, -0.123))
  end
  b("Rise pennant mast", 179.15, 28.01, 61.27, 0.28, 8.09, 0.28, iron, "Metal")
  b("Swallowtail", 180.89, 30.41, 61.27, 3.36, 1.92, 0.11, brick, "Fabric")
  for _, s in ipairs({ -1, 1 }) do
    b(
      "Forked pennant",
      183.32,
      30.41 + s * 0.48,
      61.27,
      0.105,
      0.96,
      1.51,
      brick,
      "Fabric",
      false,
      A(0, -math.pi / 2, s > 0 and math.pi or 0),
      "WedgePart"
    )
  end
  b("Signal band", 180.11, 30.41, 61.22, 0.43, 1.89, 0.14, "F5BC4F", "Fabric")
end
-- A small woodshed on the uphill verge. Leave the cart track wide and irregular.
do
  local b, line = builder(woodstore, CF(204.45, 7.91, 88.51) * A(0, math.pi + 0.09, 0))
  b("Rough plinth", 0, -1.33, 0, 13.88, 2.60, 7.19, "817160", "Slate", true)
  b("Rough floor", 0, 0.07, 0, 14, 0.31, 7.47, cedar, "WoodPlanks", true)
  for _, s in ipairs({ -1, 1 }) do
    b("Back stump", s * 6.27, 3, -3.27, 0.55, 6.34, 0.55, wood, "Wood", true)
    b("Tall corner", s * 6.27, 4, 3.27, 0.55, 8.34, 0.55, wood, "Wood", true)
    line("Eave support", V(s * 6.27, 5.41, 3.27), V(s * 4.19, 7.89, 3.27), 0.39, 0.39, deep)
  end
  b("Batten cap", 0, 7.86, 3.27, 13.74, 0.42, 0.5, wood)
  b("Shingles", 0, 7.54, 0, 15.32, 0.74, 9.49, "963D2D", "Slate", true, A(-0.296, 0, 0))
  b("Stack core", 0, 1.97, -0.57, 10.8, 3.56, 5.29, "5D3B28", "Wood", true)
  for j = 0, 11 do
    local k = math.floor(j / 6)
    local x = -4.61 + (j % 6) * 1.85 + 0.13 * k
    local y = 1.17 + k * 1.73
    local cut = b("Sawn end", x, y, 2.14, 5.18, 1.76, 1.76, j % 2 == 1 and "704326" or wood, "Wood", false, A(0, -math.pi / 2, 0))
    cut.Shape = Enum.PartType.Cylinder
    local ring = b("Heartwood", x, y, 4.76, 0.075, 1.51, 1.51, j % 3 == 0 and "D4A35F" or "CCA270", "Wood", false, A(0, -math.pi / 2, 0))
    ring.Shape = Enum.PartType.Cylinder
  end
end
-- Tiered, faceted firs with uneven crowns. Keep gaps for the lake sightline
-- and for the tower return. Denser groups flank the roof rather than line the road.
do
  local b, line = builder(forest, CFrame.identity)
  local function pine(x, z, h, idx)
    local y = grade(x)
    local angle = idx * 0.72
    local firs =
      { { "205439", "21634B", "368056", "509054" }, { "194E44", "1D6958", "267965", "428E60" }, { "264C38", "3D683F", "518043", "71964B" } }
    local tint = firs[idx % 3 + 1]
    local tilt = V(0.66 * math.cos(angle), 0, 0.66 * math.sin(angle))
    local start = V(x, y, z)
    b("Fir bole", x, y + h * 0.29 - 1.57, z, h * 0.055, h * 0.58 + 3.36, h * 0.055, "664734", "Wood", true, A(0, angle, 0))
    local layers = h >= 21 and 3 or 2
    for j = 1, layers do
      local fraction = (j - 1) / (layers - 1)
      local width = h * (0.35 - 0.14 * fraction)
      local high = h * (0.33 + 0.30 * fraction)
      local base = start + V(0, high, 0) + tilt * fraction
      local apex = base + V(0, h * (0.34 + 0.03 * fraction), 0)
      local rot = A(0, angle + j * 0.23, 0)
      local corners = { V(-1, 0, -1), V(1, 0, -1), V(1, 0, 1), V(-1, 0, 1) }
      for k = 1, 4 do
        local u = base + rot * (corners[k] * width * 0.5)
        local v = base + rot * (corners[k % 4 + 1] * width * 0.5)
        local edge = (v - u).Unit
        local right = (v - apex):Cross(u - apex).Unit
        local up = edge:Cross(right).Unit
        local c = tint[j + (k == 1 and 1 or 0)]
        local size = V(0.11, (apex - (u + v) * 0.5).Magnitude, width * 0.5)
        part(forest, "Faceted fir", CFrame.fromMatrix((apex + u) * 0.5, right, up, edge), size, c, "Grass", false, "WedgePart")
        part(forest, "Faceted fir", CFrame.fromMatrix((apex + v) * 0.5, -right, up, -edge), size, c, "Grass", false, "WedgePart")
      end
      part(forest, "Bough underside", CF(base) * rot, V(width, 0.09, width), tint[j], "Grass", false)
    end
  end
  for i, t in ipairs({
    { 180, 89, 22.5 },
    { 185.86, 82.71, 15.4 },
    { 192.63, 93.28, 27.6 },
    { 181.47, 41.21, 19.43 },
    { 195.03, 40.67, 22.73 },
    { 204, 46.67, 15.24 },
    { 228.95, 93.27, 26.65 },
    { 239.26, 42.14, 28.32 },
    { 245.5, 48.39, 17.74 },
    { 258.25, 42.57, 23.75 },
    { 265.21, 53.08, 28.95 },
    { 264.87, 84.56, 22.51 },
    { 258.91, 95.34, 14.97 },
  }) do
    pine(t[1], t[2], t[3], i)
  end
  for i, t in ipairs({
    { 181.7, 78.86, 9.09 },
    { 197.17, 97.02, 11.95 },
    { 201.44, 38.76, 10.92 },
    { 215.73, 88.78, 13.88 },
    { 224.47, 84.65, 10.66 },
    { 232.36, 42.13, 13.54 },
    { 265.69, 63.35, 13.59 },
    { 265.23, 91.91, 10.96 },
  }) do
    local x, z, h = t[1], t[2], t[3]
    local y = grade(x)
    local leaf = i % 3 == 1 and { "AE6425", "DB9226", "E8A639" } or { "30693A", "55883F", "75A142" }
    local stem = V(x, y + h * 0.60, z)
    b("Birch bark", x, y + h * 0.35 - 1.25, z, 0.76, h * 0.7 + 2.65, 0.72, "C7BA9A", "Wood", true, A(0, i * 0.72, 0))
    for s = -1, 1 do
      local dest = stem + V(s * 2.01, s == 0 and 2.8 or 0.66, math.sin(s + i) * 1.61)
      line("Birch fork", stem - V(0, 2.45, 0), dest, 0.46, 0.41, "8C7156")
      local size = h * 0.39
      part(
        forest,
        "Sunlit crown",
        CF(dest) * A(0.11 * s, i * 0.71 + s * 0.66, 0.23 * s),
        V(size, size * 0.91, size * 0.88),
        leaf[s + 2],
        "Grass",
        false
      )
    end
  end
  for i, t in ipairs({
    { 179, 83, 5 },
    { 189, 96, 7 },
    { 195.5, 83.57, 4.17 },
    { 208, 42, 3.44 },
    { 236, 49, 4.39 },
    { 216, 95, 6.7 },
    { 224, 91, 4.45 },
    { 263, 77, 5.92 },
    { 264, 46, 5.69 },
    { 188, 38, 4.40 },
    { 252, 45, 3.67 },
    { 262, 92, 5.12 },
  }) do
    local x, z, s = t[1], t[2], t[3]
    local y = grade(x)
    b("Glacial erratic", x, y + 0.12, z, s, s * 0.73, s * 0.97, "6B7163", "Slate", true, A(0.19, i * 0.75, 0.22))
    b(
      "Rock shoulder",
      x + s * 0.33,
      y + 0.11,
      z - s * 0.31,
      s * 0.7,
      s * 0.93,
      s * 0.62,
      "808576",
      "Slate",
      true,
      A(0.31, i * 0.75 - 0.82, 0.46)
    )
    b(
      "Moss cap",
      x + s * 0.33,
      y + s * 0.4,
      z - s * 0.31,
      s * 0.52,
      s * 0.19,
      s * 0.62,
      "647A38",
      "Grass",
      false,
      A(0.31, i * 0.75 - 0.82, 0.46)
    )
  end
  -- A handful of stylized alpine poppies at the lane edge, not a uniform scatter.
  for i, t in ipairs({
    { 177.94, 61.93 },
    { 188.67, 78.36 },
    { 191.34, 78.63 },
    { 205.54, 62.42 },
    { 212.47, 84.91 },
    { 218.86, 79.26 },
    { 226.8, 86.25 },
    { 252.73, 52.36 },
    { 254.87, 52.21 },
    { 181.33, 87.81 },
  }) do
    local x, z = t[1], t[2]
    local y = grade(x)
    for s = -1, 1 do
      local a = i * 1.76 + s * 0.87
      local fx, fz = x + s * 0.7, z + math.sin(a) * 0.98
      b("New growth", fx, y + 0.47, fz, 0.68, 1.56, 0.37, "50742F", "Grass", false, A(0.11, a, 0.33 * s), "WedgePart")
      if s ~= 0 then
        b(
          "Poppy",
          fx + s * 0.14,
          y + 1.21,
          fz,
          0.58,
          0.44,
          0.57,
          i % 3 == 0 and "EDB739" or "CC4726",
          "SmoothPlastic",
          false,
          A(0.42, a, 0.15)
        )
      end
    end
  end
end
-- Commit only after successful construction. Keep the two original pieces
-- discoverable in the new branch; no old place, script or asset is overwritten.
assert(count < 1400 and count > 250, "Unexpected component count")
district:SetAttribute("CCLarchGeneration", 1)
district:SetAttribute("CCLarchPortal", "x172.2,z64.3:76.7")
district:SetAttribute("CCLarchParts", count)
district:SetAttribute("CCLarchSolids", solids)
district:SetAttribute("CCLarchRooms", "Marten Lodge, reading room, chart house")
district.Parent = W
for _, p in ipairs({ wall, curb }) do
  p:SetAttribute("CCLarchOldTransparency", p.Transparency)
  p:SetAttribute("CCLarchOldShadow", p.CastShadow)
  p:SetAttribute("CCLarchOldQuery", p.CanQuery)
  p:SetAttribute("CCLarchOldCollision", p.CanCollide)
  p.CanCollide = false
  p.CanQuery = false
  p.CastShadow = false
  p.Transparency = 1
end
return {
  village = district.Name,
  parts = count,
  solid = solids,
  rooms = 3,
  bridge = "211,9,56 to 190,17,56",
  landing = "184,17,56",
  portal = "172.2:64.3..76.7",
}
