local Art={}
local image,content,observer
local state,readback="Not loaded","None"
local bound={}
local function report()
 if observer then
  local count=0
  for _ in pairs(bound) do count+=1 end
  observer:SetAttribute("UpgradeArtBound",count)
  observer:SetAttribute("UpgradeArtState",state)
  observer:SetAttribute("UpgradeArtReadback",readback)
 end
end
function Art.observe(sf) observer=sf;report() end
function Art.mount(host,id,z)
 local r=rects[id]
 if not r then return nil end
 if state=="Not loaded" then
  local ok,value=pcall(function()
   local e=game:GetService("EncodingService")
   local raw=e:DecompressBuffer(e:Base64Decode(buffer.fromstring(encoded)),Enum.CompressionAlgorithm.Zstd)
   assert(buffer.len(raw)==W*H*4)
   local s=Vector2.new(W,H)
   image=assert(game:GetService("AssetService"):CreateEditableImage({Size=s}))
   image:WritePixelsBuffer(Vector2.zero,s,raw)
   local got,exact=pcall(function() return buffer.tostring(image:ReadPixelsBuffer(Vector2.zero,s))==buffer.tostring(raw) end)
   readback=got and (exact and "Exact" or "Mismatch") or "Unavailable"
   assert(readback~="Mismatch","U1 artwork integrity")
   return Content.fromObject(image)
  end)
  if ok then state="Ready";content=value
  else state="Unavailable";if image then image:Destroy();image=nil end;warn("[U1] Local artwork unavailable: ",value) end
  report()
 end
 if content then
  local v=Instance.new("ImageLabel")
  v.Name="UpgradeArtwork_"..id;v.Size=UDim2.fromScale(1,1)
  v.BackgroundTransparency=1;v.ScaleType=Enum.ScaleType.Fit;v.ZIndex=z or 4
  v.ImageRectOffset=Vector2.new(r[1],r[2]);v.ImageRectSize=Vector2.new(r[3],r[4])
  v.ImageContent=content
  v.Parent=host
  bound[id]=true
  report()
  return v
 end
 return nil
end
return table.freeze(Art)
