# Smart Citizen Kit 3.0

# **Smart Citizen Kit 3.0**

## **Overview**

**The Smart Citizen Kit 3.0** is a fully open, reproducible hardware reference design for deploying **community-operated mesh sensing infrastructure**. It is designed to operate within decentralized networks powered by Meshtastic, enabling resilient sensing deployments independent of centralized connectivity. The design is meant to be deployed indoors or outdoors, 

The design prioritizes **low-power operation, modular sensing, local manufacturability (FabLabs and makerspaces), and long-term field deployment**, while integrating seamlessly with open data infrastructures such as Smart Citizen.

## Bus map

| Bus | Peripherals | Notes |
|---|---|---|
| SPI | SX1262 (LoRa), microSD card | Shared bus, separate CS lines. No screen in this version. |
| I2C | Grove port A, Grove port B, SEN5x/SEN6x connector | Shared bus, 3.3V. See address table below for collision risk. |
| UART | L76K GPS | Ownership (Paul/Óscar) still undecided — see `docs/open_decisions.md`. |
| GPIO | User button, reset button, status LEDs (power/battery, network activity) | |

### I2C address table (candidate sensors)

| Sensor | Address |
|---|---|
| SCD30 | `0x61` |
| SCD4x | `0x62` |
| SEN5x / SEN6x | `0x69` |
| SFA30 | `0x5D` |
| ADS1115 | `0x48`–`0x4B` (addr-pin selectable) |

Two Grove ports share one I2C bus — two sensors of the *same* type plugged
in simultaneously will collide on address. Full pin-level net map (including
naming items that still need cross-team confirmation) is in
[`docs/pinmap.md`](docs/pinmap.md).

## Hardware

KiCad 10 project under `hardware/SCK30/`. Schematic hierarchy: `Power` and
`RadioCore` (Óscar), `GPS` (ownership TBD), `GroveI2C`, `ButtonsLEDs`,
`SEN5x`, `microSD` (Paul). See `docs/pinmap.md` and `docs/open_decisions.md`
for current status and open cross-team items.
