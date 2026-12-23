import hashlib, json, os, pathlib, random, re, subprocess, sys
root=pathlib.Path('/tmp/caseclicker-quantity-r1/logic')
base=pathlib.Path('~/ROBLOX/Project Knowledge/20 Proposals/Ticket Deck - Rebirth R1/Authoring/CaseClicker.RebirthR1.client.luau')
model=(root/'QuantityModel.luau').read_text()
b=base.read_text(); stack=b.split('local Stack=(function()\n', 1)[1].split('\nend)()', 1)[0]
safe=(1<<53)-1
r=random.Random(210917)
lines=['local Qty=(function()\n'+model+'\nend)()','local Stack=(function()\n'+stack+'\nend)()',
 'local checks, draws = 0, 0',
 'local function eq(a,b,k) assert(a==b, tostring(k)..": "..tostring(a).." ~= "..tostring(b)); checks+=1 end',
 'local pool = {{"A",1,55},{"B",2,150},{"C",3,25560}}; local weights={5,3,2}',
 'local rng = {NextInteger=function(_,lo,hi) draws+=1; return lo + draws % (hi-lo+1) end}',
 'local function quote(cost,lvl,wallet,unit,raw,count,cap,exact,accepted,why,short,rem)',
 '  local q=Qty.quote(cost,lvl,wallet,unit,raw)',
 '  eq(q.count,count,"count"); eq(q.cap,cap,"cap"); eq(q.cost,exact,"cost"); eq(q.accepted,accepted,"accepted"); eq(q.reason,why,"reason"); eq(q.shortfall,short,"shortfall"); eq(Qty.debit(q),rem,"remaining")',
 '  if cap>0 then eq(Qty.quote(cost,lvl,wallet,unit,cap).accepted,true,"MAX is valid") end',
 '  if cap<9007199254740991 then eq(Qty.quote(cost,lvl,wallet,unit,cap+1).accepted,false,"MAX is highest") end',
 '  if accepted then local q2=assert(Qty.quote(cost,lvl,wallet,unit,raw)); local prior=draws; local sample=Stack.roll(prior+1,q2.count,{{"detached",1,unit}},{100},rng); eq(draws,prior+1,"one roll"); eq(sample.count,count,"grant qty"); eq(sample.total,count*unit,"combined RAP"); end',
 'end']
def encode(v):
    if v is None: return 'nil'
    if v is True: return 'true'
    if v is False: return 'false'
    if isinstance(v,str): return json.dumps(v)
    return str(v)
def vec(price,level,cash,unit,raw):
    parsed=int(raw) if (isinstance(raw,int) and not isinstance(raw,bool)) or (isinstance(raw,str) and raw and raw.isascii() and raw.isdigit()) else 0
    count = parsed if 0 < parsed <= safe else None
    product = lambda p: safe//p if p else safe
    cap=min(level, product(price), product(unit), cash//price if price else safe)
    total=price*count if count and count<=product(price) else None
    short=max(0,total-cash) if total is not None else None
    why='quantity' if count is None else 'limit' if count>level else 'precision' if total is None or count>product(unit) else 'shortfall' if short else None
    args=[price,level,cash,unit,raw,count,cap,total,why is None,why,short,cash-total if why is None else None]
    lines.append('quote('+','.join(map(encode,args))+')')
for args in [
 (3500,1_000,27_999,25560),(3500,6,110_000,25560),(3500,1000,0,25560),
 (1,100,0,0),(1,safe,safe,0),(2,safe,safe,0),(1,safe,0,10),
 (1,safe,0,safe),(safe,safe,safe,safe),(2,safe,safe,4),
 (3,safe,safe,3),(1,374_000_000_011,8_000_300_000_051,23009)
]:
    for raw in [None,1,2,7,8,10,100,1000,safe-1,safe,str(safe+1),'00025','00','01','01.0','1e3','-5','1,000',' 100','+123','',True]:
        vec(*args,raw)
for _ in range(870):
    cash=r.randrange(safe+1); lvl=r.randrange(1,safe+1); p=r.randrange(1,10**r.randrange(1,15)); v=r.randrange(10**r.randrange(1,15))
    cap=min(lvl,cash//p if p else safe,safe//v if v else safe)
    qty=max(0,min(safe,r.choice([0,1,cap-1,cap,cap+1,lvl,r.randrange(1,lvl+1)])))
    vec(p,lvl,cash,v,str(qty) if r.randrange(2) else qty)
lines+=[
 'for _,bad in ipairs({0/0,math.huge,-5,1.5,9007199254740992,{},true,"NaN","73,32","4E6","5e2","1.0","5-1"}) do eq(Qty.parse(bad),nil,"invalid raw amount") end',
 'for _,bad in ipairs({-1,0/0,math.huge,9007199254740992,"1e4"}) do eq(Qty.quote(bad,10,1000,1,1).accepted,false,"invalid price"); eq(Qty.quote(10,bad,1000,1,1).accepted,false,"invalid level"); eq(Qty.quote(10,10,bad,1,1).accepted,false,"invalid cash"); eq(Qty.quote(10,10,1000,bad,1).accepted,false,"invalid payout") end',
 'eq(Qty.quote(10,0,1000,1,1).accepted,false,"level zero"); eq(Qty.quote(0,10,1000,1,1).accepted,false,"price zero"); eq(Qty.debit(nil),nil,"invalid quote"); eq(Qty.credit(9007199254740990,1),9007199254740991,"safe max"); eq(Qty.credit(9007199254740991,1),nil,"no overflow"); eq(Qty.credit(-1,3),nil,"invalid wallet"); eq(Qty.credit(5,1.5),nil,"invalid payout");',
 '-- Simulate only the mock transaction layer, never the actual Studio UI.',
 'for _,mode in ipairs({"animated","instant"}) do',
 ' local wallet,prev,receipt = 10500, nil, 0',
 ' local function attempt(input)',
 '  local q=Qty.quote(1500,100, wallet,25560,input); if not q.accepted then return "quantity" end',
 '  wallet=assert(Qty.debit(q)); prev=q.count; receipt+=1; return Stack.roll(receipt,prev,pool,weights,rng)',
 ' end',
 ' local start=draws; local first=attempt("0004"); eq(first.count,4,"typed below level"); eq(first.receipt,1,"first"); eq(wallet,4500,"cost charged when accepted"); eq(attempt(prev),"quantity","unaffordable repeat re-picker"); eq(draws,start+1,"no unauthorized draw"); eq(Qty.quote(1500,100,wallet,25560,prev).cap,3,"current MAX in repeat");',
 ' local second=attempt(3); eq(second.count,3,"selected new quantity"); eq(draws,start+2,"distinct draw"); eq(wallet,0,"zero wallet"); eq(attempt(prev),"quantity","zero funds blocks"); eq(draws,start+2,"no draw on zero funds"); wallet=assert(Qty.credit(wallet,second.total)); eq(wallet,second.unit*3,"whole-stack sale payout");',
 'end',
 'print("QUANTITY_MODEL_OK",checks,"assertions;",draws,"validated detached reward draws.")'
]
fixture=root/'QuantityModel.oracle.luau'; fixture.write_text("\n".join(lines))
(root/'tmp').mkdir(exist_ok=True); (root/'home').mkdir(exist_ok=True)
env={**os.environ,"TMPDIR":str(root/'tmp'),"HOME":str(root/'home')}
bin=pathlib.Path('~/.local/bin/rbx-headless')
cmd=[str(bin),'--empty','--plain','--jobs','1','--repeat','2','--timeout','45','--json']
def run(f,repeat=2):
    c = cmd.copy(); c[c.index('--repeat')+1]=str(repeat)
    return subprocess.run(c+[str(f)],capture_output=True,cwd=root,env=env,text=True)
res=run(fixture)
(root/'QuantityModel.rbx.json').write_text(res.stdout)
print("Model SHA256:",hashlib.sha256(model.encode()).hexdigest())
print(res.stdout.strip()); print(res.stderr.strip())
if res.returncode: sys.exit(res.returncode)
for name,old,new in [
 ("ignores-level","math.min(level, affordable, priceBound, payoutBound)","math.min(affordable, priceBound, payoutBound)"),
 ("rounds-affordability","math.floor(balance / price)","math.ceil(balance / price)"),
 ("forces-max-quantity","count=count, cap=cap, cost=cost","count=cap, cap=cap, cost=cost"),
 ("duplicate-reward-draw","local draw = rng:NextInteger(1, tickets)","rng:NextInteger(1,tickets); local draw = rng:NextInteger(1, tickets)")
]:
    text=fixture.read_text(); assert text.count(old)==1, old
    p=root/(name+'.luau'); p.write_text(text.replace(old,new))
    ctrl=run(p,1); (root/(name+'.json')).write_text(ctrl.stdout)
    evidence=json.loads(ctrl.stdout)
    assert ctrl.returncode!=0 and evidence['failed']==1 and '"passed":false' in ctrl.stdout and 'assert' in evidence['results'][0].get('error','') or (ctrl.returncode!=0 and evidence['failed']==1 and '"passed":false' in ctrl.stdout and '~=' in ctrl.stdout), f'mutation not caught: {name}'
    print("Detected defect:",name)
