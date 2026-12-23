local folder=Instance.new("Folder",game:GetService("SoundService"));folder.Name="Wildlight short audio check"
local links={fireplace="rbxassetid://9112780462",creak="rbxassetid://9120835880",bird="rbxassetid://9114345047",fall="rbxassetid://9120549564",wind="rbxasset://sounds/action_falling.ogg"}
local r={}
for k,id in pairs(links) do
 local s=Instance.new("Sound");s.Name=k;s.SoundId=id;s.Volume=0;s.Looped=true;s.Parent=folder;s:Play()
end
local untilTime=os.clock()+6.2
repeat
 local count=0
 for _,s in ipairs(folder:GetChildren()) do if s.IsLoaded and s.TimeLength>.1 then count+=1 end end
 if count==5 then break end
 task.wait(.19)
until os.clock()>untilTime
for _,s in ipairs(folder:GetChildren()) do
 r[s.Name]={id=s.SoundId,loaded=s.IsLoaded,length=s.TimeLength,playing=s.Playing,start=s.TimePosition}
end
task.wait(.42)
for _,s in ipairs(folder:GetChildren()) do r[s.Name].position=s.TimePosition;r[s.Name].advanced=s.TimePosition>r[s.Name].start+.02 end
folder:Destroy()
return r
