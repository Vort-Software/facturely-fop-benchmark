"""Tables for the 2026-11-28 re-measurement (bench-2811.ps1).
usage: python -I analyze-2811.py <results folder> [<XmlServer version label, default 1.0.1> [<tables file name, default tables.md>]]
(the 2026-11-28 run: label 1.0.1-rc.5, tables-2811.md; the 2026-12-11 run: label 1.0.1, tables-1012.md)
Warm: per run the median wall time of rounds 6-10 (sequential) or 11-15 (parallel; the server GC and FOP still speed up
until about round 10); per scenario the median of the runs and the min-max of the runs. Cold: per file the median of the
repetitions, sum over the 53 files; spread = min-max of the per-repetition sums.
Writes the tables file and results.csv (every timing row, columns engine,mode,round,file,ms,ok,rep,cpuload)."""
import csv, glob, os, re, statistics as st, sys
from pypdf import PdfReader

R = sys.argv[1]
VER = sys.argv[2] if len(sys.argv) > 2 else "1.0.1"
TABLES = sys.argv[3] if len(sys.argv) > 3 else "tables.md"
rows_out = []
warm = {}   # (series, par) -> list of (rep, median, walls)
perfile = {}  # series (p1) -> file -> list of per-run medians
for fn in sorted(glob.glob(os.path.join(R, "warm", "*.csv"))):
    m = re.match(r"(.+)-p(\d+)-r(\d+)\.csv$", os.path.basename(fn))
    s, p, rep = m.group(1), int(m.group(2)), int(m.group(3))
    rows = list(csv.DictReader(open(fn, encoding="utf-8-sig")))
    lo, hi = (6, 10) if p == 1 else (11, 15)
    walls = {}
    pf = {}
    for r in rows:
        rows_out.append([s, "warm" if p == 1 else f"parallel{p}", r["round"], r["file"], r["ms"], r["ok"], rep, ""])
        if r["round"].isdigit() and lo <= int(r["round"]) <= hi:
            if r["file"] == "_wall":
                walls[int(r["round"])] = float(r["ms"]) / 1000
            else:
                pf.setdefault(r["file"], []).append(float(r["ms"]))
    fails = sum(1 for r in rows if r["ok"] != "1")
    if not walls:  # short trial runs: every timed round
        walls = {int(r["round"]): float(r["ms"]) / 1000 for r in rows if r["file"] == "_wall" and r["round"].isdigit()}
        for r in rows:
            if r["file"] != "_wall" and r["round"].isdigit():
                pf.setdefault(r["file"], []).append(float(r["ms"]))
    warm.setdefault((s, p), []).append((rep, st.median(walls.values()), [walls[k] for k in sorted(walls)], fails))
    if p == 1:
        for f, v in pf.items():
            perfile.setdefault(s, {}).setdefault(f, []).append(st.median(v))

def pages(d):
    return sum(len(PdfReader(x).pages) for x in glob.glob(os.path.join(d, "*.pdf")))

order = ["fop", "fop-sysfonts", "xs-net8-wks", "xs-net10-wks", "xs-net8-srv", "xs-net10-srv"]
name = {"fop": "FOP 2.10 default (base-14, not embedded)", "fop-sysfonts": "FOP 2.10 sys-fonts (embedded TrueType)",
        "xs-net8-wks": f"XmlServer {VER} net8, workstation GC", "xs-net10-wks": f"XmlServer {VER} net10, workstation GC",
        "xs-net8-srv": f"XmlServer {VER} net8, server GC + DATAS", "xs-net10-srv": f"XmlServer {VER} net10, server GC + DATAS",
        "xs-net10-srv-cold": "", "xp": "Facturely engine CLI XP.exe (.NET Framework 4.8.1 x86, same commit)"}
out = []
pars = sorted({p for _, p in warm})
pg = {s: pages(os.path.join(R, "warm", f"out-{s}-p1")) for s in order if os.path.isdir(os.path.join(R, "warm", f"out-{s}-p1"))}
summary = {}
for p in pars:
    rr = "6-10" if p == 1 else "11-15"
    out.append(f"\n#### Warm, {'sequential' if p == 1 else f'{p} conversions in parallel'} (seconds per pass over the 53 files; per run the median of rounds {rr})\n")
    out.append("| Engine | Median of runs (s) | Spread of runs (s) | Run medians (s) | Pages / s | vs FOP default | vs FOP sys-fonts | Failed |")
    out.append("|---|---:|---:|---|---:|---:|---:|---:|")
    for s in order:
        if (s, p) not in warm:
            continue
        runs = sorted(warm[(s, p)])
        meds = [x[1] for x in runs]
        m = st.median(meds)
        summary[(s, p)] = (m, min(meds), max(meds))
    for s in order:
        if (s, p) not in summary:
            continue
        m, lo, hi = summary[(s, p)]
        runs = sorted(warm[(s, p)])
        fd = summary.get(("fop", p), (float("nan"),))[0]
        fs = summary.get(("fop-sysfonts", p), (float("nan"),))[0]
        out.append(f"| {name[s]} | {m:.3f} | {lo:.3f}-{hi:.3f} | {', '.join(f'{x[1]:.3f}' for x in runs)} | {pg.get(s, 0) / m:.0f} | "
                   f"{m / fd:.2f} | {m / fs:.2f} | {sum(x[3] for x in runs)} |")
out.append(f"\nPages per pass: " + ", ".join(f"{s} {pg[s]}" for s in pg))

# per file, sequential
labs = [s for s in order if s in perfile]
files = sorted(perfile[labs[0]])
out.append("\n#### Warm, sequential, per file (ms; median over the runs of the per-run median of rounds 6-10)\n")
out.append("| File | " + " | ".join(labs) + " |")
out.append("|---|" + "---:|" * len(labs))
for f in files:
    out.append(f"| {f} | " + " | ".join(f"{st.median(perfile[s][f]):.1f}" for s in labs) + " |")
faster = {s: sum(1 for f in files if st.median(perfile[s][f]) < st.median(perfile['fop-sysfonts'][f])) for s in labs if s.startswith('xs')}
fasterd = {s: sum(1 for f in files if st.median(perfile[s][f]) < st.median(perfile['fop'][f])) for s in labs if s.startswith('xs')}
out.append("\nFiles where XmlServer is faster than FOP sys-fonts (sequential): " + ", ".join(f"{s} {n}/53" for s, n in faster.items()))
out.append("Files where XmlServer is faster than FOP default (sequential): " + ", ".join(f"{s} {n}/53" for s, n in fasterd.items()))

# cold
cf = os.path.join(R, "cold.csv")
if os.path.exists(cf):
    crow = list(csv.DictReader(open(cf, encoding="utf-8-sig")))
    for r in crow:
        rows_out.append([r["engine"], "cold", r["round"], r["file"], r["ms"], r["ok"], r["round"], r["cpuload"]])
    engs = []
    for r in crow:
        if r["engine"] not in engs:
            engs.append(r["engine"])
    per = {}
    for r in crow:
        per.setdefault(r["engine"], {}).setdefault(r["file"], {})[int(r["round"])] = float(r["ms"])
    out.append("\n#### Cold CLI: one process per file (sum over 53 files of the per-file median of the repetitions)\n")
    out.append("| Engine | Sum of per-file medians (s) | Per-repetition sums (s) | Median file (ms) | vs FOP default | vs FOP sys-fonts | Failed |")
    out.append("|---|---:|---|---:|---:|---:|---:|")
    tot = {}
    for e in engs:
        tot[e] = sum(st.median(v.values()) for v in per[e].values()) / 1000
    for e in engs:
        reps = sorted({k for v in per[e].values() for k in v})
        sums = [sum(v[k] for v in per[e].values() if k in v) / 1000 for k in reps]
        medf = st.median(st.median(v.values()) for v in per[e].values())
        fails = sum(1 for r in crow if r["engine"] == e and r["ok"] != "1")
        out.append(f"| {e} | {tot[e]:.1f} | {', '.join(f'{x:.1f}' for x in sums)} | {medf:.0f} | {tot[e] / tot['fop']:.2f} | {tot[e] / tot['fop-sysfonts']:.2f} | {fails} |")
    out.append("\n| File | " + " | ".join(engs) + " |")
    out.append("|---|" + "---:|" * len(engs))
    for f in sorted(per[engs[0]]):
        out.append(f"| {f} | " + " | ".join(f"{st.median(per[e][f].values()):.0f}" for e in engs) + " |")

with open(os.path.join(R, "results.csv"), "w", newline="") as fh:
    w = csv.writer(fh)
    w.writerow(["engine", "mode", "round", "file", "ms", "ok", "rep", "cpuload"])
    w.writerows(rows_out)
open(os.path.join(R, TABLES), "w", encoding="utf-8").write("\n".join(out) + "\n")
print("\n".join(l for l in out if not l.startswith("| advanced") and not l.startswith("| basic") and not re.match(r"\| [a-z_]+/", l)))
