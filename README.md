# Parkside X20V under-shelf charger, up to 16 slots (ESP32-C6 / ESPHome)

![Assembly preview](docs/img/assembly_rear.png)

The rack screws to the underside of a shelf. Up to 16 Parkside X20V packs slide in from the front
and hang from rails, as they do on a tool. Each slot has its **own CC/CV charger IC**. An
**ESP32-C6 running ESPHome** controls all of them: it charges to a **battery-friendly level**
(92 % "ready", 60 % "storage", 100 % on demand). It reports **presence, charge state,
temperature, internal resistance, estimated capacity, self-discharge and an overall health
verdict** for every slot to Home Assistant.

| Controller board (3D) | Slot board (3D) |
|---|---|
| [![Controller board 3D](electronics/controller-board/img/pcb_3d_top.png)](https://gultak.github.io/parkside-charger/?board=controller) | [![Slot board 3D](electronics/slot-board/img/pcb_3d_top.png)](https://gultak.github.io/parkside-charger/?board=slot) |
| **[Interactive 3D viewer](https://gultak.github.io/parkside-charger/?board=controller)** · [`controller_board.glb`](electronics/controller-board/controller_board.glb) | **[Interactive 3D viewer](https://gultak.github.io/parkside-charger/?board=slot)** · [`slot_board.glb`](electronics/slot-board/slot_board.glb) |

| | |
|---|---|
| Slots | 1–16 printed modules, 90 mm pitch, one per battery. They **slot into each other** with a full-length sliding dovetail. Peter's setup: two rows of 7 = 14 slots (63.0 cm each, with left and right end modules) |
| Slot board | 72 × 47.5 mm, 4 layers. LTC4162-LAD: 5S Li-ion, I²C-programmable 3.81–4.20 V/cell, 0.1–3.2 A (firmware caps it at 2 A), telemetry and battery-resistance measurement. PCA9554 for switch, LED and bleed resistor. **KiCad design + Gerbers in `electronics/slot-board/`** |
| Controller board | 116 × 88 mm, 4 layers. ESP32-C6 D1 in Dupont sockets, 2 × TCA9548A (16 I²C channels) driving 4 × dual-port shielded RJ45 jacks (2 slots/port), switched 24 V to two right-angle XT30 chains, 5 V regulator with back-feed Schottkys, voltage sensing, buzzer. **KiCad design + Gerbers in `electronics/controller-board/`** |
| Wiring | 24 V **daisy-chained** slot to slot with XT30 cables (`XT30PW-M/F` protruding rear of slots and L/R walls of controller; polarised and gendered: OUT → IN only), plus 4 × dual-port RJ45 jacks on the controller (Cat5e/Cat6 T568B splitter cables, 2 slots/port → 4-pin `XHP-4` plugging into right-angle `S4B-XH-A-1` at each slot's rear edge). Every external connector is accessible from outside with zero cable slits |
| Power | Mean Well **LOP-300-24** open-frame PSU with a PWM fan on the lid, built into the controller box in its own mains compartment. The battery-side budget (7 A, 10 A while the fan runs) is shared across the slots |
| Presence | Microswitch per slot, with the pack's BMS signal (ID contact) and voltage as a fallback |
| Safety | Per-slot fuses on both sides, the pack's BMS signal gates charging, slot NTC window 5–45 °C, charge timeout, fault latching, ambient limit, default-off soft-start bus switch, **70 °C thermal cut-out in the AC line** |
| Estimated cost | DigiKey order about €125 for the controller and power supply plus about €29 per slot (€287 for 10), with the remaining parts at hand; PCBs extra ([BOM.md](BOM.md)) |

## Contents

| Path | What |
|---|---|
| `mechanical/parkside_shelf_charger.scad` | Parametric OpenSCAD model: slot module (interlocking), end modules, clip-on bay cover, rail and joint test gauges, controller box |
| `mechanical/stl/` | STLs exported with the measured rail dimensions. Test-fit the gauges first |
| `docs/mechanical.md` | How to measure the pack, test prints, printing, mounting, cabling |
| `electronics/electronics.md` | Architecture, design decisions, pin maps, power budget, safety |
| `electronics/slot-board/` | KiCad 9 project, Gerbers, BOM and pick-and-place for the slot board |
| `electronics/controller-board/` | KiCad 9 project, Gerbers, BOM and pick-and-place for the controller board |
| `tools/agent-tools/` | Submodule [Gultak/agent-tools](https://github.com/Gultak/agent-tools) with the generator (`kicadgen`) that builds both boards from `tools/design.py` + `tools/layout.py` and `electronics/pcl_lib.py`. Run `git submodule update --init` after cloning |
| `AGENTS.md` | Project state, decisions and gotchas for picking the work up in a new session |
| `procurement/` | DigiKey upload CSVs and the BOM generator (`tools/`) |
| `BOM.md` | Bill of materials with rough prices and vendor links (DigiKey Ireland, Amazon.ie) |
| `esphome/` | ESPHome config + external component (`parkside_charger`, `parkside_slot`) |
| `esphome/tests/sim/` | Host simulation of the charging logic (fake LTC4162 + battery model) |
| `docs/firmware.md` | Charging strategy, entities, LED legend, health heuristics, bring-up |

## Using the ESPHome components

`esphome/parkside-charger.yaml` loads the custom components from the local `esphome/components`
folder. To use them from GitHub instead (for example from your Home Assistant ESPHome add-on),
replace the `external_components` block with:

```yaml
external_components:
  - source:
      type: git
      url: https://github.com/Gultak/parkside-charger
      ref: main
      path: esphome/components
    components: [parkside_charger, parkside_slot]
```

## Build order

1. **Check a pack** (electronics.md §2): confirm which contact reads about 10–12 kΩ to B− (the
   BMS/ID line). Charging on B+/B− is confirmed.
2. **Measure the pack and print the gauges**, then adjust the `.scad` parameters until they fit.
   Print one module.
3. **Order the boards:** one controller board, plus a few slot boards to start.
4. **Bring up** the controller, then one slot, with a lab supply (firmware.md, checklist).
5. Test one complete slot end to end. Then build the rest.

## Open items you need to verify

- **Contact height** (`contact_z`) is still an estimate, and the front end/latch pocket are
  copied from a reference holder. Print
  `gauge.stl` and `end_gauge.stl` and test them on a pack before printing full modules.
- **Board review:** a custom router routed both PCBs automatically. They pass KiCad's DRC with no
  errors, but have a look in KiCad before ordering. Each board's README lists what to check.
- **The LTC4162-L register map and scaling** have been checked against the datasheet (Rev A)
  and the Linux driver. Still compare the voltage and current readings with a meter during
  bring-up, because sense-resistor tolerances apply.
