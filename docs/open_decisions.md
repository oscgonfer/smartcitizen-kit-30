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

## 4. Onboard sensors vs plug-in only — DECIDED 2026-07-19
Plug-in only, confirmed by Paul. No sensors soldered to the board: the two
Grove I2C ports + the SEN5x connector are the complete sensing interface.
(SEN5x keeps its dedicated connector because it needs 5V + the JST GH
pinout cloned from SCK 2.3; everything else arrives as Grove modules.)
