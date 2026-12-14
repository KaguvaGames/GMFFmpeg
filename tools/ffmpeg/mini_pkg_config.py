#!/usr/bin/env python3
"""A tiny pkg-config for build.sh: reads the .pc files in PKG_CONFIG_LIBDIR only (a plain Mac has no pkg-config)."""
import os, re, sys
args = sys.argv[1:]
if "--version" in args: print("0.29.2"); sys.exit(0)
static = "--static" in args
want = {"cflags": "--cflags" in args or "--cflags-only-I" in args, "libs": any(a.startswith("--libs") for a in args)}
text = " ".join(a for a in args if not a.startswith("-"))
reqs = re.findall(r"([A-Za-z0-9_+\-.]+)\s*(?:(>=|<=|=|<|>)\s*([0-9][0-9.]*))?", text)
def load(name):
    for d in os.environ.get("PKG_CONFIG_LIBDIR", "").split(":"):
        p = os.path.join(d, name + ".pc")
        if os.path.exists(p):
            var, f = {}, {}
            for line in open(p):
                line = line.split("#")[0].strip()
                m = re.match(r"([A-Za-z0-9_.]+)\s*=\s*(.*)", line)
                if m: var[m[1]] = re.sub(r"\$\{(\w+)\}", lambda k: var.get(k[1], ""), m[2]); continue
                m = re.match(r"([A-Za-z.]+)\s*:\s*(.*)", line)
                if m: f[m[1]] = re.sub(r"\$\{(\w+)\}", lambda k: var.get(k[1], ""), m[2])
            return var, f
    return None
def ver(v): return [int(x) for x in re.findall(r"\d+", v)]
out = []
for name, op, v in reqs:
    r = load(name)
    if r is None: sys.stderr.write("Package %s was not found\n" % name); sys.exit(1)
    var, f = r
    if op:
        a, b = ver(f.get("Version", "0")), ver(v)
        if not {">=": a >= b, "<=": a <= b, "=": a == b, "<": a < b, ">": a > b}[op]: sys.exit(1)
    if "--modversion" in args: out.append(f.get("Version", ""))
    for a in args:
        if a.startswith("--variable="): out.append(var.get(a[11:], ""))
    if want["cflags"]: out.append(f.get("Cflags", ""))
    if want["libs"]: out.append(f.get("Libs", "") + (" " + f.get("Libs.private", "") if static else ""))
s = " ".join(x for x in out if x).strip()
if s: print(s)
