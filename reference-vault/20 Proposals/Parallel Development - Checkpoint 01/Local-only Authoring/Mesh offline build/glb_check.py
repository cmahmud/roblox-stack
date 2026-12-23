"""Offline geometry-only GLB check (closed triangular render surfaces, no remote buffers)."""
from collections import Counter, defaultdict, deque
from pathlib import Path
import hashlib, json, math, struct, sys

def fail_unless(condition, message):
    if not condition:
        raise ValueError(message)

def geometry(positions, triangles):
    fail_unless(len(positions) and len(triangles), 'empty geometry')
    fail_unless(len(triangles) <= 20000, 'over 20k triangles')
    welded, ids, p = {}, [], []
    for v in positions:
        fail_unless(len(v) == 3 and all(math.isfinite(x) for x in v), 'nonfinite vertex')
        k = tuple(round(x, 6) for x in v)
        if k not in welded:
            welded[k] = len(p)
            p.append(v)
        ids.append(welded[k])
    edges, faces, neighbors = defaultdict(list), set(), [set() for _ in p]
    links = [defaultdict(set) for _ in p]
    by_vertex = defaultdict(list)
    origin = p[0]
    q = [tuple(x - y for x, y in zip(v, origin)) for v in p]
    for ids0 in triangles:
        fail_unless(len(ids0) == 3 and all(isinstance(i, int) and 0 <= i < len(ids) for i in ids0), 'bad index')
        a, b, c = (ids[i] for i in ids0)
        k = tuple(sorted((a, b, c)))
        fail_unless(len(set(k)) == 3 and k not in faces, 'degenerate or duplicate triangle')
        faces.add(k)
        u = tuple(x - y for x, y in zip(p[b], p[a]))
        v = tuple(x - y for x, y in zip(p[c], p[a]))
        cross = (u[1]*v[2]-u[2]*v[1], u[2]*v[0]-u[0]*v[2], u[0]*v[1]-u[1]*v[0])
        fail_unless(math.hypot(*cross) > 1e-9, 'triangle area below tolerance')
        for x, y, z in ((a,b,c),(b,c,a),(c,a,b)):
            neighbors[x].add(y); neighbors[y].add(x)
            edges[tuple(sorted((x,y)))].append(x < y)
            links[x][y].add(z); links[x][z].add(y)
        r, s, t = q[a], q[b], q[c]
        by_vertex[a].append((r[0]*(s[1]*t[2]-s[2]*t[1])+r[1]*(s[2]*t[0]-s[0]*t[2])+r[2]*(s[0]*t[1]-s[1]*t[0])) / 6)
    fail_unless(all(sorted(uses) == [False, True] for uses in edges.values()), 'open/nonmanifold edge or inconsistent winding')
    def search(start, graph):
        seen, todo = {start}, deque([start])
        while todo:
            for nxt in graph[todo.popleft()]:
                if nxt not in seen:
                    seen.add(nxt); todo.append(nxt)
        return seen
    # An edge-manifold bow-tie can still have a disconnected vertex fan.
    for fans in links:
        fail_unless(fans and all(len(n) == 2 for n in fans.values())
                    and len(search(next(iter(fans)), fans)) == len(fans), 'loose/nonmanifold vertex')
    left, volumes = set(range(len(p))), []
    while left:
        component = search(min(left), neighbors)
        left.difference_update(component)
        volume = math.fsum(v for i in component for v in by_vertex[i])
        fail_unless(volume > 1e-7, 'inward or zero-volume connected component')
        volumes.append(volume)
    return dict(triangles=len(triangles), vertices=len(p), closed_components=len(volumes),
                min_volume=round(min(volumes), 8))

def glb(path):
    raw = Path(path).read_bytes()
    fail_unless(len(raw) >= 28 and struct.unpack_from('<4sII',raw) == (b'glTF',2,len(raw)), 'GLB header')
    n, kind = struct.unpack_from('<I4s',raw,12)
    fail_unless(kind == b'JSON' and n % 4 == 0 and 28+n <= len(raw), 'GLB JSON chunk')
    doc = json.loads(raw[20:20+n])
    bn, kind = struct.unpack_from('<I4s',raw,20+n)
    fail_unless(kind == b'BIN\x00' and 28+n+bn == len(raw) and bn % 4 == 0, 'GLB BIN chunk')
    data = memoryview(raw)[28+n:]
    fail_unless(not any(doc.get(x) for x in ('images','textures','skins','animations','cameras','extensionsRequired')), 'non-geometry dependency')
    fail_unless(len(doc['buffers']) == 1 and 'uri' not in doc['buffers'][0], 'not a self-contained geometry GLB')
    fail_unless(len(doc['meshes']) == len(doc['nodes']) == 1, 'exactly one mesh and node')
    fail_unless(len(doc['meshes'][0]['primitives']) == 1 and doc['nodes'][0].get('mesh') == 0, 'exactly one primitive on the only node')
    fail_unless(not any(k in doc['nodes'][0] for k in ('matrix','translation','scale','rotation')), 'unexpected mesh node transform')
    prim = doc['meshes'][0]['primitives'][0]
    fail_unless(prim.get('mode',4)==4, 'not triangle list')

    def decode(index, fmt, typ, ctype):
        acc = doc['accessors'][index]; view = doc['bufferViews'][acc['bufferView']]
        assert acc['type'] == typ and acc['componentType'] == ctype and 'sparse' not in acc and view['buffer'] == 0, acc
        sz = struct.calcsize('<'+fmt); stride = view.get('byteStride', sz)
        off = view.get('byteOffset',0) + acc.get('byteOffset',0)
        fail_unless(off >= 0 and stride >= sz and isinstance(acc['count'],int) and acc['count'] > 0, 'invalid accessor layout')
        fail_unless(off+stride*(acc['count']-1)+sz <= view.get('byteOffset',0)+view['byteLength'] <= len(data), 'accessor out of range')
        return [struct.unpack_from('<'+fmt,data,off+i*stride) for i in range(acc['count'])]
    pts = decode(prim['attributes']['POSITION'], 'fff', 'VEC3', 5126)
    ii = prim['indices']; ct = doc['accessors'][ii]['componentType']
    fail_unless(ct in (5121,5123,5125), 'GLB index type')
    flat = [i[0] for i in decode(ii, {5121:'B',5123:'H',5125:'I'}[ct], 'SCALAR', ct)]
    fail_unless(len(flat) % 3 == 0, 'misaligned triangle indices')
    nr = decode(prim['attributes']['NORMAL'], 'fff', 'VEC3', 5126)
    fail_unless(len(nr)==len(pts) and all(abs(math.hypot(*n)-1) < .001 for n in nr), 'nonunit/missing normals')
    b0 = [min(p[j] for p in pts) for j in range(3)]
    b1 = [max(p[j] for p in pts) for j in range(3)]
    proof = geometry(pts, [flat[i:i+3] for i in range(0,len(flat),3)])
    return dict(sha256=hashlib.sha256(raw).hexdigest(), bytes=len(raw), bounds=[b0,b1],
                raw_vertices=len(pts), material_elements=len(doc.get('materials', [])), **proof)

if __name__ == '__main__':
    print(json.dumps({Path(p).name: glb(p) for p in sys.argv[1:]}, indent=2, sort_keys=True))
