local checks=0
local function expect(test,why)
    checks+=1
    if not test then error(why or "unexpected",2) end
end
local function eq(got,want,why)
    expect(got==want,(why or "mismatch")..": want "..tostring(want).."; got "..tostring(got))
end
local MAX=9007199254740991
local C=function(hex) return {Lerp=function(self) return self end} end

