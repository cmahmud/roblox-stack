import csv
rows=list(csv.DictReader(open('summary.csv')))
for p in ['all','desk_sell','desk_collect','touch_sell','touch_collect']:
 print('\n### '+p+'\n')
 print('|Curve|Policy|p10 h (%)|p50 h (%)|p90 h (%)|Level|L4 h|L8 h|L12 h|Spent|Earned %|Qualify s|Failures|')
 print('|'+'---|'*13)
 for r in rows:
    if r['profile']!=p:continue
    def fmt(k):return f"{float(r[k]):.3f}" if r[k] else '—'
    print('|'.join(['','P'+r['curve'],r['buy'],*[fmt('p'+q+'_h')+' ('+fmt('p'+q+'_change_pct')+')' for q in ['10','50','90']],r['level'],*[fmt('L'+q+'_h') for q in ['4','8','12']],r['spent'],fmt('spend_pct'),fmt('qualify_s'),r['failures'],'']))
