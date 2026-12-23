if not fix:
 def replay(data,name): assert data==Path(name).read_bytes()
 for name in ['case_prices.csv','thresholds.csv']:
    data=(out/name).read_bytes()
    replay(data,name)
    print(name,'PASS')
 try:replay((out/'case_prices.csv').read_bytes().replace(b',12,12,',b',12,13,'),'case_prices.csv')
 except AssertionError:print('control rejected')
 else:raise AssertionError
else:
 from collections import Counter
 assert Counter(v['source'] for v in values)==dict(rap=1855,rolimons_value=4,min_rap_projected=90)
 assert next(v for v in values if v['assetId']=='253153907')['newRap']==25000
 changes=[]
 for v in values:
    before=int(l5[v['assetId']]['newValue'])
    changes.append(dict(item=v['name'],id=v['assetId'],L5=before,L5b=v['newValue'],delta=v['newValue']-before))
 changes.sort(key=lambda x:(-abs(x['delta']),int(x['id'])))
 for a,name,key in [(cases,'case_prices','price'),(rows,'thresholds','target')]:
    for r,s in zip(a,csv.DictReader(open(name+'.csv'))):r['L5']=s[key]
 (out/'README.md').write_text(f"""# L5b projected items

Run here with `python3 -I -B run.py && python3 -I -B run.py --fix && shasum -a 256 -c SHA256SUMS.txt`. The first pass temporarily writes baseline outputs and checks byte equality for prices and thresholds, rejecting Common 13 instead of 12. The second replaces them with L5b. Both use parent L5 scripts and archived inputs offline with two workers. Snapshot SHA-256 {sha(src)}.

Of 1,949 items, 1,855 retain RAP, 4 projected use positive value and 90 projected use the lower RAP. newRap records the chosen source price. Unit values use nearest-even division by 100 with minimum 1. Old columns and ratios refer to official baseline. Beach House Fedora 253153907 uses 25,000 → 250.

## Prices
Higher of base EV / 0.90 and level 100 EV / 0.96, rounded up. RTP in fractions.

{table(cases)}

## Simulated first Rebirth
Refresh is L5b. Pooled nearest-rank median hours over four profiles with 96 seeds each, desktop and touch, sell and collect. Prior and refresh start empty.

{table(t+u)}

## Style
192 collectors per mode. E1 median at L4b first-hit times rounded half up to two significant figures without spacing adjustments. Shares include first keeps.

{table(rows)}

## Keeps crossing at least three bands
First counts first-keep events.

{table(jumps)}

## Largest absolute unit changes from L5
Ties ordered by asset ID. {sum(x['delta']!=0 for x in changes)} units changed across distinct records.

{table(changes[:20])}
""")
 (out/'SHA256SUMS.txt').write_text(''.join(sha(out/n)+'  '+n+'\n' for n in ['run.py','finish.py','README.md','values_by_item.csv','case_prices.csv','timing.csv','thresholds.csv','jumps.csv']))
