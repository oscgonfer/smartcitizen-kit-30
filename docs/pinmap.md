# SCK 3.0 Pin / Net Map

Nets as actually defined in the KiCad schematic (`hardware/SCK30/`), as of the
2026-07-19 schematic freeze. This is the source of truth for what Paul's
sheets emit as global labels — Oscar's RadioCore/Power sheets need to use
**exactly these net names** for the hierarchy to connect automatically
(KiCad ties same-named global labels together project-wide, regardless of
which sheet they're on).

## Nets Paul's sheets expose (need a match on Oscar's side)

| Net name | Type | Defined on | Meaning / notes |
|---|---|---|---|
| `SCL` | I2C clock, 3.3V | GroveI2C (x2 ports), SEN5x | Shared bus. **Deviation from reference**: Tracker L1 Pro's Grove port was 5V-domain/level-shifted GPIO, not a fixed 3.3V I2C bus — this is a new, simpler bus per the brief. |
| `SDA` | I2C data, 3.3V | GroveI2C (x2 ports), SEN5x | Same bus as `SCL`. |
| `5V` | Power, regulated 5V | SEN5x | New net name I chose for the PM sensor's power rail. **Needs Oscar to confirm** this matches whatever his Power sheet's 5V regulator output is actually named — if it's called something else there, rename one side. |
| `nRF_RESET` | GPIO out (active-low, MCU reset) | ButtonsLEDs | Kept the **exact reference name** on purpose so it's a drop-in match if Oscar keeps the same name on his MCU sheet. Circuit is simplified from the reference's 2-transistor conditioning to a plain debounced switch — see `docs/open_decisions.md` history / commit log. |
| `USER_BTN` | GPIO in | ButtonsLEDs | **New net, no reference equivalent** — replaces both the Joystick and Menu_Key blocks per the team's decision to consolidate to 2 buttons. Needs a GPIO pin assignment from Oscar and a corresponding Meshtastic `variant.h` mapping. |
| `Mesh_LED` | GPIO out | ButtonsLEDs | Kept the **exact reference name**. Reference schematic drove this from `Gpio1.01` on the nRF52840 — suggest keeping that assignment unless Oscar has a reason to change it. |
| `LoRa_SCK` / `LoRa_MOSI` / `LoRa_MISO` | SPI bus, 3.3V | microSD, RadioCore | Shared with the Wio-SX1262. Originally drafted as `SPI_SCK/MOSI/MISO` on the microSD sheet; renamed 2026-07-19 to match the reference's `LoRa_*` convention once RadioCore existed to confirm against. |
| `SD_CS` | GPIO out (SPI chip select) | microSD | Dedicated CS line, intentionally separate from the LoRa module's CS per the bus map ("shared bus, separate CS lines"). |
| `+3V3` | Power, 3.3V rail | GroveI2C, ButtonsLEDs, microSD (via power symbol, not a plain net label — see note) | Standard KiCad power-symbol convention; connects project-wide to any other `+3V3` power symbol automatically. |
| `GND` | Power, ground | All sheets | Same power-symbol convention as `+3V3`. |

**Important implementation note for whoever edits these sheets further:**
`+3V3` and `GND` are wired via KiCad **power symbols**, not plain global
labels — do not introduce a plain global label named `3V3` (no `+`) anywhere,
since that would silently create a second, disconnected net rather than
joining the existing rail (this exact mistake happened once during microSD
sheet construction and was caught via ERC + netlist inspection before commit).

## Address map for I2C sensors on the shared `SCL`/`SDA` bus

Per the system architecture bus map — formalized here since it directly
affects which sensors can coexist on `SCL`/`SDA` without an address
collision:

| Sensor | I2C address | Notes |
|---|---|---|
| SCD30 | `0x61` | |
| SCD4x | `0x62` | |
| SEN5x / SEN6x | `0x69` | Connected via the dedicated SEN5x connector, same bus as the two Grove ports. |
| SFA30 | `0x5D` | |
| ADS1115 | `0x48`–`0x4B` (addr-pin selectable) | |

**Two Grove ports sharing one bus means two identical sensor modules WILL
collide** (same fixed address on both). Fine for two *different* sensor
types; not fine for e.g. two SCD4x modules plugged in simultaneously.

## Buttons/LEDs circuit deviations from the reference

- **Reset button**: reference used a 2-transistor (PMOS+NMOS) conditioning
  circuit between the physical button and the MCU reset line. Simplified to
  a standard debounced switch (10kΩ pull-up + 100nF debounce cap + TVS diode)
  per team decision 2026-07-17 — see `docs/open_decisions.md`.
- **User button**: consolidates the reference's separate Joystick and
  Menu_Key blocks into one simple button, per the team's own bus-map table
  listing only "user button, reset button."

## Status update, 2026-07-19: Power and RadioCore drafted by Paul

Since Óscar hadn't started on `Power.kicad_sch` / `RadioCore.kicad_sch` and the
freeze was same-day, Paul drafted both using values captured from the
reference PDF earlier in the session, substituting a few ICs for
well-documented equivalents where exact reference component pinouts weren't
confidently recalled (safety/RF-critical circuits — battery charging, boost
conversion — are exactly where a wrong guess is worse than a flagged
placeholder). **Both sheets need Óscar's review before the design is truly
frozen.** See in-sheet text annotations for the specific deviations.

- Power: TP4056 (Li-ion charger) / AMS1117-3.3 (LDO) / MT3608 (boost, ~5V)
  substituted for the reference's CN3165 / ME6230 / SGM66099. Single shared
  `+3V3` rail instead of the reference's per-subsystem isolated LDOs. No
  power-switch latch circuit (on/off via battery connection instead).
- RadioCore: official KiCad `nRF52840` symbol (Nordic-verified pinout) +
  hand-built Wio-SX1262 module symbol (pinout captured from reference).
  Decoupling values and boost feedback resistors are common/published
  defaults, not transcribed from the reference — flagged in-sheet for
  datasheet verification before fab.

## Open items requiring Oscar's confirmation before layout

1. Review Power.kicad_sch and RadioCore.kicad_sch end to end — Paul drafted these outside his normal scope; treat as an unreviewed first pass, not a final design.
2. GPIO pin assignments for `USER_BTN` and confirmation of `Mesh_LED` = `Gpio1.01` (RadioCore/MCU sheet + Meshtastic `variant.h`).
3. GPS ownership and net names — still undecided, see `docs/open_decisions.md`.
4. Boost regulator feedback network (Power sheet) and any decoupling values on RadioCore — verify against datasheets before fab.

## Update 2026-07-19 (evening): zero-error/zero-warning state

- **SWD header added** (RadioCore `J504`, 1x5 2.54mm: 3V3/SWDIO/SWDCLK/RESET/GND,
  matching the reference's 1x5 approach) — clears the last ERC error.
- **GPS sheet drafted** (L76K per reference pinout): `UART_GPS_TX` (MCU P1.13 →
  GPS RXD), `UART_GPS_RX` (MCU P1.14 ← GPS TXD), +3V3 + decoupling, 10k reset
  pull-up, U.FL antenna (`J601`). Simplified vs reference: no active-antenna
  bias, no reset FET inverter, WAKE_UP/1PPS unconnected. L76K footprint +
  RF matching TBD from Quectel hardware design guide before layout.
- **Antenna terminations**: `AE501` BLE chip-antenna placeholder (footprint TBD
  per Nordic ref design), `J505` U.FL for LoRa (matching network TBD per Seeed
  app note).
- **ERC: 0 errors, 0 warnings. Netlist-verified**: no shorted 2-pin components,
  TEMP/PROG properly separated (they had been accidentally merged), I2C/SPI
  bus membership exactly per the bus map.

## Update 2026-07-19 (night): all footprints real, sourced, and assigned

- **Wio-SX1262**: built from the official Seeed datasheet Figure 9 land pattern
  (12 pads 0.6x2.2 @ 1.27mm; vendored PDF in docs/datasheets/). Datasheet also
  confirmed our symbol pinout is exactly right, that the ANT pad is NC by
  default (antenna plugs into the module's onboard IPEX — board-level LoRa
  U.FL removed), and that RF_SW is an MCU-driven RF-switch control (now wired
  to P0.26 as `LoRa_SW`; add to Meshtastic variant.h).
- **L76K**: footprint per Quectel L76K Hardware Design V1.0 Figure 13
  (18 pads 1.8x0.8 @ 1.1mm; keep 3mm clearance per Quectel note).
- **BLE antenna**: Johanson 2450AT18B100E chip antenna (official KiCad
  footprint) replaces the placeholder.
- **Battery**: board-mounted single **21700** holder, Keystone **1121**
  (through-hole; contacts 1.3mm @ 76.3mm span per catalog K75p30). Replaces
  the JST-PH battery pigtail. Verify NPTH peg stagger against a physical
  part before fab. Solar input remains JST-PH.
- ERC 0/0 maintained; no empty footprints remain anywhere in the project.

## Update 2026-07-19 (late): submission gap-closure additions

Cross-checked against the contest submission (Seeed-Projects/meshtastic-build-off-2026 #19):

- **RTC (submission differentiator)**: DS3231MZ (`U505`, I2C 0x68, SOIC-8) with
  CR2032 backup (`BT501`, Keystone 103). `RTC_INT` -> MCU P1.15. Meshtastic-supported.
- **Analog/aux interface**: `J506` 1x6 header — 3V3, GND, `AUX_ADC0..3`
  (nRF52840 AIN4-7 / P0.28-P0.31) for electrochemical/PID sensors or spare UART/GPIO.
- **Display**: `J3` 1x4 I2C header (GND/3V3/SCL/SDA) for SSD1306-class OLED
  (0x3C, auto-detected by Meshtastic). SPI e-ink stays out (bus occupied).
- **Battery range**: `J403` JST-PH external battery input in parallel with the
  21700 holder (covers 18650 holders / LiPo packs per submission). One battery
  at a time.
- **"QSPI PSRAM"**: kept as QSPI NOR flash (Meshtastic nRF52 has no PSRAM
  support) but upsized to W25Q128 for telemetry buffering. PSRAM belongs to the
  future ESP32-S3 variant. Note: SPI PSRAM (APS6404-class) is SOP-8
  pin-compatible if firmware support ever lands.
- **MPPT solar**: NOT implemented (simple Schottky OR-ing) — documented v0.2 item.

I2C address additions: RTC 0x68, display 0x3C — no collisions with sensor table.

## Update 2026-07-19 (final): e-ink FPC interface + assembly-constraint change

**Constraint change**: hand-solderability requirement DROPPED (Paul: boards will
be PCBA-assembled). This unlocked fine-pitch parts.

**E-ink**: full 2.13" panel FPC interface (`J508`, Hirose FH12-24 0.5mm, GDEY0213B74
pin map) with the complete bias supply cloned verbatim from the Tracker L1 Pro
reference: panel-driven NMOS boost (Q501 CJ2324, gate=pin23/GDR, RESE sense
R530 0.47R=pin22), L501 10uH, +VGH via D511, -VGL charge pump (C543/D512/D513,
B0540W), bypass caps on every rail pin. Panel is optional plug-in - board runs
headless, Meshtastic detects the display when attached (same model as Tracker
L1 vs L1 Pro variants). The 1x8 module header (`J507`) shares the same EINK_*
signals as a dev/breakout alternative. Netlist-verified node-for-node against
the reference; ERC 0/0.
