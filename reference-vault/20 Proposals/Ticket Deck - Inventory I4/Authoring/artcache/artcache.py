"""Inject the I4 inventory art adapter, never modifying a source file."""
from pathlib import Path
import base64,hashlib,json
HERE=Path(__file__).resolve().parent
def apply(s):
    old='\t-- Keep the camera and immutable silhouette measurements'
    after='\t-- Cache native label measurements'
    assert s.count(old)==s.count(after)==1
    lo=s.index(old)
    hi=s.index(after,lo)
    atlas=(HERE/'atlas.b64').read_text().strip()
    meta=json.loads((HERE/'atlas.json').read_text())
    assert meta['N']==144 and len(atlas)==meta['base64'] and len(base64.b64decode(atlas,validate=True))==meta['zstd']
    src=(HERE/'Art.luau').read_text()
    assert src.count('@ATLAS@')==1
    assert hashlib.sha256(atlas.encode()).hexdigest()=="72ad20ce1f6ec4cb267b971baf01dba9420aeb4438cc3763211000eb17b31ed2"
    s=s[:lo]+src.replace('@ATLAS@',atlas)+s[hi:]
    handoff='\t\t\t\ttable.insert(spare,t)'
    assert s.count(handoff)==1
    return s.replace(handoff, """				-- An action can scroll out before its overlay is retired.
				-- Drop its live preview as soon as the cell leaves the window.
				if t.inspect then
					local dims=t.preview.Size
					drawArt(t,t.row,dims.X.Offset,dims.Y.Offset,false)
				end
"""+handoff)
if __name__=='__main__':
    import sys
    file=Path(sys.argv[1])
    old=file.read_text()
    new=apply(old)
    print('Assembly',len(old.encode()),'->',len(new.encode()),'sha256',hashlib.sha256(new.encode()).hexdigest())
