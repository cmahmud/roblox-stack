import hashlib, json, os, pathlib, random, subprocess, sys
root=pathlib.Path('/tmp/caseclicker-rebirth-r1/model')
model=(root/'RebirthModel.luau').read_text()
safe=(1<<53)-1
den=10**9
r=random.Random(170933)
lines=["local M=(function()\n"+model+"\nend)()","local checks=0","local function eq(a,b,k) assert(a==b, tostring(k)..' actual='..tostring(a)..', expected='..tostring(b)); checks+=1 end"]
def encode(n,*,ins=False):
    if isinstance(n,str): return json.dumps(n)
    if isinstance(n,bool): return str(n).lower()
    if n>safe or (ins and r.randrange(3)==0): return '"'+str(n)+'"'
    return str(n)
def encs(vals,ins=False): return ",".join(encode(v,ins=ins) for v in vals)
fields=['wealth','eligible','shortfall','projectedWhole','projectedFraction','nextWhole','nextFraction','earnedWhole']
lines+=["local function quote(c,r,t,f,"+",".join('a'+str(i) for i in range(8))+") local q,e=M.quote(c,r,t,f); assert(q,e)"]
for i,f in enumerate(fields): lines.append(f'eq(q.{f},a{i},"{f}")')
lines+=['eq(q.progress,q.eligible and 1 or q.wealth/1000000000,"progress") end','local function pair(x,y,plus,times) eq(M.checkedSum(x,y),plus,"sum"); eq(M.checkedProduct(x,y),times,"product") end','local function spend(x,f,p,left) local z,e=M.spendTix(x,f,p); if left==nil then eq(z,nil,"reject insufficient"); assert(e) else assert(z,e); eq(z.whole,left,"whole after spend"); eq(z.fraction,f,"fraction after spend") end end']
def quote(c,r_,t,f):
    w=c+r_; q,v=divmod(w,den); eligible=w>=den
    g=q+(f+v)//den if eligible else 0; nf=(f+v)%den if eligible else f
    vals=[w,eligible,max(0,den-w),q,v,t+g,nf,g]
    lines.append('quote('+encs([c,r_,t,f],True)+','+encs(vals)+')')
def pair(x,y):
    lines.append('pair('+encs([x,y],True)+','+encs([x+y,x*y])+')')
def spend(x,f,p):
    lines.append('spend('+encs([x],True)+','+str(f)+','+encs([p],True)+','+(encode(x-p) if x>=p else 'nil')+')')
def exact(t,v):
    expect=str(t)+(('.'+str(v).rjust(9,'0').rstrip('0')) if v else '')
    lines.append('eq(M.exactTix('+encs([t,v],True)+'),'+json.dumps(expect)+',"exactTix")')
for c,a,t,f in [(0,0,0,0),(999999999,0,99999,999999999),(999999999,1,0,0),(0,1500000000,0,0),(0,1500000000,1,500000000),(den,1,0,999999999),(den,999999999,safe,1),(1,den,safe-1,0),(10**99+123,10**122-5,10**500+12,999999888)]:
    quote(c,a,t,f)
for n in [0,1,10,9999,10**9-1,10**9,10**9+1,safe-2,safe-1,safe,safe+1,10**18-1,10**24,10**30,10**255-1]:
    for m in [0,1,42,10**9,10**16-1,n]:
        pair(n,m); spend(n,999999999,m); exact(n,9876000); quote(n,m,n,999999999)
for _ in range(320):
    n=r.randrange(10**r.randrange(0,130)); m=r.randrange(10**r.randrange(0,128)); t=r.randrange(10**r.randrange(0,120)); f=r.randrange(den)
    quote(n,m,t,f); pair(n,m); spend(n,f,m); exact(t,f)
lines+=['for _,bad in ipairs({0/0,math.huge,-1,1.2,9007199254740992,true,{}, "", "1.2","1e21","+2","-1"," 9", "100 "}) do',
    'eq(M.quote(bad,0,0,0),nil,"invalid wealth"); eq(M.quote(0,bad,0,0),nil,"invalid RAP"); eq(M.quote(0,0,bad,0),nil,"invalid whole wallet"); eq(M.quote(0,0,0,bad),nil,"invalid fraction"); eq(M.checkedProduct(1,bad),nil,"invalid factor"); eq(M.spendTix(11,5,bad),nil,"invalid price"); end',
    'eq(M.exactTix("0000","000000001"),"0.000000001","one nano"); eq(M.exactTix(2,"00000000000005"),"2.000000005","zero-padded fraction"); eq(M.exactTix(0,1000000000),nil,"overflow remainder"); eq(M.spendTix(0,999999999,1),nil,"cannot spend fractions");',
    'local state={whole=0,fraction=0}; for i=1,10001 do local q=assert(M.quote(1000000000,101000009,state.whole,state.fraction)); state.whole,state.fraction=q.nextWhole,q.nextFraction end; eq(M.exactTix(state.whole,state.fraction),"11011.101090009","10001 exact awards");',
    'print("REBIRTH exact arithmetic:",checks,"assertions; no persistence, network or GUI")']
out=root/'ExactModel.oracle.luau'
out.write_text("\n".join(lines))
(root/'headless-tmp').mkdir(exist_ok=True); (root/'headless-home').mkdir(exist_ok=True)
env={**os.environ,'TMPDIR':str(root/'headless-tmp'),'HOME':str(root/'headless-home')}
cmd=[str(pathlib.Path('~/.local/bin/rbx-headless')),'--empty','--plain','--jobs','1','--repeat','2','--timeout','55','--json',str(out)]
res=subprocess.run(cmd,capture_output=True,cwd=root,env=env,text=True)
(root/'ExactModel.rbx.json').write_text(res.stdout)
print('Model SHA256:', hashlib.sha256(model.encode()).hexdigest())
print(res.stdout[:2600]); print(res.stderr[:900]); sys.exit(res.returncode)
