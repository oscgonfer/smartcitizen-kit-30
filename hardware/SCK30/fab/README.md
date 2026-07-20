# SCK 3.0 fab package (v0.1, 2026-07-20)

Generated from SCK30.kicad_pcb (2-layer, 100x100 mm). DRC: 0 violations.

- `gerbers/` — RS-274X Gerbers (all layers) + Excellon drill (`SCK30.drl`) + `SCK30-job.gbrjob`.
- `SCK30-pos.csv` — pick-and-place (both sides, mm).
- `SCK30-bom.csv` — BOM grouped by value+footprint.

## Suggested fab (JLCPCB, matches design rules)
2-layer, 1.6 mm, min track/space 0.2/0.127 mm, min drill 0.15 mm, HASL or ENIG.
Seeed Fusion contest logo is on the BACK silkscreen (B.SilkS).

## Before ordering
- Confirm Keystone 1121 21700 holder contact/peg geometry vs the physical part.
- Optional GUI touch-ups (not DRC errors): route J508 pad17 (e-ink FPC GND,
  currently boxed in); clean ~15 cosmetic isolated GND pour slivers.
