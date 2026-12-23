"""Leaderboard v2.3.1 post-durable-save retry transform; pure source-map adapter."""
from pathlib import Path
RANKS = "ServerScriptService/Services/GlobalRankService"
PDS = "ServerScriptService/Services/PlayerDataService"
BOOT = "ServerScriptService/Services/Bootstrap"

def once(src,a,b):
    assert src.count(a)==1,repr(a)
    return src.replace(a,b,1)

def span(s,p,e,text):
    i=s.index(p)
    j=s.index(e,i)
    return s[:i]+text+s[j:]

def apply(sources):
    """Return updated dict of {source_path: exact_luau_text}; no filesystem writes."""
    s=dict(sources)
    t=s[RANKS]; home=Path(__file__).resolve().parent
    t=once(t,'local PREFIX = "CC_FinalRank_v1_"','local PREFIX = "CC_FinalRank_v1_"\nlocal MAX_OUTBOX = 4096')
    t=once(t,'\tlocal localProfiles={}', '\tlocal localProfiles={}\n\tlocal outbox,sentFor={},{}\n\tlocal queuedCount=0\n\tlocal function forget(uid)\n\t\tif outbox[uid] then outbox[uid]=nil;queuedCount-=1 end\n\tend')
    t=once(t,'\tlocal dss = nil\n\tif cloud then dss=game:GetService("DataStoreService") end', '''
	local dss,profileStore,readOptions,publishLeases
	if cloud then
		dss=game:GetService("DataStoreService")
		profileStore=dss:GetDataStore(ctx.dataStoreName)
		publishLeases=game:GetService("MemoryStoreService"):GetHashMap("CC_FinalRank_projection_leases_v1")
		readOptions=Instance.new("DataStoreGetOptions")
		readOptions.UseCache=false
	end'''.lstrip('\n'))
    mid=(home/'rank_retry_mid.luau.txt').read_text()
    t=span(t,'\tlocal function allowed(', '\tlocal function names(', mid.replace('outbox[uid]=nil','forget(uid)'))
    t=once(t,'\t\tserviceWrites()\n','')
    end=(home/'rank_retry_end.luau.txt').read_text()
    end=end[end.index('\tlocal function enqueue('):]
    t=t[:t.index('\treturn function(uid,p)')]+end
    s[RANKS]=t

    t=s[BOOT]
    t=once(t,'if workspace and workspace:FindFirstChild("CCWorld04EastHall") then\n\tlocal ok, callback',
           'local rankService\nif workspace and workspace:FindFirstChild("CCWorld04EastHall") then\n\tlocal ok, callback')
    t=once(t,'\t\t\trep=ReplicatedStorage, players=Players,isStudio=isStudio,\n\t\t\tgetProfile=', 
           '\t\t\trep=ReplicatedStorage, players=Players,isStudio=isStudio,\n\t\t\tdataStoreName=dataStoreName, catalogue=registry.byId,\n\t\t\tgetProfile=')
    t=once(t,'\tif ok then playerData.beforeRankRelease=callback else warn("[Case Clicker] rankings unavailable:",callback) end',
           '\tif ok then\n\t\trankService=callback\n\t\tplayerData.afterRankCommit=callback.committed\n\telse warn("[Case Clicker] rankings unavailable:",callback) end')
    t=once(t,'\t\tr6Spawner:shutdown()\n\t\tplayerData:flushAllAsync({','\t\tlocal closeStarted=os.clock()\n\t\tr6Spawner:shutdown()\n\t\tplayerData:flushAllAsync({')
    t=once(t,'\t\t\ttimeoutSec = isStudio and PlayerDataService.STUDIO_BIND_TO_CLOSE_TIMEOUT or PlayerDataService.BIND_TO_CLOSE_TIMEOUT,\n\t\t})',
           '\t\t\ttimeoutSec = isStudio and PlayerDataService.STUDIO_BIND_TO_CLOSE_TIMEOUT or PlayerDataService.BIND_TO_CLOSE_TIMEOUT,\n\t\t})\n\t\tif rankService and not isStudio then rankService.awaitShutdown(math.min(4,29-(os.clock()-closeStarted))) end')
    s[BOOT]=t

    t=s[PDS]
    t=span(t,'\t-- Both departure and shutdown reach this point before the durable save releases the lock.\n', '\tlocal leaseExpiring', '')
    i=t.index('function PlayerDataService:saveAsync(')
    j=t.index('function PlayerDataService:unloadAndSaveAsync(',i)
    a=t[i:j]
    a=once(a,'\t\tlocal ok, res = pcall(function()', '\t\tlocal ok, res, keyInfo = pcall(function()')
    a=once(a, '\t\t\tself:log("info", "save_ok", saveFields)\n\t\t\treturn true, "OK"',
           '''
			self:log("info", "save_ok", saveFields)
			self:_queueCommittedRank(userId, key, nextSeq, keyInfo, profile, releaseLock, adapter)
			return true, "OK"'''.lstrip('\n'))
    t=t[:i]+a+t[j:]
    i=t.index('\tlocal loadedRecord')
    # A load that successfully acquires a durable lock also reconciles previously deferred scores.
    j=t.index('\nfunction PlayerDataService:get(userId)',i)
    a=t[i:j]
    a=once(a,'\tlocal loadedRecord = nil', '\tlocal loadedRecord, loadedRankInfo')
    a=once(a,'\t\tlocal ok, result = pcall(function()', '\t\tlocal ok, result, resultInfo = pcall(function()')
    a=once(a,'\t\t\tloadedRecord = result\n', '\t\t\tloadedRecord = result\n\t\t\tloadedRankInfo = resultInfo\n')
    a=once(a,'\tself:_setActiveProfile(userId, profile)\n',
           '\tself:_setActiveProfile(userId, profile)\n\tself:_queueCommittedRank(userId, key, profile.saveSeq, loadedRankInfo, profile, false, adapter)\n')
    t=t[:i]+a+t[j:]
    hook='''
function PlayerDataService:_queueCommittedRank(uid, key, seq, keyInfo, profile, released, adapter)
	if not self.afterRankCommit or self._isStudio or uid<=0 or not adapter or adapter.isMemory or not keyInfo then return end
	local ok, err=pcall(self.afterRankCommit,uid,key,seq,keyInfo,profile,released)
	if not ok then self:log("warn","rank_commit_deferred",{reason=err}) end
end

'''
    i=t.index('function PlayerDataService:saveAsync(')
    s[PDS]=t[:i]+hook.lstrip('\n')+t[i:]
    return s

