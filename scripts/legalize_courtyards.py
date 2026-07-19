#!/usr/bin/env python3
"""Iterative courtyard-overlap separation. Fixed anchors keep position; movable
parts get pushed apart along the minimal-overlap axis. Respects board bounds."""
import sys
sys.path.insert(0, "/nix/store/cy3ywvsqb94ypf3jjyds9c1032lprrkg-kicad-base-10.0.4/lib/python3.13/site-packages")
import pcbnew
from pcbnew import VECTOR2I, FromMM, ToMM

board = pcbnew.LoadBoard("SCK30.kicad_pcb")
FIXED = {"U501","U502","U601","J503","J508","J301","J402","J401","J403","J601",
         "AE501","H1","H2","H3","H4","BT501","J1","J2","J201","J3","J504","J506","J507",
         "SW101","SW102","U401","U402","U403"}
W, H = 96.0, 72.0
MARGIN = 1.0

fps = {fp.GetReference(): fp for fp in board.GetFootprints()}

def bbox(fp):
    # courtyard if present else footprint bbox
    r = fp.GetCourtyard(pcbnew.F_CrtYd).BBox()
    if r.GetWidth() == 0:
        r = fp.GetBoundingBox()
    return [ToMM(r.GetLeft()), ToMM(r.GetTop()), ToMM(r.GetRight()), ToMM(r.GetBottom())]

for it in range(400):
    moved = 0
    refs = sorted(fps.keys())
    boxes = {r: bbox(fps[r]) for r in refs}
    for i, a in enumerate(refs):
        for b in refs[i+1:]:
            A, B = boxes[a], boxes[b]
            ox = min(A[2],B[2]) - max(A[0],B[0])
            oy = min(A[3],B[3]) - max(A[1],B[1])
            if ox > 0.01 and oy > 0.01:
                # overlap: push along smaller axis
                a_fixed, b_fixed = a in FIXED, b in FIXED
                if a_fixed and b_fixed: continue
                push = (min(ox, oy) + 0.2) * 0.6
                dx = dy = 0
                if ox < oy:
                    dirn = 1 if (A[0]+A[2]) < (B[0]+B[2]) else -1
                    dx = dirn * push
                else:
                    dirn = 1 if (A[1]+A[3]) < (B[1]+B[3]) else -1
                    dy = dirn * push
                # move the movable one (away from the other)
                tgt, sign = (b, 1) if not b_fixed else (a, -1)
                fp = fps[tgt]
                p = fp.GetPosition()
                nx = ToMM(p.x) + sign*dx
                ny = ToMM(p.y) + sign*dy
                bb = boxes[tgt]
                hw = (bb[2]-bb[0])/2; hh = (bb[3]-bb[1])/2
                nx = max(MARGIN+hw, min(W-MARGIN-hw, nx))
                ny = max(MARGIN+hh, min(H-MARGIN-hh, ny))
                fp.SetPosition(VECTOR2I(FromMM(nx), FromMM(ny)))
                boxes[tgt] = bbox(fp)
                moved += 1
    if moved == 0:
        print(f"converged after {it} iterations")
        break
else:
    print("did not fully converge; residual overlaps possible")

pcbnew.SaveBoard("SCK30.kicad_pcb", board)
print("saved")
