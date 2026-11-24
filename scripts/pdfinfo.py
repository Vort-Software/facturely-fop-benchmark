"""Page count, fonts (embedded or not) and size of each PDF in one or more folders. Uses pypdf.
usage: python pdfinfo.py <out.csv> <engine>=<folder> [<engine>=<folder> ...]"""
import csv, os, sys
from pypdf import PdfReader

def fonts(reader):
    seen = {}
    for page in reader.pages:
        res = page.get("/Resources")
        if res is None:
            continue
        res = res.get_object()
        fd = res.get("/Font")
        if fd is None:
            continue
        for _, ref in fd.get_object().items():
            f = ref.get_object()
            name = str(f.get("/BaseFont", "?"))
            desc = f.get("/FontDescriptor")
            if desc is None and "/DescendantFonts" in f:
                desc = f["/DescendantFonts"][0].get_object().get("/FontDescriptor")
            emb = False
            if desc is not None:
                d = desc.get_object()
                emb = any(k in d for k in ("/FontFile", "/FontFile2", "/FontFile3"))
            seen[name] = emb
    return seen

rows = []
for arg in sys.argv[2:]:
    eng, folder = arg.split("=", 1)
    for fn in sorted(os.listdir(folder)):
        if not fn.endswith(".pdf"):
            continue
        p = os.path.join(folder, fn)
        try:
            r = PdfReader(p)
            fs = fonts(r)
            rows.append([eng, fn, len(r.pages), os.path.getsize(p),
                         sum(1 for v in fs.values() if v), sum(1 for v in fs.values() if not v),
                         " ".join(sorted(k.split("+")[-1] + ("*" if v else "") for k, v in fs.items()))])
        except Exception as ex:
            rows.append([eng, fn, -1, os.path.getsize(p), 0, 0, "ERROR " + str(ex)])
with open(sys.argv[1], "w", newline="") as fh:
    w = csv.writer(fh)
    w.writerow(["engine", "pdf", "pages", "bytes", "embedded_fonts", "non_embedded_fonts", "fonts (*=embedded)"])
    w.writerows(rows)
