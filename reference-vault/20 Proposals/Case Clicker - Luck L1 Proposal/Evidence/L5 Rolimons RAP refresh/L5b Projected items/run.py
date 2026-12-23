import os,sys
from pathlib import Path
out=Path(__file__).resolve().parent
os.chdir(out.parent)
fix='--fix' in sys.argv
code=Path('refresh.py').read_text().replace('    v=max',"""    source='rap'
    assert int(l5[i]['oldRap'])==r['referenceRap']
    if fix and items[i][7]==1:
        if items[i][3]>0:rap=items[i][3];source='rolimons_value'
        else:rap=min(rap,r['referenceRap']);source='min_rap_projected'
    v=max""").replace('ratio=v/u','ratio=v/u,source=source').replace("if __name__=='__main__':","""l5={r['assetId']:r for r in csv.DictReader(open('values_by_item.csv'))}
def write(name,a):
 with (out/(name+'.csv')).open('w') as f:
    z=csv.DictWriter(f,a[0]);z.writeheader();z.writerows(a)
if __name__=='__main__':""").replace("exec(Path('report.py').read_text())","exec(report)")
report=Path('report.py').read_text().split("Path('README.md')")[0]+"exec((out/'finish.py').read_text())"
exec(code)
