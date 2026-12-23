"""Offline RC5 fixes. Only script CDATA and SoundService's listener token change."""
from pathlib import Path
import difflib, sys
import build_rc5_v21 as base

root=Path(base.ROOT)
backup=root/'Backups/Final v2.1 - verified before RC5 fixes.rbxlx'
place=Path(base.CANONICAL_PATH)
expected='d011fef7524501bfcfe3fd518f4b371e11f57bfd00faf40da2074e9edff88bce'
assert base.sha256_file(backup)==expected

def one(s,a,b):
    assert s.count(a)==1,(a,s.count(a))
    return s.replace(a,b)

def bootstrap(s):
    return one(s,'passPerks = PassPerksService.new({','''passPerks = PassPerksService.new({
	getRadioCharacter = function(uid)
		local player = Players:GetPlayerByUserId(uid)
		return player and player.Parent == Players and player.Character or nil
	end,''')

def perks(s):
    s=one(s,'		_radios = {},','''		_getRadioCharacter = d.getRadioCharacter,
		_radioRequests = {},
		_radios = {},''')
    s=one(s,'	self._lastTagAt[userId] = now\n','')
    s=one(s,'	local okFilter, filtered = self:_filterBroadcast(cleanText','	self._lastTagAt[userId] = now\n	local okFilter, filtered = self:_filterBroadcast(cleanText')
    s=one(s,"Couldn't verify your tag right now. Try again later.","Couldn't verify your tag. Your old tag is unchanged. Try again in 60 seconds.")
    for marker in ['if action == "stop" then','function PassPerksService:clearRadio(userId)','function PassPerksService:clearPlayer(userId)']:
        s=one(s,marker,marker+'\n'+('		' if marker.startswith('if') else '	')+'self._radioRequests[userId] = nil')
    s=one(s,'	local okInfo, info = pcall(function()', '''	local character
	if self._getRadioCharacter then
		character = self._getRadioCharacter(userId)
		if not character then return false, "INVALID_PAYLOAD", nil, "Radio unavailable." end
	end
	local request = {}
	self._radioRequests[userId] = request
	local okInfo, info = pcall(function()''')
    s=one(s,'	if not okInfo or type(info)', '''	if self._radioRequests[userId] ~= request then
		return false, "INVALID_PAYLOAD", nil, "Radio request expired."
	end
	self._radioRequests[userId] = nil
	if (self._getRadioCharacter and self._getRadioCharacter(userId) ~= character)
		or not self._EntitlementService:hasRadio(userId) then
		return false, "INVALID_PAYLOAD", nil, "Radio request expired."
	end
	if not okInfo or type(info)''')
    return one(s,'audioPlayer.Volume = 1','audioPlayer.Volume = 0 -- Each listener applies their own gain on mount.')

def client(s):
    s=one(s,'"HarborGuide"','lp.Name')
    a=s.index(' if trimmed=="" or #trimmed>20')
    b=s.index(' if type(hex)',a)
    s=s[:a]+''' local clean=trimmed
 local count=utf8.len(clean)
 if not count or count<1 or count>20 then return false,"Use 1–20 characters." end
 if clean:find("[%c]") then return false,"Tag contains invalid characters." end
'''+s[b:]
    a=s.index('            local muteW=',s.index('action(p,"RadioStop"'))
    b=s.index('            return yy+hit+2',a)
    s=s[:a]+'''            action(p,"PreviewCancel","Back",x,yy,stageW,hit,shell,back)
'''+s[b:]
    s=one(s,'section("Other players’ radios","Player radios are not available yet.")','''slider("radiosVolume","Radios volume","Adjust radio playback on this device.",0,100,1)
            toggle("muteOtherRadios","Mute other players' radios","Your own radio stays audible.",false,true)''')
    s=one(s,'                apply(key,not s[key])','''                if key=="muteOtherRadios" then
                    muteOtherRadios=not muteOtherRadios
                    if applyRadioAudioGain then applyRadioAudioGain() end
                    refresh()
                    return
                end
                apply(key,not s[key])''')
    s=one(s,'                local v=s[key]==true\n                local locked','''                local v=s[key]==true
                if key=="muteOtherRadios" then v=muteOtherRadios end
                local locked''')
    a=s.index('    local function watch(o)',s.index('function Effects.mount(owner)'))
    b=s.index('        if o:IsA("Sound")',a)
    s=s[:a]+'''    local function setRadioGain(o)
        local uid=o:GetAttribute("CC_RadioOwnerUserId")
        if uid==nil then return end
        o.Volume=(uid~=lp.UserId and muteOtherRadios) and 0 or groups.radios.Volume
    end
    local function watch(o)
        if not live or not o.Parent then return end
        if o:IsA("AudioPlayer") then
            setRadioGain(o)
            return
        end
'''+s[b:]
    a=s.index('    applyRadioAudioGain=function(gain)')
    b=s.index('    function api.apply',a)
    s=s[:a]+'''    applyRadioAudioGain=function()
        for _,o in ipairs(workspaceRef:GetDescendants()) do
            if o:IsA("AudioPlayer") then setRadioGain(o) end
        end
    end
'''+s[b:]
    return one(s,'applyRadioAudioGain(groups.radios.Volume)','applyRadioAudioGain()')

def lint(xml):
    base.run_lints(xml)
    assert base.ET.fromstring(xml).find('.//Item[@class="SoundService"]/Properties/token[@name="DefaultListenerLocation"]').text=='2'

if '--lint-only' in sys.argv:
    lint(place.read_text())
    print('PASS lints')
    sys.exit()
xml=backup.read_text()
diff=[]
for name,fn in [('Bootstrap',bootstrap),('PassPerksService',perks),('TicketDeckV4',client)]:
    xml,old,new=base.replace_script_cdata(xml,name,fn,name)
    diff.extend(difflib.unified_diff(old.splitlines(True),new.splitlines(True),'a/'+name,'b/'+name))
token='<token name="DefaultListenerLocation">0</token>'
xml=one(xml,token,token.replace('0','2'))
diff.extend(difflib.unified_diff([token+'\n'],[token.replace('0','2')+'\n'],'a/SoundService','b/SoundService'))
lint(xml)
assert place.read_bytes() in (backup.read_bytes(),xml.encode())
tmp=place.with_suffix('.tmp')
tmp.write_text(xml)
tmp.replace(place)
(root/'Evidence/v2.1-to-v2.1.1-RC5 fixes.diff').write_text(''.join(diff))
print(base.extract_sources(place,base.PLACE_SOURCES_PATH))
sha=base.sha256_file(place)
log=Path(base.SHA_LOG_PATH)
if sha not in log.read_text():
    with log.open('a') as f: f.write(f'{sha}  Studio Test Build/Case Clicker - Final.rbxlx (v2.1.1 RC5 fixes)\n')
print(sha)
