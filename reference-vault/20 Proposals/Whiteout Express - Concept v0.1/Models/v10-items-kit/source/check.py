import sys
from pathlib import Path
import numpy as np
from read import read, glb_info

BASE = Path(__file__).resolve().parent.parent
EXPORTS = BASE / "exports"

LOOSE_ITEMS = {
    "CoalLump", "FirewoodBundle", "Log", "CoalSackSmall", "FoodCan", "SoupPot",
    "BreadLoaf", "ScrapMetal", "ScrapPlate", "GlassPane", "WoodPlank", "NailBox",
    "Wrench", "Hammer", "LampOil", "BulbPack", "Bandage", "HotCocoa", "Blanket",
    "Gloves", "FuelCan", "Battery", "Rope", "PipePart", "GearPart", "Lantern",
    "Backpack", "ValuableOre", "PocketWatch", "RareToolkit",
}

# Models that intentionally contain separate clearable/detached pieces
ALLOW_MULTI_GROUP = {
    "FallenTree_Track",   # 3 clearable pieces
    "CrashedSupplyDrop",  # crate + spilled crates/parachute panel
    "Window_Broken",      # jagged shards around empty opening
    "IceCrust_Window",    # corner/rim ice clusters around window frame
}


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


def groups(vv, tol=0.05):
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
        if len(g) > 1 and stem not in ALLOW_MULTI_GROUP:
            flag += f" ISLANDS={len(g)} {g[1:3]}"
            issues += 1
        if bad > 0:
            flag += f" BAD_NORMALS={bad}"
            issues += 1
        if stem in LOOSE_ITEMS:
            if not (60 <= N <= 500):
                flag += f" LOOSE_BUDGET={N}"
                issues += 1
        elif stem == "RaiderSnowmobile":
            if N > 6000:
                flag += f" RAIDER_BUDGET={N}"
                issues += 1
        else:
            if N > 2500:
                flag += f" PROP_BUDGET={N}"
                issues += 1
        nodes_str = ",".join(f"{k}" for k in by_node.keys())
        print(f"{stem:22s} | {span[0]:5.2f}x{span[1]:5.2f}x{span[2]:5.2f} | {N:4d} tris | grp={len(g)} | m={n_mats} i={n_imgs} | [{nodes_str}]{flag}")
        rows.append(f"| {stem} | {span[0]:.2f} × {span[1]:.2f} × {span[2]:.2f} | {N} | {len(g)} | {len(by_node)} |")
    print(f"TOTAL GLBs: {len(rows)} | TOTAL TRIS: {total_tris} | ISSUES: {issues}")
    (BASE / "source" / "table.md").write_text(
        "| Asset | X × Y × Z (studs) | Triangles | Groups | Nodes |\n|---|---|---:|---:|---:|\n"
        + "\n".join(rows) + "\n"
    )
    return 1 if issues else 0


if __name__ == "__main__":
    sys.exit(main())
