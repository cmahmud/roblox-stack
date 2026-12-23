local colors=Instance.new("HumanoidDescription")
tintPreview(colors)
for _,part in ipairs({"Head","Torso","LeftArm","RightArm","LeftLeg","RightLeg"}) do
 assert(colors[part.."Color"]==Color3.fromRGB(163,162,165))
end
colors:Destroy()
local retry
task.spawn=function(cb) retry=cb end
task.wait=function() end
for _,mode in ipairs({"cached","signal","missed"}) do
 local image={Parent=true,IsLoaded=mode=="cached"}
 local status={Parent=true,Visible=true}
 local listener
 function image:GetPropertyChangedSignal(prop)
  assert(prop=="IsLoaded")
  return {Connect=function(_,fn) listener=fn end}
 end
 bindDetail(image,status,"mock")
 assert(status.Visible==(mode~="cached"))
 image.IsLoaded=true
 if mode=="signal" then listener() elseif mode=="missed" then retry() end
 assert(not status.Visible)
end
