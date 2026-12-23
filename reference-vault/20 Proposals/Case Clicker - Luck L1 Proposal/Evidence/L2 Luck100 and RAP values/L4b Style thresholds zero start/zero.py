import sys
sys.path.insert(0,'.')
from driver import *
tb.START=0
for name in ['old','on','off']:
 if name=='on':init(825)
 runs=[tb.play(w.PLAYERS[p],lever,s,(1,'cautious') if name=='on' else (0,'never')) for p in profiles for _,seeds in w.SEED_SETS for s in seeds]
 assert len(runs)==192 and all(r['resetSeconds'] and r['trace'][-1][1]==r['lockedValue']+r['unlocked'] for r in runs)
 with open(name+'.json','w') as f:json.dump([dict((k,r[k]) for k in ['policy','seed','trace','opens','quoteSeconds','level']) for r in runs],f)
