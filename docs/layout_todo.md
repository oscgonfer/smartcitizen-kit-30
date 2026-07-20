# Layout status & TODO

## Done (2026-07-20)
- PCB regenerated for the MDBT50Q module swap + 21700 protection.
  Generator: `scripts/board_gen.py` (reads `netlist.net`, anchor + spiral
  auto-placement with courtyard-collision checks).
- 100x100 mm, 2-layer. 105 components + 4× M3 mounting holes placed.
  **Placement DRC: 0 violations.** All footprints + nets loaded from netlist.
- MDBT50Q module (U501) placed at top edge, integrated antenna toward the
  board edge per Raytac RF guidance; footprint carries its own antenna
  keepout (no manual antenna rule-area needed anymore).
- 21700 holder (J402) reserves the bottom third; coin cell (BT501) center;
  protection cluster (U404 DW01A / Q401 FS8205A / R408 / C404) bottom-left by
  the battery input; e-ink FPC (J508) on the right edge.

## Remaining (needs Paul's machine)
1. **ROUTING** — the board is placed but unrouted (278 ratsnest connections).
   freerouting only runs on Paul's real X display here (see prior sessions),
   so route on your machine: `freerouting` GUI or KiCad's router. Power nets
   (BAT+, CELL-, 5V, +3V3, VBUS_IN, GND) should be widened (~0.4-0.5 mm).
2. **Silkscreen**: two silk strings currently overlap near y=73 (cosmetic,
   placeholder). Replace "SEEED FUSION LOGO HERE - REQUIRED" with the actual
   Seeed Fusion logo artwork before fab (contest-required, disqualifying if
   missing). Reposition the info text so it doesn't collide with the logo.
3. Confirm the 21700 holder (Keystone 1121) contact/peg positions against the
   physical part before ordering.
4. After routing: full DRC to 0, then Gerbers/drill/pick-and-place + BOM.
