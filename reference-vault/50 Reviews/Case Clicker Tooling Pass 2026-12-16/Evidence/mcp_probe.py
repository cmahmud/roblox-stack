import json,os,pathlib,subprocess,select, time
d=pathlib.Path.cwd()
root=pathlib.Path.home()
exe=root/'.local/opt/rbx-headless/0.6.1-dfb54f1/rbx-headless'
launcher=root/'.local/opt/rbx-headless/0.6.1-dfb54f1/mcp-empty'
env={'PATH':'/usr/bin:/bin','HOME':str(d/'empty-home'),'TMPDIR':str(d/'tmp'),'LC_ALL':'C'}
p=subprocess.Popen([str(exe),'mcp','--empty','--timeout','15'],cwd=d,env=env,stdin=subprocess.PIPE,stdout=subprocess.PIPE,stderr=subprocess.PIPE)
n=0
def rpc(method,params=None,notification=False):
 global n
 n+=1
 req={'jsonrpc':'2.0','method':method}
 if not notification:req['id']=n
 if params is not None:req['params']=params
 a=time.perf_counter_ns()
 p.stdin.write((json.dumps(req)+'\n').encode());p.stdin.flush()
 if notification:return
 assert select.select([p.stdout],[],[],15)[0],method
 out=json.loads(p.stdout.readline());assert out.get('id')==n and 'error' not in out,out
 return out['result'],round((time.perf_counter_ns()-a)/1e6,3)
def tool(name,args):
 x,ms=rpc('tools/call',{'name':name,'arguments':args})
 assert not x.get('isError'),x
 return x['structuredContent'],ms
try:
 init,_=rpc('initialize',{'protocolVersion':'2024-11-05','capabilities':{},'clientInfo':{'name':'Case Clicker isolated tooling audit','version':'1'}})
 rpc('notifications/initialized',notification=True)
 listing,_=rpc('tools/list')
 start,_=tool('start_server',{'players':2,'seed':117})
 sid=start['session']
 src="""local r=Instance.new('RemoteFunction');r.Name='FixtureQuote';r.Parent=game:GetService('ReplicatedStorage')
 r.OnServerInvoke=function(p,n)return {id=p.UserId,total=n*7} end;return true"""
 q,_=tool('execute_luau',{'session':sid,'code':src})
 calls=[tool('simulate_action',{'session':sid,'userId':i,'path':'ReplicatedStorage.FixtureQuote','args':[3]}) for i in (1,2)]
 assert [x[0]['value'] for x in calls]==[{'id':1,'total':21},{'id':2,'total':21}],calls
 tool('configure_datastore',{'session':sid,'outage':5,'latencyMs':100})
 code="""local s=game:GetService('DataStoreService'):GetDataStore('ToolingFixture');local ok=pcall(function()s:SetAsync('example',42)end);return ok"""
 out,_=tool('execute_luau',{'session':sid,'code':code})
 assert out['value'] is False,out
 tool('stop_server',{'session':sid})
 remaining,_=tool('list_servers',{})
 assert remaining=={'sessions':[]},remaining
 d.joinpath('evidence','mcp.json').write_text(json.dumps({'tool_count':len(listing['tools']),'protocol':init['protocolVersion'],'quotes':calls,'outage':out,'cleanup':remaining},indent=2))
 print('MCP local handshake, per-client quotes 21/21, simulated outage refused write, stopped all sessions.')
finally:
 p.stdin.close()
 try:assert p.wait(timeout=4)==0
 except subprocess.TimeoutExpired:p.kill();p.wait()
