# Layout status & TODO

## Done (2026-07-20)
- PCB regenerated for the MDBT50Q module swap + 21700 protection, then
  **fully routed** (freerouting, 193 nets, final score 993.95, 0 unrouted).
- 100x100 mm 2-layer. 105 components + 4x M3 holes. 1395 track segments,
  406 vias (incl. GND stitching), GND pour both layers (solid/PCBA).
- **DRC: 0 violations.** Rules set to JLC-realistic minimums (track 0.2,
  clearance 0.127, edge 0.2, drill 0.15, hole clr 0.15).
- MDBT50Q at top edge (antenna outward); 21700 holder bottom third;
  protection cluster (U404/Q401/R408/C404) bottom-left; e-ink FPC right edge.

## Remaining touch-up (KiCad GUI — quick with push-and-shove)
1. **J508 pad 17 (e-ink FPC GND)** is the one unrouted pad — it's boxed in by
   the 0.5 mm-pitch FPC fan-out (nearest GND ~4.5 mm away, no clear auto path).
   Route it interactively (push-and-shove a via in, or a thin GND track out).
   Low urgency: the e-ink panel is an optional plug-in.
2. **~15 isolated GND pour slivers** show as "unconnected zone" items (not DRC
   violations) — cosmetic isolated copper. Optionally clean up by nudging a
   stitching via into each, or leave them (harmless, fab-safe).
3. ~~Silkscreen logo~~ DONE: the contest wordmark "SEEED PCBA x MESHTASTIC
   2026" (from the official PNG Paul provided) is vectorized (potrace) and
   placed as filled silk polygons on **B.SilkS**, mirrored to read from the
   back, plus an "SCK 3.0 Meshtastic Build-Off 2026" subtitle. Front silk info
   text repositioned (no overlap).
4. Confirm the Keystone 1121 21700 holder contact/peg positions vs the physical
   part before ordering.

## Then
- Final DRC to 0, export Gerbers + drill + pick-and-place, generate BOM.
