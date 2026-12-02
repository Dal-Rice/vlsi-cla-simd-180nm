#!/usr/bin/env python3
"""flat .ext -> spice subckt (magic's own ext2spice drops every fet on this build)
usage: python3 ext2sp.py <dir> <cell> [--pex]     --pex adds all extracted caps (no R)
"""
import re
import shlex
import sys

MODEL = {"nfet": "CMOSN", "pfet": "CMOSP"}
GLOBAL = {"Gnd!": "GND", "Vdd!": "VDD"}


def name(n):
    n = GLOBAL.get(n, n)
    return re.sub(r"[^A-Za-z0-9_]", "_", n).strip("_")


def ports_from_mag(fn):
    ports, last = [], None
    for line in open(fn):
        t = line.split()
        if t and t[0] == "rlabel":
            last = t[-1]
        elif t and t[0] == "port" and last:
            ports.append((last, t[-1]))
            last = None
    order = {"input": 0, "output": 1}
    rails = [p for p, _ in ports if p in ("VDD", "GND")]
    sig = sorted([pd for pd in ports if pd[0] not in ("VDD", "GND")], key=lambda pd: order.get(pd[1], 2))
    return [p for p, _ in sig] + sorted(rails, reverse=True)


def main():
    d, cell = sys.argv[1], sys.argv[2]
    pex = "--pex" in sys.argv
    lam, cscale = None, 1.0
    fets, ccap, gcap = [], [], {}
    for line in open(f"{d}/{cell}.ext"):
        t = shlex.split(line)
        if not t:
            continue
        if t[0] == "scale":
            cscale, lam = float(t[2]), float(t[3]) * 0.01        # um per unit
        elif t[0] == "node":
            gcap[name(t[1])] = float(t[3]) * cscale
        elif t[0] == "cap":
            ccap.append((name(t[1]), name(t[2]), float(t[3]) * cscale))
        elif t[0] == "fet":
            typ, perim, sub, gate = t[1], int(t[7]), name(t[8]), name(t[9])
            terms = t[12:]
            sd = [(name(terms[i]), int(terms[i + 1]), terms[i + 2]) for i in range(0, len(terms), 3)]
            if len(sd) != 2:
                sys.exit(f"{cell}: fet with {len(sd)} S/D terminals: {line}")
            w = sum(s[1] for s in sd) / 2.0
            ap = [tuple(int(v) for v in s[2].split(",")) for s in sd]
            fets.append((typ, sd[0][0], gate, sd[1][0], sub, w, perim / 2.0 - w, ap))
    ports = ports_from_mag(f"{d}/{cell}.mag")
    out = [f"* {cell}: extracted from layout (ext2sp.py{' --pex' if pex else ''}), lambda = {lam} um",
           f".subckt {cell} {' '.join(ports)}"]
    for i, (typ, dn, g, s, b, w, l, ap) in enumerate(fets):
        out.append(f"M{i} {dn} {g} {s} {b} {MODEL[typ]} w={w*lam:.4g}u l={l*lam:.4g}u "
                   f"ad={ap[0][0]*lam*lam:.6g}p pd={ap[0][1]*lam:.6g}u "
                   f"as={ap[1][0]*lam*lam:.6g}p ps={ap[1][1]*lam:.6g}u   $ {typ} W={w:g} L={l:g}")
    if pex:
        k = 0
        for n, c in gcap.items():
            if c > 0 and n != "GND":
                out.append(f"C{k} {n} GND {c:.6g}a")
                k += 1
        for a, b, c in ccap:
            if c > 0 and a != b:
                out.append(f"C{k} {a} {b} {c:.6g}a")
                k += 1
    out.append(".ends")
    fn = f"{d}/{cell}{'_pex' if pex else ''}.spice"
    open(fn, "w").write("\n".join(out) + "\n")
    print(f"wrote {fn}: {len(fets)} devices")


if __name__ == "__main__":
    main()
