# Open Decisions

Items that need a decision (Paul + Óscar) before or during layout. Not
blocking schematic capture — tracked here so they don't get lost before the
July 19 freeze.

## 1. GPS (L76K) block ownership
Reference schematic bundles L76K GPS on the same sheet as LoRa + the
existing Grove port ("Module" sheet), which is Óscar's territory (MCU/radio
core). Our brief also lists GPS as a possible item for Paul's blocks.
- **Status**: undecided.
- **Structural impact**: none — GPS gets its own hierarchical sheet
  (`GPS.kicad_sch`) regardless of who fills it in.

## 2. Existing reference Grove port (5V-domain, level-shifted)
The Tracker L1 Pro reference has one Grove connector on the `5V_OUT` rail
with NMOS level-shifters, flexible GPIO/UART/I2C use — not a plain 3.3V I2C
Grove. Question: does this stay as a third Grove port alongside Paul's two
new 3.3V I2C Grove connectors, or does Óscar drop it from the Module sheet?
- **Status**: undecided.
- **Structural impact**: none — Paul's two new Grove I2C sheets are
  independent of whatever Óscar keeps/drops on the Module sheet.

## 3. Status LED split
Charge/battery LED is wired into Óscar's POWER circuit (driven by charger
IC pins: `Sig_Charging` / `Sig_Charge_Done`). Network-activity LED
(`Mesh_LED` in the reference) sits next to the buttons on the MCU sheet.
Question: keep this split, or pull the charge/battery LED into Paul's
Buttons+LEDs sheet so all indicators live in one place?
- **Status**: undecided. Proceeding with the split-by-origin default:
  Paul draws only the network-activity LED for now.
- **Structural impact**: low — moving the charge LED later is a
  cut/paste between two sheets, not a redesign.

## 5. 21700 cell protection — ADDED 2026-07-20
Dedicated single-cell protection added to the Power sheet: **DW01A** (U404,
SOT-23-6) + **FS8205A** dual N-MOSFET (Q401, SOT-23-6) in the cell's negative
path, with R408 (330Ω, VDD feed) and C404 (100nF, VDD–VSS decoupling). Gives
over-discharge, over-current, and short-circuit protection that the TP4056
(charge-side only) does not. Topology verified in netlist: cell− → FET1 →
FET2 → system GND; DW01A senses full cell voltage + current across the FETs.
- **ACTION (Paul):** at BOM time, confirm the exact JLCPCB DW01A part matches
  KiCad's assumed SOT-23-6 pinout (pin1=OD, 2=CS, 3=OC, 5=VDD, 6=GND). DW01A
  clones from different vendors vary; pick one that matches or adjust the symbol.

## 6. 3.3V LDO power-tree — DECIDED 2026-07-20 (option a)
**RESOLVED:** chose option (a) — feed U402 (AMS1117) from the MT3608 5V boost
rail instead of raw BAT+. Cheapest fix (no new parts, reuses the existing boost
+ LDO), keeps 3.3V regulating as the cell sags. Implemented in Power.kicad_sch
(U402 VIN + C401 relabeled BAT+->5V, PWR_FLAG added on 5V) and rerouted on the
4-layer PCB (DRC clean). Original options kept below for history.


U402 (3.3V LDO) currently takes **BAT+ (raw cell, 3.0–4.2V) directly** as its
input. Any LDO dropping to 3.3V stops regulating once the cell sags near/below
~3.5–3.6V — throwing away a big chunk of usable Li-ion capacity (and an
AMS1117-class 1.1V-dropout part fails almost immediately). The board also has
an MT3608 boost (U403, BAT+ → 5V). Options, Paul to pick:
  (a) Feed the LDO from the 5V boost rail (BAT+ → boost 5V → LDO 3.3V) —
      always regulates, slightly less efficient; small power-tree rewire.
  (b) Replace with a buck-boost to 3.3V (e.g., TPS63020) — best efficiency,
      more BOM/area.
  (c) Keep LDO on BAT+ but accept early cutoff + use a true low-dropout part
      (XC6220, ~300mV) — simplest, worst battery utilization.
Not changed unilaterally since it reshapes the power tree.

## 4. Onboard sensors vs plug-in only — DECIDED 2026-07-19
Plug-in only, confirmed by Paul. No sensors soldered to the board: the two
Grove I2C ports + the SEN5x connector are the complete sensing interface.
(SEN5x keeps its dedicated connector because it needs 5V + the JST GH
pinout cloned from SCK 2.3; everything else arrives as Grove modules.)
