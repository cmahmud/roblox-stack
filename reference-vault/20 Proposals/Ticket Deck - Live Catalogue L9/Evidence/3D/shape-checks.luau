for kind,count in pairs({R15=282,R6=70}) do
 local function check(extra,pad)
  local r=modelFor("10476359","HatAccessory",kind)
  assert(#r:GetDescendants()==count)
  r.extra=extra;r.pad=pad
  local fit,why=prepareMannequin(r,"10476359","HatAccessory",kind)
  assert(r.PreviewRemovedAnimate and r:FindFirstChild("Animate").Destroyed)
  return fit,why
 end
 local fitted=assert(check())
 local front=kind=="R6" and Vector3.new(0,0,1) or Vector3.new(0,0,-1)
 assert(previewDirection(fitted.front,0):Dot(front)>.98)
 assert(previewDirection(fitted.front,2):Dot(front)<-.98)
 for _,class in ipairs({"LuaSourceContainer","Tool","WrapLayer"}) do
  local fit,why=check(fake(class));assert(not fit and why=="unexpected "..class)
 end
 local fit,why=check(nil,kind=="R15" and 232 or 60)
 assert(not fit and why=="descendant limit")
end
