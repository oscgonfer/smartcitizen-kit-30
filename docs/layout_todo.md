# Layout status

## DONE (2026-07-20) — board is fab-ready
- MDBT50Q module swap + 21700 protection, fully routed (freerouting), then
  ground connectivity completed by hand/maze-router.
- 100x100 mm, 2-layer. **DRC: 0 violations.**
- **Ground: 96 of 97 GND pads on the main plane.** Every decoupling cap and
  component ground is connected. Fixed a real defect where 14 GND pads (module
  decaps C525/526/528/533, D512, e-ink, etc.) were on isolated pour islands —
  bridged with vias + maze-routed tracks; tightened zone clearance 0.3->0.15mm
  so the pour stops fragmenting.
- The single remaining unconnected pad is **U501.2** — a *redundant* module GND
  pin sitting in the antenna keepout. Intentionally left: the module is
  grounded via its other 4 GND pins (1/15/33/55), and routing copper into the
  antenna keepout would degrade RF. (If you want a zero-ratsnest board, add a
  no-connect flag on U501 pin 2 in the schematic.)
- **Seeed Fusion contest logo** ("SEEED PCBA x MESHTASTIC 2026") vectorized and
  placed as filled silk on B.SilkS (mirrored). Contest requirement satisfied.
- Design rules = JLC-realistic: track 0.15, clearance 0.127, via 0.45/0.2,
  drill 0.15, edge 0.2.

## Fab package (hardware/SCK30/fab/)
- **SCK30-gerbers.zip** — all Gerbers + Excellon drill + job (upload this).
- SCK30-pos.csv — pick-and-place (both sides). SCK30-bom.csv — grouped BOM.

## Before ordering — verify
- **Keystone 1121 holder**: footprint matches the catalog (contacts ±38.15mm =
  76.3mm span, two 3.6mm pegs at 55.2mm span, one 2.4mm peg). Confirm the peg
  *stagger orientation* against a physical part / official drawing — the
  keyelco/distributor PDFs were access-gated, so this is the one dimension I
  couldn't independently re-verify.
- 3.3V LDO power-tree decision (docs/open_decisions.md #6).
