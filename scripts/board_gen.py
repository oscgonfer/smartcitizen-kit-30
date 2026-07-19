#!/usr/bin/env python3
"""Board generator v5: hand-placed anchors + greedy auto-placement of passives
near their cluster anchors with real courtyard collision checking."""
import sys, re, os, math
sys.path.insert(0, "/nix/store/cy3ywvsqb94ypf3jjyds9c1032lprrkg-kicad-base-10.0.4/lib/python3.13/site-packages")
import pcbnew
from pcbnew import VECTOR2I, FromMM, ToMM
os.chdir("/home/paul/workspace/smartcitizen-kit-30/hardware/SCK30")

content = open("netlist.net").read()
comps = {}
for m in re.finditer(r'\(comp\s*\n\s*\(ref "([^"]+)"\)(.*?)(?=\n\s*\(comp\s|\n\s*\(libparts)', content, re.DOTALL):
    ref, body = m.groups()
    fm = re.search(r'\(footprint "([^"]+)"\)', body)
    if fm: comps[ref] = fm.group(1)
nets = {}
nets_text = content[content.index('(nets'):]
for m in re.finditer(r'\(net\s*\n\s*\(code "[^"]*"\)\s*\n\s*\(name "([^"]+)"\)(.*?)(?=\n\t\t\(net\n|\Z)', nets_text, re.DOTALL):
    name, body = m.groups()
    nets[name] = re.findall(r'\(ref "([^"]+)"\)\s*\n\s*\(pin "([^"]+)"\)', body)
pad_net = {}
for name, nodes in nets.items():
    for ref, pad in nodes: pad_net[(ref,pad)] = name

board = pcbnew.BOARD()
ds = board.GetDesignSettings()
ds.m_TrackMinWidth = FromMM(0.25)
ds.m_ViasMinSize = FromMM(0.6)
ds.m_HoleToHoleMin = FromMM(0.25)
ds.m_CopperEdgeClearance = FromMM(0.25)
ds.m_MinThroughDrill = FromMM(0.2)
ds.m_SolderMaskMinWidth = 0
ds.m_HoleClearance = FromMM(0.15)
netinfo = {}
for name in nets:
    ni = pcbnew.NETINFO_ITEM(board, name); board.Add(ni); netinfo[name] = ni

W, H = 100.0, 100.0
FPLIB = os.path.abspath("libraries/SCK30.pretty")

# ---------- anchors: ref -> (x, y, rot). Placed by courtyard CENTER. ----------
ANCH = {
 "U502": (16, 12, 0),      # LoRa module, NW
 "AE501": (38, 2.5, 0),    # BLE antenna top edge
 "U501": (50, 17, 0),      # nRF
 "Y501": (63, 9, 0), "Y502": (63, 25, 0),
 "U504": (72, 25, 0),      # QSPI flash
 "U601": (80.5, 10, 0),      # GPS
 "J601": (90.5, 10.5, 0),     # GPS U.FL corner
 "J301": (92, 27, 270),    # microSD right edge
 "SW101": (66, 34, 0), "SW102": (78, 34, 0),
 "U505": (56, 32, 0),      # RTC
 "BT501": (70, 60, 0),     # coin cell
 "J503": (5, 28, 90),      # USB-C left edge
 "U401": (16, 39, 0), "U402": (16, 48, 0), "U403": (28, 48, 0),
 "J401": (4.5, 43, 90), "J403": (4.5, 55, 90),
 "FB501": (28, 22, 0), "L501": (28, 27, 0), "Q501": (34, 24, 0),
 "J508": (95, 45, 90),     # e-ink FPC right edge
 "J3": (46, 38, 0),
 "J1": (42, 55, 0), "J2": (50, 55, 0),
 "J201": (46, 64.5, 0),
 "J504": (28, 56, 90), "J506": (28, 60.5, 90), "J507": (28, 65, 90),
 "J402": (50, 86, 0),      # 21700 holder
}

CLUSTER = {}
def cl(anchor, *refs):
    for r in refs: CLUSTER[r] = anchor
cl("U501","C511","C512","C513","C514","C515","C516","C517","C518","C519")
cl("Y501","C520","C521"); cl("Y502","C522","C523")
cl("U502","C544","C545"); cl("J503","R520","R521")
cl("U601","C601","C602","R601"); cl("U505","C524")
cl("SW101","R101","C101","D101"); cl("SW102","R102","C102","D102","R103","C103","D103")
cl("U401","D401","D402","D403","D404","R404","R405","R401","R402","R403","C401")
cl("U402","C402"); cl("U403","L401","D405","R406","R407","C403")
cl("Q501","C540","C541","C542","C543","D511","D512","D513","R530","R531")
cl("J508","C530","C531","C532","C533","C534","C535","C536","C537","C538","C539","R532","R533")
cl("J301","R301","R302","R303","R304","R305","R306","C301","C302")
cl("J201","C201","C202"); cl("J1","R1","R2")

placed_boxes = []   # (x1,y1,x2,y2)
EDGE_OK = {"J503","J301","J508","J601","J401","J403"}   # intentional edge overhang
KEEPOUT_OK = {"AE501"}
def overlaps(b, margin=0.25, ref=None):
    for o in placed_boxes:
        if b[0]-margin < o[2] and b[2]+margin > o[0] and b[1]-margin < o[3] and b[3]+margin > o[1]:
            return True
    if ref not in EDGE_OK:
        if b[0] < 1.0 or b[1] < 1.0 or b[2] > W-1.0 or b[3] > H-1.0: return True
    if ref not in KEEPOUT_OK:
        if b[0] < 46 and b[2] > 30 and b[1] < 7:
            return True
    return False

def load_fp(ref):
    lib, name = comps[ref].split(":",1)
    fp = pcbnew.FootprintLoad(FPLIB, name)
    fp.SetReference(ref)
    return fp

def court(fp):
    r = fp.GetCourtyard(pcbnew.F_CrtYd).BBox()
    if r.GetWidth() == 0: r = fp.GetBoundingBox()
    return [ToMM(r.GetLeft()), ToMM(r.GetTop()), ToMM(r.GetRight()), ToMM(r.GetBottom())]

def place_at_center(fp, x, y, rot):
    fp.SetPosition(VECTOR2I(FromMM(x), FromMM(y)))
    fp.SetOrientationDegrees(rot)
    b = court(fp)
    cx, cy = (b[0]+b[2])/2, (b[1]+b[3])/2
    p = fp.GetPosition()
    fp.SetPosition(VECTOR2I(p.x+FromMM(x-cx), p.y+FromMM(y-cy)))
    return court(fp)

# place anchors, assert no overlaps among them
anchor_fail = False
for ref, (x,y,rot) in ANCH.items():
    if ref not in comps and not ref.startswith("H"): continue
    fp = load_fp(ref)
    b = place_at_center(fp, x, y, rot)
    if overlaps(b, 0.2, ref):
        print(f"ANCHOR OVERLAP: {ref} at {b}"); anchor_fail = True
    placed_boxes.append(b)
    for pad in fp.Pads():
        k = (ref, pad.GetNumber())
        if k in pad_net: pad.SetNet(netinfo[pad_net[k]])
    board.Add(fp)

# greedy passives: spiral search around anchor
others = sorted([r for r in comps if r not in ANCH],
                key=lambda r: -1)  # keep stable order
def spiral(cx, cy, step=1.0, rmax=40):
    yield cx, cy
    r = step
    while r <= rmax:
        n = max(8, int(2*math.pi*r/step))
        for i in range(n):
            a = 2*math.pi*i/n
            yield cx + r*math.cos(a), cy + r*math.sin(a)
        r += step
unplaced = []
for ref in others:
    fp = load_fp(ref)
    anchor = CLUSTER.get(ref)
    ax, ay = ANCH[anchor][0], ANCH[anchor][1] if anchor in ANCH else (50, 50)
    if anchor in ANCH:
        ax, ay = ANCH[anchor][0], ANCH[anchor][1]
    else:
        ax, ay = 50, 50
    done = False
    for rot in (0, 90):
        for sx, sy in spiral(ax, ay):
            b = place_at_center(fp, sx, sy, rot)
            if not overlaps(b, 0.25, ref):
                placed_boxes.append(b); done = True; break
        if done: break
    if not done:
        unplaced.append(ref)
        place_at_center(fp, 10, 96, 0)
    for pad in fp.Pads():
        k = (ref, pad.GetNumber())
        if k in pad_net: pad.SetNet(netinfo[pad_net[k]])
    board.Add(fp)
print("unplaced:", unplaced)

# mounting holes
MH = "/nix/store/75lyx1bkk4gahsmic522pal0qp9w69f0-kicad-footprints-0836ca140b/share/kicad/footprints/MountingHole.pretty"
for i,(hx,hy) in enumerate([(3.5,3.5),(96.5,3.5),(3.5,96.5),(96.5,96.5)]):
    fp = pcbnew.FootprintLoad(MH, "MountingHole_3.2mm_M3_DIN965")
    fp.SetReference(f"H{i+1}")
    fp.SetPosition(VECTOR2I(FromMM(hx),FromMM(hy)))
    board.Add(fp)
    b = court(fp); placed_boxes.append(b)

# outline, zones, keepout, silkscreen
def edge(x1,y1,x2,y2):
    s = pcbnew.PCB_SHAPE(board); s.SetShape(pcbnew.SHAPE_T_SEGMENT)
    s.SetStart(VECTOR2I(FromMM(x1),FromMM(y1))); s.SetEnd(VECTOR2I(FromMM(x2),FromMM(y2)))
    s.SetLayer(pcbnew.Edge_Cuts); s.SetWidth(FromMM(0.1)); board.Add(s)
edge(0,0,W,0); edge(W,0,W,H); edge(W,H,0,H); edge(0,H,0,0)
for layer in (pcbnew.F_Cu, pcbnew.B_Cu):
    z = pcbnew.ZONE(board); z.SetLayer(layer); z.SetNet(netinfo["GND"])
    ch = pcbnew.SHAPE_LINE_CHAIN()
    for px,py in [(0.5,0.5),(W-0.5,0.5),(W-0.5,H-0.5),(0.5,H-0.5)]: ch.Append(FromMM(px),FromMM(py))
    ch.SetClosed(True); z.Outline().AddOutline(ch)
    z.SetLocalClearance(FromMM(0.3)); z.SetMinThickness(FromMM(0.25))
    z.SetPadConnection(pcbnew.ZONE_CONNECTION_THERMAL); board.Add(z)
ka = pcbnew.ZONE(board); ka.SetIsRuleArea(True)
ka.SetDoNotAllowZoneFills(True); ka.SetDoNotAllowTracks(True); ka.SetDoNotAllowVias(True)
ka.SetDoNotAllowPads(False)
ls = pcbnew.LSET(); ls.AddLayer(pcbnew.F_Cu); ls.AddLayer(pcbnew.B_Cu); ka.SetLayerSet(ls)
ch = pcbnew.SHAPE_LINE_CHAIN()
for px,py in [(30,0),(46,0),(46,7),(30,7)]: ch.Append(FromMM(px),FromMM(py))
ch.SetClosed(True); ka.Outline().AddOutline(ch); board.Add(ka)
def silk(s,x,y,size=1.5):
    t = pcbnew.PCB_TEXT(board); t.SetText(s)
    t.SetPosition(VECTOR2I(FromMM(x),FromMM(y))); t.SetLayer(pcbnew.F_SilkS)
    t.SetTextSize(VECTOR2I(FromMM(size),FromMM(size))); t.SetTextThickness(FromMM(size*0.15))
    board.Add(t)
silk("Smart Citizen Kit 3.0  v0.1  2026-07", 30, 73, 1.8)
silk("SEEED FUSION LOGO HERE - REQUIRED", 74, 73, 1.5)
silk("smartcitizen.me", 30, 76, 1.2)
pcbnew.SaveBoard("SCK30.kicad_pcb", board)
print("saved", "ANCHOR FAILURES!" if anchor_fail else "anchors clean")
