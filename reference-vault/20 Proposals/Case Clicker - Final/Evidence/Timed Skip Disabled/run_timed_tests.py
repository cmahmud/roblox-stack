from pathlib import Path
import re,shutil,subprocess,sys
D=Path('/private/tmp/cc-skip-timed');O=D/'Candidate';T=O/'tests';H=Path.home()/'.local/bin'
tests=Path('/private/tmp/cc-skip-unlock/Candidate/tests')
shutil.copytree(tests,T,dirs_exist_ok=True);shutil.copy2(O/'place_sources.luau',T/'place_sources.luau')
shutil.copy2(D/'Evidence/timed_skip_test.luau',T/'timed_skip_test.luau')
gui=Path('/private/tmp/cc-skip-timed-ui/timed_gui_test.luau')
if gui.is_file():shutil.copy2(gui,T/gui.name)
oldSales=T/'launch_passes_test.luau'
sal=oldSales.read_text().replace('clientEntitlements=flags,quotes=', 'clientEntitlements=flags,NetRE={SkipHasOffers=function() return false end},quotes=')
oldSales.write_text(sal)
old=T/'odds_gui_test.luau'
# Old layout extracts a numeric-count assertion for the old single button.
# The timed fixture above supersedes the one-option visual test, retaining the pure odds suite.
if (T/'timed_gui_test.luau').is_file() and old.is_file():old.unlink()
def run(args,name,check=True):
    with (O/name).open('w') as f:r=subprocess.run(args,cwd=O,stdout=f,stderr=subprocess.STDOUT).returncode
    if check and r:
        lines=(O/name).read_text().splitlines()
        for i,v in enumerate(lines):
            if v.startswith('FAIL '): print('\n'.join(lines[i:i+6]))
        print('\n'.join(lines[-3:]));sys.exit(name+' failed')
run([H/'rbx-headless','-p',O/'Classic Case RNG - Timed Skip DISABLED.rbxlx','--check'],'place-check.log')
run([H/'rbx-headless','--empty','--jobs','2',*sorted(T.glob('*test.luau'))],'headless.log')
sets=[]
for side in ('base','new'):
    name='lsp-'+side+'.log'
    run([H/'luau-lsp','analyze',*sorted((O/('lsp-'+side)).glob('*.luau'))],name,False)
    text=(O/name).read_text();assert 'SyntaxError:' not in text
    sets.append(set(re.findall(r"Unknown global '([^']+)'",text)))
assert not sets[1]-sets[0],sets[1]-sets[0]
print((O/'place-check.log').read_text().strip());print((O/'headless.log').read_text().splitlines()[-1]);print('No new unknown globals; no syntax errors.')
