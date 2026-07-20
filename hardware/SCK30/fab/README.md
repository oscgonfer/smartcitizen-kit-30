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

## Seeed Fusion order files (2026-07-20)
Upload each to its own field in the Seeed Fusion order form:
- **Gerbers**: `SCK30-gerbers.zip`  (Gerber field accepts **zip/rar only**)
- **BOM**: `SCK30-BOM-seeed.csv`  (columns Designator, MPN, Qty, Link — Seeed's required format)
- **Pick & place / CPL**: `SCK30-CPL-seeed.csv`  (Designator, Mid X, Mid Y, Layer, Rotation)

The BOM + CPL together ARE the assembly instructions (they tell the line what
part goes where, and orientation). No separate instructions doc is needed;
put any special notes (e.g. "modules plug in, not assembled") in the order remarks.

### BOM caveats — review MPNs before ordering
- Generic R/C/L/LED rows use a value+package descriptor in the MPN column;
  Seeed's basic-parts matcher usually accepts these, but confirm/select the
  exact basic part per line during the PCBA step.
- Specialty MPNs are best-effort and MUST be verified: U402 LDO is still a
  TBD choice (open_decisions #6); U504 flash (W25Q128 variant), U403 MT3608,
  the USB-C (U262-16xN) variant, and the "12pF*" crystal load caps need
  confirming against the parts you actually buy.
- `SCK30-bom.csv` / `SCK30-pos.csv` (the old KiCad-native files) are kept for
  reference but are NOT the Seeed-format ones.
