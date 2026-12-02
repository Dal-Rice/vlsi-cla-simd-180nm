#!/usr/bin/env python3
"""lvs: extracted netlist vs schematic
usage: python3 lvs.py <extracted.spice> <schematic.cir> <top subckt> <cells.cir> <ref dir> [<ref dir> ...]
check a: each gate replaced by its layout cell (ref/*.sp), fingers merged, colour refinement (labels = anchors)
check b: total gate width per named net vs the flat schematic; all supplies are the one layout vdd
"""
import collections
import os
import re
import sys

LAM = 0.09
SUP = {"vdd": "VDD", "vddff": "VDD", "vddld": "VDD", "vddg": "VDD", "vddck": "VDD", "VDD": "VDD",
       "gnd": "GND", "0": "GND", "GND": "GND"}
PINS = {"nand2": ["A", "B", "Y"], "nor2": ["A", "B", "Y"], "aoi21": ["A", "B", "C", "Y"],
        "oai21": ["A", "B", "C", "Y"], "tgmux": ["S", "SB", "D1", "D0", "Y"], "inv": ["A", "Y"],
        "tspc": ["D", "CLK", "Q", "QN"], "tspc_q": ["D", "CLK", "Q"]}
AUTO = re.compile(r"^[aw]_-?\d+_-?\d+$")          # magic names for unlabelled nets


def num(s):
    m = re.match(r"([-+0-9.eE]+)([a-zA-Z]*)", s)
    return float(m.group(1)) * {"u": 1, "n": 1e-3, "p": 1e-6, "": 1e6, "m": 1e3}.get(m.group(2).lower()[:1], 1)


def read_sub(fn):
    """devices of the one subckt in a spice file (w, l in lambda)"""
    devs, ports = [], []
    for line in open(fn):
        t = line.split()
        if not t or t[0].startswith("*"):
            continue
        if t[0].lower() == ".subckt":
            ports = t[2:]
        elif t[0][0] in "Mm":
            kv = dict(re.findall(r"(\w+)=(\S+)", line))
            typ = "n" if "CMOSN" in t[5].upper() else "p"
            devs.append((t[0], t[1], t[2], t[3], t[4], typ, round(num(kv["w"]) / LAM, 2), round(num(kv["l"]) / LAM, 2)))
    return devs, ports


def parse(*files):
    subs, cur = {}, None
    for fn in files:
        for line in open(fn):
            t = line.split()
            if not t or t[0].startswith("*"):
                continue
            if t[0].lower() == ".subckt":
                ports = [a for a in t[2:] if "=" not in a and a != "params:"]
                cur = (ports, dict(re.findall(r"(\w+)=(\S+)", line)), [])
                subs[t[1]] = cur
            elif t[0].lower() == ".ends":
                cur = None
            elif t[0][0] in "Xx" and cur:
                cur[2].append(line)
    return subs


def strip(n):
    """block-internal nets use their layout label (Xcla/G10 -> G10, Xcla0/G10 -> h0G10)"""
    m = re.match(r"^X(?:pg|cla|sum)(\d?)/(\w+)$", n)
    return (f"h{m.group(1)}{m.group(2)}" if m.group(1) else m.group(2)) if m else n


def layout_cell(model, p):
    if model == "inv":
        return {4: "inv1x", 8: "inv_8_14", 10: "invload", 16: "inv_16_28"}[int(p.get("n", 4))]
    if model == "nand2":
        return {1: "nand2", 2: "nand2x2", 3: "nand2x3"}[int(p.get("m", 1))]
    if model == "nor2":
        return "nor2x2"
    if model == "aoi21":
        return "aoi21r"
    if model == "oai21":
        return "oai21rx2" if p.get("m") == "2" else "oai21r"
    if model == "tgmux":
        return "tgmuxr"
    if model == "tspc":
        return "flop_ab"
    if model == "tspc_q":
        return "flop_c0" if p.get("o1n") == "16" else "flop_out"
    raise KeyError(model)


def gates(subs, top):
    """leaf gates of the top subckt"""
    out = []

    def walk(line, netmap, path):
        t = line.split()
        args = [a for a in t[1:] if "=" not in a]
        model, nets = args[-1], args[:-1]
        params = dict(re.findall(r"(\w+)=(\S+)", line))
        nets = [SUP.get(n) or netmap.get(n, n if not path else f"{path}/{n}") for n in nets]
        inst = f"{path}/{t[0]}" if path else t[0]
        if model in PINS:
            out.append((inst, model, params, nets))
            return
        ports = subs[model][0]
        m = dict(zip(ports, nets))
        for bl in subs[model][2]:
            walk(bl, m, inst)
    ports = subs[top][0]
    for line in subs[top][2]:
        walk(line, {p: SUP.get(p, p) for p in ports}, "")
    return out


def reference_A(subs, top, refdirs):
    devs = []
    for inst, model, params, nets in gates(subs, top):
        cell = layout_cell(model, params)
        fn = next(f"{d}/{cell}.sp" for d in refdirs if os.path.exists(f"{d}/{cell}.sp"))
        cd, ports = read_sub(fn)
        pins = {p: strip(n) for p, n in zip(PINS[model], nets)}
        m = {p: pins.get(p, f"{inst}/{p}") for p in ports}
        m["VDD"], m["GND"] = "VDD", "GND"
        for d in cd:
            nm = lambda n: m.get(n, f"{inst}/{n}")
            devs.append((f"{inst}/{d[0]}", nm(d[1]), nm(d[2]), nm(d[3]), nm(d[4]), d[5], d[6], d[7]))
    return devs


def reference_B(subs, top):
    """schematic flattened to nf / pf devices"""
    devs = []
    ev = lambda e, env: float(eval(e.strip("{}"), {}, dict(env)))

    def expand(line, netmap, env, path):
        t = line.split()
        args = [a for a in t[1:] if "=" not in a]
        model, nets = args[-1], args[:-1]
        params = dict(re.findall(r"(\w+)=(\S+)", line))
        nets = [SUP.get(n) or netmap.get(n, n if not path else f"{path}/{n}") for n in nets]
        if model in ("nf", "pf"):
            d, g, s, b = nets
            devs.append((path + "/" + t[0], d, g, s, b, model[0], ev(params["w"], env), 2.0))
            return
        ports, defaults, body = subs[model]
        env2 = {k: float(v) for k, v in defaults.items() if re.match(r"^[-0-9.]+$", v)}
        env2.update({k: ev(v, env) for k, v in params.items()})
        m = dict(zip(ports, nets))
        for bl in body:
            expand(bl, m, env2, f"{path}/{t[0]}" if path else t[0])
    ports = subs[top][0]
    for line in subs[top][2]:
        expand(line, {p: SUP.get(p, p) for p in ports}, {}, "")
    return [(nm, strip(d), strip(g), strip(s), strip(b), ty, w, l) for nm, d, g, s, b, ty, w, l in devs]


def merge_parallel(devs):
    acc = collections.OrderedDict()
    for _, d, g, s, b, typ, w, l in devs:
        k = (typ, g, tuple(sorted((d, s))), b, l)
        acc[k] = acc.get(k, 0) + w
    return [(typ, g, sd, b, round(w, 2), l) for (typ, g, sd, b, l), w in acc.items()]


def refine(circs, named):
    col = []
    for devs in circs:
        nets = {}
        for typ, g, sd, b, w, l in devs:
            for n in (g, *sd, b):
                nets[n] = ("N", n) if n in named else ("N", "?")
        col.append(nets)
    dcol = [[(typ, w, l) for typ, g, sd, b, w, l in devs] for devs in circs]
    ncls = None
    for _ in range(80):
        new_d = [[hash((c, nets[g], tuple(sorted((nets[sd[0]], nets[sd[1]]))), nets[b]))
                  for (typ, g, sd, b, w, l), c in zip(devs, dc)] for devs, nets, dc in zip(circs, col, dcol)]
        new_n = []
        for devs, nets, dc in zip(circs, col, new_d):
            inc = collections.defaultdict(list)
            for (typ, g, sd, b, w, l), c in zip(devs, dc):
                inc[g].append((c, "g"))
                inc[sd[0]].append((c, "sd"))
                inc[sd[1]].append((c, "sd"))
                inc[b].append((c, "b"))
            new_n.append({n: hash((nets[n], tuple(sorted(inc[n])))) for n in nets})
        k = sum(len(set(v.values())) for v in new_n) + sum(len(set(v)) for v in new_d)
        col, dcol = new_n, new_d
        if k == ncls:
            break
        ncls = k
    return col, dcol


def main():
    ext, cir, top, cells, refdirs = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4], sys.argv[5:]
    subs = parse(cells, cir)
    lay_raw, _ = read_sub(ext)
    ref_raw = reference_A(subs, top, refdirs)
    lay, ref = merge_parallel(lay_raw), merge_parallel(ref_raw)
    lay_nets = {n for d in lay for n in (d[1], *d[2], d[3])}
    ref_nets = {n for d in ref for n in (d[1], *d[2], d[3])}
    labels = {n for n in lay_nets if not AUTO.match(n)}
    named = labels & ref_nets | {"VDD", "GND"}
    print(f"layout {len(lay_raw)} devices ({len(lay)} merged); reference A {len(ref_raw)} ({len(ref)})")
    ok = True
    if labels - ref_nets:
        ok = False
        print("layout labels not in the schematic:", sorted(labels - ref_nets))
    top_ref = {n for n in ref_nets if "/" not in n}
    print(f"schematic nets matched by name: {len(named)}; by topology only (no layout label): {len(top_ref - labels)}")
    (nl, nr), (dl, dr) = refine([lay, ref], named)
    cn = collections.Counter(nl.values()) == collections.Counter(nr.values())
    cd = collections.Counter(dl) == collections.Counter(dr)
    bad = sorted(n for n in named if n in nl and n in nr and nl[n] != nr[n])
    print(f"net classes equal: {cn}; device classes equal: {cd}; named nets with a different neighbourhood: {len(bad)} {bad[:10]}")
    ok = ok and cn and cd and not bad
    rb = reference_B(subs, top)

    def totals(devs):
        c = collections.defaultdict(float)
        for _, d, g, s, b, typ, w, l in devs:
            if g in named:
                c[(typ, g)] += w
        return c
    tl, tb = totals(lay_raw), totals(rb)
    diffB = sorted(k for k in set(tl) | set(tb) if abs(tl.get(k, 0) - tb.get(k, 0)) > 0.01)
    sw = lambda devs, t: sum(d[6] for d in devs if d[5] == t)
    print(f"reference B ({len(rb)} devices): gate-width totals over {len(tb)} (type, named gate net) pairs, "
          f"differences {len(diffB)} {diffB[:6]}")
    print(f"total W (lambda): layout n {sw(lay_raw, 'n'):g} p {sw(lay_raw, 'p'):g}; schematic n {sw(rb, 'n'):g} p {sw(rb, 'p'):g}")
    ok = ok and not diffB and sw(lay_raw, "n") == sw(rb, "n") and sw(lay_raw, "p") == sw(rb, "p")
    print(f"LVS {os.path.basename(ext)}: {'MATCH' if ok else 'MISMATCH'}")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
