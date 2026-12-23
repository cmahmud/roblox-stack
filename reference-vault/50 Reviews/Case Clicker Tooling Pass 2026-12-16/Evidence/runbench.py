"""Synthetic floodgate only. Off vs replay, no native mode, FFmpeg, project input or network calls."""
import hashlib, json, os, statistics as stats, subprocess, sys, time
from pathlib import Path
base = Path(__file__).resolve().parent
os.chdir(base)
exe = Path("~/.local/opt/rbx-headless/0.6.1-dfb54f1/rbx-headless")
def sha(p): return hashlib.sha256(p.read_bytes()).hexdigest()
assert sha(exe) == '6df6188b15e269656d604f0889f57cdd155c52dd3ad795702a5453837d1175c5'
src = base / 'floodgate.test.luau'
assert not src.is_symlink()
artifact = base / ('series-'+str(time.time_ns()))
artifact.mkdir(mode=0o700)
mut = artifact / 'negative.test.luau'
mut.write_text(src.read_text().replace('v(0,8,23)', 'v(0,8,0)'))
assert sha(mut)!=sha(src) # Gate stays closed, the detour check *must* fail
cmd = [str(exe),'--empty','--players','0','--jobs','1','--timeout','15','--seed','117','--json']
env = {'TMPDIR':str(base),'HOME':str(base),'PATH':'/usr/bin:/bin'}
def validate(file):
    assert artifact in file.resolve().parents
    lines = [json.loads(l) for l in file.read_text().splitlines()]
    assert lines[0] == dict(format='rbx-headless/1',fps=30,seed=117)
    scenes = lines[1:]
    assert all(e['frames']>=1 and e['scene']['players']==0 for e in scenes)
    assert [s['scene']['time'] for s in scenes] == sorted(s['scene']['time'] for s in scenes)
    assert [v['name'] for v in scenes[-1]['scene']['parts']] == ['Course']
    frames = sum(e['frames'] for e in scenes)
    assert frames == round(scenes[-1]['scene']['time']*30)+1
    heads = [a['transform'][:3] for e in scenes for a in e['scene']['parts'] if a['name']=='Head']
    assert heads[0][0] < -29 and heads[-1][0] > 29
    mid = [h for h in heads if abs(h[0])<3]
    assert mid and all(-23<h[2]<-9 for h in mid)
    assert {a['transform'][2] for e in scenes for a in e['scene']['parts'] if a['name']=='Floodgate'} == {0,23}
    return {'frames':frames,'scenes':len(scenes),'bytes':file.stat().st_size,'hash':sha(file),
            'head_sample_at_x0':min(mid,key=lambda h:abs(h[0])),'duration_s':scenes[-1]['scene']['time']}
def trial(mode,negative=False):
    args = cmd + ['--capture',mode] + (['--fps','30','--capture-dir',str(artifact)] if mode=='replay' else [])
    args.append(str(mut if negative else src))
    before=time.perf_counter_ns()
    proc = subprocess.run(args,env=env,capture_output=True,text=True,timeout=20)
    wall=(time.perf_counter_ns()-before)/1e6
    data=json.loads(proc.stdout)
    row=data['results'][0]
    assert not proc.stderr and row['seed']==117
    if negative:
        assert proc.returncode==1 and not row['passed'] and 'must find a detour' in row['log'], data
    else:
        assert proc.returncode==0 and row['passed'] and 'line of sight restored' in row['log'], data
    rec = {'mode':mode,'negative':negative,'exit':proc.returncode,'wall_ms':round(wall,3),'raw':data}
    if mode=='replay':
        assert row['capture']['mode']=='replay'
        rec['validation']=validate(Path(row['capture']['path']))
    return rec
neg=trial('off',True)
warmups=[trial('off'),trial('replay')]
pairs = [ [trial(mode) for mode in (('off','replay') if i%2==0 else ('replay','off'))] for i in range(10)]
meas=[e for pair in pairs for e in pair]
assert len({r['raw']['results'][0]['log'] for r in meas}) == 1
report={'fixture_sha':sha(src),'runner_sha':sha(exe),'negative':neg,'warmups':warmups,'pairs':pairs}
summary={}
for mode in ['off','replay']:
    trials=[e for e in meas if e['mode']==mode]
    wall=[e['wall_ms'] for e in trials]
    summary[mode]=dict(n=len(wall),median_wall_ms=stats.median(wall),min_ms=min(wall),max_ms=max(wall),
                       median_worker_ms=stats.median(e['raw']['results'][0]['ms'] for e in trials))
summary['median_paired_delta_ms']=stats.median(next(e['wall_ms'] for e in p if e['mode']=='replay') - next(e['wall_ms'] for e in p if e['mode']=='off') for p in pairs)
summary['unique_raw_replay_hashes']=len({e['validation']['hash'] for e in meas if e['mode']=='replay'})
report['summary']=summary
(artifact/'report.json').write_text(json.dumps(report,indent=2))
print(artifact/'report.json',json.dumps(summary,indent=2),meas[1]['validation'],neg['raw']['results'][0]['log'],meas[0]['raw']['results'][0]['log'])
