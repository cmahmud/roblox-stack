from core_model import Common, Refused, freeze
from random import Random
checks=0; replays=0; rejected=0
for trial in range(24):
    rng=Random(trial)
    m=Common()
    expected=1000
    serial_counter=1
    state={f'D{i:02}#01':[i==1,False] for i in range(1,13)}
    history=[]
    for j in range(90):
        if j%13==0: m=Common(freeze(m.s))
        if history and rng.randrange(5)==0:
            rid,rev,kind,body,receipt=rng.choice(history)
            old=freeze(m.s)
            assert m.issue('A',rid,rev,kind,**body)==receipt and old==freeze(m.s)
            replays+=1 ; continue
        rid=f'{trial}.{j}';rev=m.s["rev"]
        body={}; kind=rng.choice(['lock','wear','click','open','open','confirm'])
        # Keep at least one selectable item. A serial is distinct even after a stack vanishes.
        if not state: kind='click'
        old=freeze(m.s)
        if kind in ('lock','wear','confirm'):
            sid=rng.choice(list(state))
            body['serial']=sid
            if kind=='confirm':
                if any(state[sid]):
                    try:
                        m.quote('A',sid,rid,j+1)
                        raise AssertionError('protected')
                    except Refused:
                        rejected+=1; assert freeze(m.s)==old
                    continue
                pay=80 if sid.startswith('D01') else int(sid[1:3])
                quote=m.quote('A',sid,rid,j+1)
                assert quote['amount']==pay
                body['token']=quote['token'];expected+=pay
                del state[sid]
            else:
                idx=int(kind=='wear')
                body['on']=state[sid][idx]=not state[sid][idx]
        elif kind=='open':
            n=rng.randint(1,2);body={'case':'Common','quantity':n}
            if expected < n*25:
                try:
                    m.issue('A',rid,rev,kind,**body)
                    raise AssertionError('insufficient')
                except Refused:
                    rejected+=1; assert freeze(m.s)==old
                continue
            expected-=n*25
            for _ in range(n):
                serial_counter+=1
                state[f'D01#{serial_counter:02}']=[False,False]
        else:
            expected+=10
        receipt=m.issue('A',rid,rev,kind,now=j,**body)
        history.append((rid,rev,kind,body,receipt))
        assert m.s['bux']==expected and m.s['tix']==7 and m.s['rev']==len(history)
        assert state=={k:[v['locked'],v['worn']] for k,v in m.s['items'].items()}
        checks+=1
print('24 x 90 randomized steps:', checks,'new accepted;',replays,'old replayed;', rejected,'rejected;',checks+replays+rejected, 'total. All ledger comparisons passed.')
