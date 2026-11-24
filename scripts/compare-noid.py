"""Byte comparison of two folders of PDFs with the trailer /ID masked (the /ID is derived per run / per output path).
usage: python -I compare-noid.py <dir A> <dir B>  -> prints per-file differences and a count; also page counts if bytes differ."""
import os, re, sys
from pypdf import PdfReader
a, b = sys.argv[1], sys.argv[2]
same = 0; diff = []
for fn in sorted(os.listdir(a)):
    if not fn.endswith(".pdf"):
        continue
    x = re.sub(rb"/ID \[<[0-9A-F]+> <[0-9A-F]+>\]", b"/ID []", open(os.path.join(a, fn), "rb").read())
    y = re.sub(rb"/ID \[<[0-9A-F]+> <[0-9A-F]+>\]", b"/ID []", open(os.path.join(b, fn), "rb").read())
    if x == y:
        same += 1
    else:
        diff.append((fn, len(PdfReader(os.path.join(a, fn)).pages), len(PdfReader(os.path.join(b, fn)).pages), len(x), len(y)))
for d in diff:
    print("differs:", *d)
print(f"{same} of {same + len(diff)} identical apart from /ID")
