# ════════════════════════════════════════════════════════════════
#  FEAScript Blog
#  Finite Element Simulation in JavaScript
#  https://blog.feascript.com
#  CC BY 4.0 License © 2025–2027 FEAScript
# ════════════════════════════════════════════════════════════════

"""Draw front.svg from front.dat: python3 front.py

Needs figure_style.py of FEAScript-website, in a folder next to this repository.
"""
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parents[3] / "FEAScript-website" / "scripts"))
from figure_style import *
N, M = 20, 41
after = {}
for l in (HERE / "front.dat").read_text().splitlines():
    if l.startswith("#"):
        continue
    v = list(map(int, l.split())); assert len(v) == 2 + v[1]
    after[v[0]] = v[2:]
xy = lambda n: ((n-1)//M/(M-1), (n-1) % M/(M-1))
W, GAP, X0, Y0 = 220, 30, 15, 262
body = ['<rect x="0" y="0" width="750" height="330" fill="#fff"/>']
for p, e in enumerate((90, 210, 330)):
    fr = Frame(X0+p*(W+GAP), Y0, W)
    front = set(after[e])
    col, row = divmod(e, N)
    touched = {(2*c+a)*M+2*r+b+1 for k in range(e) for c, r in [divmod(k, N)] for a in range(3) for b in range(3)}
    done = touched - front
    assert front <= touched
    pts = [(0,0),(0,1),(col/N,1),(col/N,row/N),((col+1)/N,row/N),((col+1)/N,0)]
    body.append('<polygon points="%s" fill="#f6efd9"/>' % " ".join("%s,%s" % tuple(map(fmt, fr(*q))) for q in pts))
    body += structured_mesh(fr, 1, 1, N, N)[1:]
    body.append(rectangle(fr, 1, 1, filled=False))
    for n in sorted(done):
        x, y = fr(*xy(n)); body.append(f'<circle cx="{fmt(x)}" cy="{fmt(y)}" r="0.9" fill="#666"/>')
    for n in sorted(front):
        x, y = fr(*xy(n)); body.append(f'<circle cx="{fmt(x)}" cy="{fmt(y)}" r="2.6" fill="#d4aa00"/>')
    body.append(text(X0+p*(W+GAP)+W/2, 28, f"{e} of 400 elements", 13))
    body.append(text(X0+p*(W+GAP)+W/2, Y0+22, f"{len(front)} open, {len(done):,} done", 13, "#666"))
y = 314
for x, r, c, t in ((150, 3.2, "#d4aa00", "In the front"), (290, 1.4, "#666", "Eliminated")):
    body += [f'<circle cx="{x}" cy="{y-4}" r="{r}" fill="{c}"/>', text(x+10, y, t, 13, anchor="start")]
body += [f'<rect x="418" y="{y-10}" width="12" height="12" fill="#f6efd9" stroke="#000" stroke-width="0.6"/>', text(438, y, "Elements added so far", 13, anchor="start")]
(HERE / "front.svg").write_text(svg(750, 330, body, "The front of the 20 x 20 mesh, from the node lists of frontal.f"))
