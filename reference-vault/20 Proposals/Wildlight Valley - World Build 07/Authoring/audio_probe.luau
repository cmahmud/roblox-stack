local ok,w=pcall(Instance.new,"AudioStreamWriter")
if not ok then return {supported=false,reason=tostring(w)} end
local accepted,r=pcall(function() return {rate=w.SampleRate,fmt=tostring(w.SampleFormat),layout=tostring(w.Layout),space=w:Space()} end)
w:Destroy()
return {supported=accepted,details=accepted and r or tostring(r)}
