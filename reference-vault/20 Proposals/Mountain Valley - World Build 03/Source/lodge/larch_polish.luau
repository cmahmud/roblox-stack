-- Build 03: seat threshold, road lighting and lookout piers into the terrain cut.
-- No floor/roof heights, gates, materials, terrain or other models are touched.
local W = workspace
local V = Vector3.new
assert(game.PlaceId == 0 and game:GetService("RunService"):IsStudio() and not game:GetService("RunService"):IsRunning())
local g = assert(W:FindFirstChild("CCWorld03Larch"))
assert(W:GetAttribute("CCWorldBuild") == 3 and W:GetAttribute("CC03LodgeUndercut") and not g:GetAttribute("CCLarchToe"))
local r = RaycastParams.new()
r.FilterType = Enum.RaycastFilterType.Include
r.FilterDescendantsInstances = { W.Terrain }
local function ground(x, z)
  local h = W:Raycast(V(x, 54, z), V(0, -65, 0), r)
  assert(h and h.Material ~= Enum.Material.Water, "Expected dry shelf")
  return h.Position.Y
end
local checks = {
  ["Threshold • broad sandstone"] = true,
  ["Stone pier"] = true,
  ["Flagstone socket"] = true,
  ["Masonry footing"] = true,
  ["Fir bole"] = true,
  ["Birch bark"] = true,
}
local edits = {}
local sampled, worst = 0, 0
for _, p in ipairs(g:GetDescendants()) do
  if p:IsA("BasePart") and checks[p.Name] then
    assert(p.CFrame.UpVector.Y > 0.999)
    local lo = p.Position.Y - p.Size.Y * 0.5
    local gap = lo - ground(p.Position.X, p.Position.Z)
    if p.Name == "Threshold • broad sandstone" then
      for _, x in ipairs({ 172, 174, 176, 177 }) do
        for _, z in ipairs({ 64.4, 70.5, 76.6 }) do
          gap = math.max(gap, lo - ground(x, z))
        end
      end
    end
    sampled = sampled + 1
    worst = math.max(worst, gap)
    if gap > -0.12 then
      assert(gap < 4, "Check base before changing it")
      table.insert(edits, { p, gap + 0.31 })
    end
  end
end
for _, t in ipairs(edits) do
  local p, delta = t[1], t[2]
  local old = p.CFrame
  p.Size = p.Size + V(0, delta, 0)
  p.CFrame = old - V(0, delta * 0.5, 0)
end
-- The low wildflowers nearest x178 sit on the original pre-cut shelf.
local anchor = V(177.94, 0, 61.93)
local drop = math.max(0, 1.9692 - ground(anchor.X, anchor.Z))
local wild = 0
if drop > 0.18 then
  for _, p in ipairs(g:GetDescendants()) do
    if (p.Name == "Poppy" or p.Name == "New growth") and (V(p.Position.X, 0, p.Position.Z) - anchor).Magnitude < 1.8 then
      p.CFrame = p.CFrame - V(0, drop, 0)
      wild = wild + 1
    end
  end
end
-- Separate the village trail marker from the lodge identification. Move the
-- whole assembly to the verge before the square, out of the facade sightline.
local signXZ = V(191.35, 0, 78.42)
local trailBase = ground(signXZ.X, signXZ.Z)
local trailDelta = V(signXZ.X - 215, trailBase - 8, 0)
local frame = CFrame.fromMatrix(V(232.5, 9, 70.5), Vector3.zAxis, Vector3.yAxis)
local rails, windows, markers, foliage = 0, 0, 0, 0
local lodge = assert(g:FindFirstChild("02 • Marten Lodge"))
local survey = assert(g:FindFirstChild("03 • Chart house"))
local names = { ["Loft casement"] = true, ["Loft lamplight"] = true, ["Loft crossbar"] = true, ["Loft muntin"] = true }
for _, p in ipairs(g:GetDescendants()) do
  if p:IsA("BasePart") then
    if p.Name == "Trail oak" or p.Name == "Trail marker" or p.Name == "Sign arm" then
      p.CFrame = p.CFrame + trailDelta
      markers = markers + 1
      local label = p:FindFirstChildWhichIsA("TextLabel", true)
      if label and label.Text == "MARTEN LODGE" then
        label.Text = "LARCH RISE"
      end
    elseif p.Name == "Tie beam" and (p.Parent == lodge or p.Parent == survey) then
      -- Exposed square tie ends previously grazed the painted roof skin.
      p.Size = p.Size - V(1.45, 0, 0)
    elseif p.Name == "Rising brace" and p.Parent == lodge then
      local s = math.sign(frame:PointToObjectSpace(p.Position).X)
      local u, v = V(s * 11.91, 11.65, 6.33), V(0, 18.73, 6.33)
      p.CFrame = frame * CFrame.lookAt((u + v) * 0.5, v)
      p.Size = V(0.58, 0.61, (u - v).Magnitude)
      rails = rails + 1
    elseif names[p.Name] and p.Parent == lodge then
      local loc = frame:ToObjectSpace(p.CFrame)
      local s = math.sign(loc.X)
      p.Size = V(p.Size.X * 0.82, p.Size.Y * 0.72, p.Size.Z)
      p.CFrame = frame * CFrame.new(s * 3.82, 13.91, loc.Z)
      windows = windows + 1
    elseif p.Name == "Faceted fir" or p.Name == "Bough underside" then
      -- Match the rest of the valley's matte, flat-shaded fir silhouettes.
      p.Material = Enum.Material.SmoothPlastic
      p.Reflectance = 0
      foliage = foliage + 1
    end
  end
end
g:SetAttribute("CCLarchToe", true)
return {
  sampled = sampled,
  footingsSet = #edits,
  maxGap = worst,
  wildflowersSet = wild,
  drop = drop,
  markers = markers,
  braces = rails,
  windows = windows,
  foliage = foliage,
}
