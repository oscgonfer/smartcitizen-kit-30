# Layout status — COMPLETE (4-layer)

## Done (2026-07-20)
- **4-layer board** (F.Cu / In1.Cu / In2.Cu / B.Cu, GND pour on all four),
  100x100 mm. Went 4-layer because the e-ink FPC + bias-supply corner could
  not be fully grounded on 2-layer (C533 stuck); no 2-layer contest rule.
- **Fully routed: 193/193 nets, 0 DRC violations.**
- **Every ground connected** — flood-fill confirms no unconnected pads;
  C533 (and all e-ink bias grounds) land on the plane. The only leftover DRC
  items are 12 cosmetic isolated-copper pour slivers (no pads, harmless).
- Rules: track 0.15 / clearance 0.127 / via 0.6 / drill 0.3mm.
- Seeed Fusion logo on B.SilkS. 21700 protection (DW01A/FS8205A) intact.

## Seeed Fusion order settings
- **No. of Layers: 4 layers**  (the big change from before)
- Minimum Drill Hole Size: **0.3 mm**
- Trace Width / Spacing: **5/5 mil** (board uses 0.127 mm spacing in tight spots)
- 100x100 mm, 1.6 mm, HASL, 1oz — defaults fine.

## Order files (hardware/SCK30/fab/)
- Gerber field (zip/rar): **SCK30-gerbers.zip** (now includes In1/In2 layers)
- Assembly field (zip): **SCK30-assembly.zip** (CPL + assembly drawings + 3D)
- BOM field (csv): **SCK30-BOM-seeed.csv** (Designator/MPN/Qty/Link; Wio-SX1262
  uses Seeed SKU 114993390)
- Pick & place: **SCK30-CPL-seeed.csv**

## Before ordering
- Verify BOM MPNs (U402 LDO is a TBD part choice; confirm flash/USB-C variants).
- Confirm Keystone 1121 21700 holder peg stagger vs the physical part.
- Optional: clean the 12 cosmetic GND pour slivers in the GUI (not required).
