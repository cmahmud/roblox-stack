import json
from pathlib import Path
import numpy as np


def read(path):
    raw = Path(path).read_bytes()
    end = 20 + int.from_bytes(raw[12:16], "little")
    g = json.loads(raw[20:end])

    def arr(i):
        a = g["accessors"][i]
        b = g["bufferViews"][a["bufferView"]]
        n = {"VEC3": 3, "VEC2": 2, "SCALAR": 1}[a["type"]]
        dt = {5126: "<f4", 5125: "<u4", 5123: "<u2", 5121: "<u1"}[a["componentType"]]
        return np.frombuffer(raw, dtype=dt, offset=end + 8 + b.get("byteOffset", 0) + a.get("byteOffset", 0), count=a["count"] * n).reshape(-1, n)

    for node in g["nodes"]:
        if "mesh" not in node or node["name"].startswith("Stage"):
            continue
        t = node.get("translation", [0, 0, 0])
        for p in g["meshes"][node["mesh"]]["primitives"]:
            v = arr(p["attributes"]["POSITION"]) + t
            w = arr(p["attributes"]["NORMAL"])
            f = arr(p["indices"]).reshape(-1, 3)
            yield node["name"], v[:, [0, 2, 1]] * [1, -1, 1], f, w[:, [0, 2, 1]] * [1, -1, 1]


def glb_info(path):
    raw = Path(path).read_bytes()
    end = 20 + int.from_bytes(raw[12:16], "little")
    g = json.loads(raw[20:end])
    return g
