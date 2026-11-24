"""Tables of the published benchmark from the raw timings.

usage:
  python -I scripts/analyze.py data/results.csv              # the published data
  python -I scripts/analyze.py work/results [--csv out.csv]  # a run of run-all.ps1 (folders fop, wks, srv)

Round windows (both are printed; the headline uses the first):
  sequential series : median of the wall times of timed rounds 6-10
  parallel series   : median of the wall times of timed rounds 11-15 (the server GC was still speeding up at round 10)
A round's wall time is the time for the whole list of 53 files ("_wall" rows)."""
import csv, glob, os, re, statistics as st, sys

ENGINES = ["fop-default", "fop-sysfonts", "xmlserver-net8", "xmlserver-net10"]
NAMES = {"fop-default": "FOP 2.10 default (no font embedding)", "fop-sysfonts": "FOP 2.10 sys-fonts (embedded TrueType)",
         "xmlserver-net8": "Facturely.XmlServer .NET 8", "xmlserver-net10": "Facturely.XmlServer .NET 10"}
HEADER = ["engine", "gc", "threads", "round", "file", "ms", "ok", "cpu_load_before"]


def read_run_folder(root):
    rows = []
    for f in sorted(glob.glob(os.path.join(root, "*", "xs-*.csv"))):
        m = re.match(r"xs-(.+?)(-p(\d+))?\.csv$", os.path.basename(f))
        lab, par = m.group(1), int(m.group(3) or 1)
        eng = "fop-default" if lab == "fop" else lab
        sub = os.path.basename(os.path.dirname(f))
        gc = "" if eng.startswith("fop") else sub
        load = ""
        try:
            for line in open(f[:-4] + ".log", encoding="utf-8-sig", errors="replace"):
                if "load_before=" in line:
                    load = line.split("load_before=")[1].split()[0]
        except OSError:
            pass
        for r in csv.DictReader(open(f, encoding="utf-8-sig")):
            rows.append(dict(engine=eng, gc=gc, threads=str(par), round=r["round"], file=r["file"], ms=r["ms"], ok=r["ok"],
                             cpu_load_before=load))
    return rows


def main():
    src = sys.argv[1]
    rows = read_run_folder(src) if os.path.isdir(src) else list(csv.DictReader(open(src, encoding="utf-8-sig")))
    if "--csv" in sys.argv:
        with open(sys.argv[sys.argv.index("--csv") + 1], "w", newline="") as fh:
            w = csv.DictWriter(fh, HEADER, lineterminator="\n")
            w.writeheader()
            w.writerows(rows)
    fails = [r for r in rows if r["ok"] != "1"]
    walls, perfile, loads = {}, {}, {}
    for r in rows:
        if r["round"].startswith("warmup"):
            continue
        key = (r["engine"], r["gc"], int(r["threads"]))
        loads[key] = r["cpu_load_before"]
        if r["file"] == "_wall":
            walls.setdefault(key, {})[int(r["round"])] = float(r["ms"]) / 1000
        elif 6 <= int(r["round"]) <= 10:
            perfile.setdefault(key, {}).setdefault(r["file"], []).append(float(r["ms"]))

    def med(key, lo, hi):
        w = walls.get(key, {})
        v = [w[k] for k in range(lo, hi + 1) if k in w]
        return st.median(v) if v else None

    def cell(key, par, alt=False):
        lo, hi = ((6, 10) if par == 1 else (11, 15))
        if alt:
            lo, hi = ((11, 15) if par == 1 else (6, 10))
        m = med(key, lo, hi)
        return "" if m is None else f"{m:.2f}"

    def table(alt=False):
        out = ["| Mode | FOP default | FOP sys-fonts | XmlServer .NET 8 | XmlServer .NET 10 |", "|---|---:|---:|---:|---:|"]
        for par in (1, 4, 8):
            for gc in ("wks", "srv"):
                name = ("sequential" if par == 1 else f"{par} in parallel") + (", workstation GC" if gc == "wks" else ", server GC")
                c = [cell(("fop-default", "", par), par, alt), cell(("fop-sysfonts", "", par), par, alt),
                     cell(("xmlserver-net8", gc, par), par, alt), cell(("xmlserver-net10", gc, par), par, alt)]
                if par == 1 and gc == "srv":
                    c[0] = c[1] = ""      # FOP has no .NET GC; its sequential numbers are in the row above
                out.append(f"| {name} | " + " | ".join(c) + " |")
        return out

    print("Seconds per pass over the file list (median round wall time).")
    print("Sequential: rounds 6-10; parallel: rounds 11-15.\n")
    print("\n".join(table()))
    print("\nSame data, other window (sequential: rounds 11-15; parallel: rounds 6-10):\n")
    print("\n".join(table(alt=True)))
    print("\nCPU load before each series (%):")
    for k in sorted(loads, key=lambda k: (ENGINES.index(k[0]), k[1], k[2])):
        print(f"  {k[0]:<16} {k[1] or '-':<4} threads {k[2]}: {loads[k]}")
    seq = [k for k in [("fop-default", "", 1), ("fop-sysfonts", "", 1), ("xmlserver-net8", "wks", 1), ("xmlserver-net8", "srv", 1),
                       ("xmlserver-net10", "wks", 1), ("xmlserver-net10", "srv", 1)] if k in perfile]
    if seq:
        print("\nSequential, per-file median of rounds 6-10 (ms):\n")
        print("| File | " + " | ".join(f"{k[0]}{(' ' + k[1]) if k[1] else ''}" for k in seq) + " |")
        print("|---|" + "---:|" * len(seq))
        for f in sorted(perfile[seq[0]]):
            print(f"| {f} | " + " | ".join(f"{st.median(perfile[k][f]):.1f}" for k in seq) + " |")
    print(f"\nFailed conversions: {len(fails)}")


if __name__ == "__main__":
    main()
