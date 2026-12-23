local function tintPreview(desc)
 local gray=Color3.fromRGB(163,162,165)
 desc.HeadColor=gray;desc.TorsoColor=gray
 desc.LeftArmColor=gray;desc.RightArmColor=gray
 desc.LeftLegColor=gray;desc.RightLegColor=gray
end
local function previewDirection(front,turn)
 return (CFrame.Angles(0,turn*math.pi/2,0):VectorToWorldSpace(front)+Vector3.new(0,.09,0)).Unit
end
local function bindDetail(image,status,uri)
 local function sync()
  if not image.Parent or not status.Parent then return end
  status.Visible=not image.IsLoaded
 end
 image:GetPropertyChangedSignal("IsLoaded"):Connect(sync)
 image.Image=uri
 sync()
 if status.Visible then
  task.spawn(function()
   for _=1,48 do
    task.wait(.25)
    if not image.Parent or not status.Parent then return end
    sync()
    if not status.Visible then return end
   end
  end)
 end
end
