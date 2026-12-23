-- Build 03 Larch Rise: static Edit-only route proof. Use after terrain and portal edits.
local W = workspace
assert(W:GetAttribute("CCWorldBuild") == 3 and W:FindFirstChild("CCWorld03Larch") and not game:GetService("RunService"):IsRunning())
local V = Vector3.new
local rp = RaycastParams.new()
rp.RespectCanCollide = true
local bad, examples, tests, headroom = 0, {}, 0, 100
local function issue(kind, n, p, hit)
  bad = bad + 1
  if #examples < 8 then
    table.insert(
      examples,
      { issue = kind, path = n, xyz = { p.X, p.Y, p.Z }, part = hit and hit.Instance.Name or "none", y = hit and hit.Position.Y }
    )
  end
end
local function test(n, a, b)
  local dir = b - a
  local side = dir.Unit:Cross(Vector3.yAxis).Unit
  local num = math.ceil(dir.Magnitude / 0.5)
  for j = 0, num do
    local c = a:Lerp(b, j / num)
    for _, s in ipairs({ -1.12, 0, 1.12 }) do
      local p = c + s * side
      local f = W:Raycast(p + V(0, 1.08, 0), V(0, -2.58, 0), rp)
      tests = tests + 1
      if not f or f.Material == Enum.Material.Water or math.abs(f.Position.Y - p.Y) > 0.42 or f.Normal.Y < 0.84 then
        issue("floor", n, p, f)
      else
        local r = W:Raycast(f.Position + V(0, 0.22, 0), V(0, 18.2, 0), rp)
        if r then
          local h = r.Position.Y - f.Position.Y
          headroom = math.min(headroom, h)
          if h < 6.8 then
            issue("headroom", n, p, r)
          end
        end
        for _, u in ipairs({ 1.04, 3.3, 5.89 }) do
          local hit = W:Raycast(f.Position + V(0, u, 0) - dir.Unit * 0.3, dir.Unit * 0.62, rp)
          if hit then
            issue("obstruction", n, p, hit)
          end
        end
      end
    end
  end
end
test("gallery", V(167.6, 2.8, 70.5), V(177, 2.8, 70.5))
test("rising lane", V(177, 2.8, 70.5), V(212, 9, 70.5))
test("lodge and hearth", V(212, 9, 70.5), V(249.5, 9, 70.5))
test("south annex", V(245.3, 9, 70.5), V(245.3, 9, 92.2))
test("chart house", V(220.5, 9, 70.5), V(220.5, 9, 45.6))
test("trestle entry", V(220.5, 9, 56), V(211, 9, 56))
test("trestle incline", V(211, 9, 56), V(190, 17, 56))
test("lookout", V(190, 17, 56), V(181.5, 17, 56))
local shelters = {}
for _, p in ipairs({ V(241, 15, 70.5), V(245.3, 15, 88.6), V(221, 15, 46), V(183, 23, 56) }) do
  local hit = W:Raycast(p, V(0, 32, 0), rp)
  if not hit or hit.Instance.Transparency >= 0.92 then
    issue("weather cover", "shelter", p, hit)
  end
  table.insert(shelters, hit and hit.Instance.Name or "none")
end
local parts, colliders, unsupported = 0, 0, 0
for _, o in ipairs(W.CCWorld03Larch:GetDescendants()) do
  if o:IsA("BasePart") then
    parts = parts + 1
    if o.CanCollide then
      colliders = colliders + 1
    end
    if not o.Anchored or o:IsA("MeshPart") then
      unsupported = unsupported + 1
    end
  elseif o:IsA("LuaSourceContainer") then
    unsupported = unsupported + 1
  end
end
return {
  failed = bad,
  examples = examples,
  tests = tests,
  parts = parts,
  colliders = colliders,
  unsupported = unsupported,
  shelters = shelters,
  minimumHeadroom = headroom,
}
