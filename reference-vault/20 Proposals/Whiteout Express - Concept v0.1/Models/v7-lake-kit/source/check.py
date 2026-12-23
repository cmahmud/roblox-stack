import sys
from pathlib import Path
import numpy as np
from read import read, glb_info

BASE = Path(__file__).resolve().parent.parent
EXPORTS = BASE / "exports"


def shells(v, f):
    p = {}

    def get(i):
        while p[i] != i:
            p[i] = p[p[i]]
            i = p[i]
        return i

    for a, b, c in np.round(v[f], 4):
        t = [tuple(j) for j in (a, b, c)]
        for k in t:
            p.setdefault(k, k)
        for k in t[1:]:
            p[get(k)] = get(t[0])
    d = {}
    for k in p:
        d.setdefault(get(k), []).append(k)
    return [np.array(a) for a in d.values()]


def groups(vv, tol=0.02):
    lo = np.array([v.min(0) for v in vv])
    hi = np.array([v.max(0) for v in vv])
    edge = np.all(lo[:, None] <= hi[None, :] + tol, 2)
    edge = edge & edge.T
    axes = np.random.default_rng(22).normal(size=(3, 180))
    axes /= np.linalg.norm(axes, axis=0)
    proj = [v @ axes for v in vv]
    mn = np.array([p.min(0) for p in proj])
    mx = np.array([p.max(0) for p in proj])
    for i, j in zip(*np.where(np.triu(edge, 1))):
        if (mn[i] > mx[j] + tol).any() or (mn[j] > mx[i] + tol).any():
            edge[i, j] = edge[j, i] = False
    rest = set(range(len(vv)))
    out = []
    while rest:
        grp = set()
        q = {next(iter(rest))}
        while q:
            i = q.pop()
            grp.add(i)
            rest.discard(i)
            q.update(set(np.where(edge[i])[0]) & rest)
        idx = list(grp)
        out.append((len(grp), lo[idx].min(0).round(2), hi[idx].max(0).round(2)))
    return sorted(out, key=lambda x: -x[0])


def main():
    targets = sys.argv[1:] if len(sys.argv) > 1 else sorted(p.stem for p in EXPORTS.glob("*.glb"))
    total_tris = 0
    rows = []
    issues = 0
    for stem in targets:
        path = EXPORTS / f"{stem}.glb"
        if not path.exists():
            print(f"MISSING {path}")
            continue
        vv = []
        N = 0
        bad = 0
        max_mesh = 0
        by_node = {}
        for nk, v, f, w in read(path):
            vv += shells(v, f)
            N += len(f)
            by_node[nk] = by_node.get(nk, 0) + len(f)
            a, b, c = v[f].transpose(1, 0, 2)
            bad += int(np.sum((np.cross(b - a, c - a) * w[f].mean(1)).sum(1) <= 0))
            if not np.isfinite(v).all():
                print(f"NON-FINITE {stem}/{nk}")
                issues += 1
        max_mesh = max(by_node.values()) if by_node else 0
        g = groups(vv)
        all_v = np.vstack(vv)
        span = np.ptp(all_v, 0)
        info = glb_info(path)
        n_mats = len(info.get("materials", []))
        n_imgs = len(info.get("images", []))
        total_tris += N
        flag = ""
        if len(g) > 1:
            flag += f" ISLANDS={len(g)} {g[1:4]}"
            issues += 1
        if bad > 0:
            flag += f" BAD_NORMALS={bad}"
            issues += 1
        if max_mesh >= 16000:
            flag += f" OVER_MESH_BUDGET={max_mesh}"
            issues += 1
        print(f"{stem:22s} | {span[0]:5.2f} x {span[1]:5.2f} x {span[2]:5.2f} | {N:5d} tris | max={max_mesh:5d} | {len(vv):4d} shells | mats={n_mats} imgs={n_imgs}{flag}")
        rows.append(f"| {stem} | {span[0]:.2f} × {span[1]:.2f} × {span[2]:.2f} | {N} | {max_mesh} | {len(g)} |")
    print(f"TOTAL TRIS: {total_tris} / 80000 | ISSUES: {issues}")
    (BASE / "source" / "table.md").write_text(
        "| Asset | X × Y × Z (studs) | Triangles | Max Mesh | Groups |\n|---|---|---:|---:|---:|\n"
        + "\n".join(rows)
        + "\n"
    )
    return 1 if issues else 0


if __name__ == "__main__":
    sys.exit(main())
