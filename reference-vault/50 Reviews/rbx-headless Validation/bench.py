from pathlib import Path
import json,subprocess,time,statistics,sys,select,os
d=Path(__file__).resolve().parent
binfile=Path.home()/'.local/bin/rbx-headless'
state=binfile.resolve().parent/'state'; keep=dict(HOME=str(state/'home'),TMPDIR=str(state/'tmp'),PATH='/usr/bin:/bin:/opt/homebrew/bin')
code=(d/'Paired fixture.luau').read_text()
def wrapped(x):
 return 'local r=(function()\n'+x+'\nend)();return r'
def cli(*a):
 return subprocess.run([str(binfile),*a],cwd=d,env=keep,text=True,capture_output=True,timeout=90)
def summarize(a):
 return {'samples_ms':[round(x,3) for x in a],'median_ms':round(statistics.median(a),3),'range_ms':[round(min(a),3),round(max(a),3)]}
class Peer:
 def __init__(self,argv,env=None):
  self.p=subprocess.Popen(argv,env=env,stdin=subprocess.PIPE,stdout=subprocess.PIPE,stderr=subprocess.DEVNULL,bufsize=0,cwd=d)
  self.i=0
  self.b=b''
 def ask(self,method,params,no=False):
  self.i+=1
  q={'jsonrpc':'2.0','method':method,'params':params}
  if not no:q['id']=self.i
  self.p.stdin.write((json.dumps(q)+'\n').encode())
  if no:return
  end=time.monotonic()+25
  while time.monotonic()<end:
   if b'\n' not in self.b:
    if not select.select([self.p.stdout],[],[],max(0,end-time.monotonic()))[0]:break
    chunk=os.read(self.p.stdout.fileno(),65536)
    if not chunk:raise RuntimeError('MCP process ended')
    self.b+=chunk
    continue
   line,self.b=self.b.split(b'\n',1)
   q=json.loads(line)
   if q.get('id')!=self.i:continue
   if 'error' in q:raise RuntimeError(q)
   ans=q['result']
   if ans.get('isError'):raise RuntimeError(ans)
   return ans
  raise RuntimeError('MCP response timed out')
 def init(self):
  init=self.ask('initialize',{'protocolVersion':'2024-11-05','capabilities':{},'clientInfo':{'name':'Local Roblox tool qualification','version':'1.0'}})
  self.ask('notifications/initialized',{},True)
  return init
 def tool(self,name,args):
  return self.ask('tools/call',{'name':name,'arguments':args})
 def close(self):
  self.p.stdin.close()
  try:self.p.wait(5)
  except subprocess.TimeoutExpired:self.p.terminate();self.p.wait(5)
def unpack(x):
 a=x.get('structuredContent')
 if a is not None:return a
 return json.loads(x['content'][0]['text'])
def studio():
 a=Peer(['/Applications/RobloxStudio.app/Contents/MacOS/StudioMCP','--stdio'])
 try:
  a.init()
  studios=unpack(a.tool('list_roblox_studios',{}))['studios']
  ds=[x for x in studios if x.get('mode')=='Edit' and not x.get('persistedToCloud') and 'Build 11' in (x.get('file') or '')]
  if len(studios)!=1 or len(ds)!=1:
   return {'unavailable':'One local Build 11 Studio session in Edit mode was not available','connected_count':len(studios)}
  body='assert(game.PlaceId==0 and game.GameId==0); local t=os.clock(); local r=(function()\n'+code+'\nend)();r.inner_ms=(os.clock()-t)*1000;return r'
  a_studio=[]; inside=[]; result=None
  for i in range(8):
   begin=time.perf_counter()
   result=unpack(a.tool('execute_luau',{'code':body,'datamodel_type':'Edit','studio_id':ds[0]['id']}))
   elapsed=(time.perf_counter()-begin)*1000
   inner=result.pop('inner_ms')
   if i:a_studio.append(elapsed);inside.append(inner)
  return {'warm_mcp_wall':summarize(a_studio),'native_luau_body':summarize(inside),'signature':result}
 finally:a.close()
def headless():
 a=Peer([str(binfile),'mcp','--empty','--timeout','15','--heap-mib','128'],env=keep)
 try:
  init=a.init()
  tools=a.ask('tools/list',{})
  made=unpack(a.tool('start_server',{'players':2,'seed':73}))
  sid=made.get('session') or made.get('id') or made.get('value',{}).get('session')
  if not sid:raise RuntimeError(made)
  samples=[]; signature=None
  for i in range(8):
   begin=time.perf_counter()
   response=unpack(a.tool('execute_luau',{'session':sid,'code':code}))
   elapsed=(time.perf_counter()-begin)*1000
   val=response.get('value')
   assert val and val.get('sum')==320000,response
   signature=val
   if i:samples.append(elapsed)
  a.tool('stop_server',{'session':sid}); left=unpack(a.tool('list_servers',{}))
  cold=[]; cli_json=None
  testpath=d/'paired-wrapper.test.luau'
  testpath.write_text('local r=(function()\n'+code+'\nend)();print("PAIRED",r.sum,r.weighted,r.applied,r.repeated,r.rejected)')
  for i in range(8):
   begin=time.perf_counter()
   p=cli('--empty','--jobs','1','--heap-mib','128','--timeout','15','--json',str(testpath))
   elapsed=(time.perf_counter()-begin)*1000
   assert p.returncode==0,p.stdout+p.stderr
   cli_json=json.loads(p.stdout)
   assert 'PAIRED' in p.stdout,cli_json
   if i:cold.append(elapsed)
  return {'warm_mcp_wall':summarize(samples),'fresh_cli_wall':summarize(cold),'signature':signature,'mcp_tools':len(tools.get('tools',[])),'mcp_after_stop':left,'protocol':init.get('protocolVersion'),'fresh_cli_last':cli_json}
 finally:a.close()
mode=sys.argv[1]
try:r=studio() if mode=='studio' else headless()
except Exception as err:r={'error':str(err)}
print(json.dumps(r,indent=2),flush=True)
