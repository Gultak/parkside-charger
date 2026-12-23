# Controller board (KiCad 9)

The controller board is the hub of the charger. It holds the **xyzroe ESP32-C6 D1** in female Dupont headers,
switches the 24 V for the slot chains, and runs one I²C channel to each of up to **16 slots**.
**116 × 88 mm (rev C), 4 layers** (In1/In2 = GND), all parts on one side.

| 3D Top | 3D Bottom |
|---|---|
| [![3D top view](img/pcb_3d_top.png)](https://gultak.github.io/parkside-charger/?board=controller) | [![3D bottom view](img/pcb_3d_bottom.png)](https://gultak.github.io/parkside-charger/?board=controller&view=bottom) |
| **Top (parts side) with silkscreen** | **Bottom copper** |
| ![Top side with silkscreen](img/pcb_top_silkscreen.png) | ![Bottom copper, coloured by net](img/pcb_bottom.png) |
| **Inner layer 1** (In1) | **Inner layer 2** (In2) |
| ![Inner layer 1](img/pcb_inner1.png) | ![Inner layer 2](img/pcb_inner2.png) |

Interactive 3D viewer: **[Open in browser](https://gultak.github.io/parkside-charger/?board=controller)** · Download: [`controller_board.glb`](controller_board.glb)

**Why 4 layers?** This board has no switching converter (the 5 V regulator is a module), so
2 layers would do. It uses 4 because the 32 slot I²C lines fan out from two TSSOP muxes on a
compact board: with GND planes inside, they route on the outer layers without stitching a
ground pour around them, and the 24 V band stays separate. The extra cost is small.

| File | |
|---|---|
| `controller_board.kicad_pro / .kicad_sch / .kicad_pcb` | KiCad 9 project |
| `controller_board.kicad_dru` | Custom DRC rules: JLCPCB (labtroll/KiCad-DesignRules) + thermal spokes, generated |
| `pcl.kicad_sym`, `pcl.pretty/` | Custom symbols and the ESP32-C6 D1 socket footprint (holes from the module's own drill file) |
| `controller_board_schematic.pdf` | Schematic |
| [`controller_board.glb`](controller_board.glb) | Full-color 3D model (glTF 2.0 binary) |
| `fab/controller_board_gerbers.zip`, `fab/*_bom.csv`, `fab/*_cpl.csv` | Gerbers, BOM and pick-and-place positions |
| `drc_report.txt` | KiCad DRC result |
| `tools/design.py`, `tools/layout.py` | Source: **edit these, then run `/usr/bin/python3 tools/build.py`** |

## Layout and connectors

| Where | What |
|---|---|
| Top edge, centre | **ESP32-C6 D1** in 2 × 1×8 female Dupont headers (holes 1.0 mm, rows 22.86 mm apart). The **antenna end sticks out 3.5 mm over the top edge**; the 2.6 mm strip of it still over the board has **no copper on any layer**. The USB-C points into the board: a 15 × 9.5 mm area in front of it is kept free of parts for the plug (the build checks it), and USB is plugged in with the box lid off |
| Beside the module | Left: **J8** power LED (2-pin) with the onboard bench LED **D4** across it (shares R17), the enclosure NTC **RT1** (10 kΩ, read on IO5), the I²C pull-ups and the buzzer. Right: **J6** expansion (3V3 GND IO5 IO6 IO7 TX RX, vertical), the voltage dividers, **J7** 4-pin PC fan header with its PWM driver, and **J9** (JST PH 2-pin), the +12 V input from the PSU's fan connector CN101, wired 1:1 |
| Left edge (flush outside case) | **J101** (slots 1–4) and **J102** (slots 5–8): 2× dual-port right-angle shielded RJ45 (`RJHSE538002`, no magnetics/LEDs, 2 slots per 8P8C port), plus **J2 OUT A** (`XT30PW-F`, right-angle 24 V output to chain A) |
| Right edge (flush outside case) | **J103** (slots 9–12) and **J104** (slots 13–16): 2× dual-port right-angle shielded RJ45 (`RJHSE538002`), plus **J3 OUT B** (`XT30PW-F`, right-angle 24 V output to chain B) |
| Bottom edge | **J1** 24 V from the PSU (JST B6P-VH, pins 1-3 +V, 4-6 −V, as on the LOP-300 output) → **15 A mini blade fuse** → TVS → AOD4185 bus switch (gate-drain soft start, GPIO19) → **J2 OUT A** (left) and **J3 OUT B** (right). Above Q1: the **TSR 1-2450** 5 V regulator, back-feed blocking Schottkys **D5/D6**, and two 0.5 A PTCs: F3 for 5V_SLOT_A (slots 1–8), F2 for 5V_SLOT_B (slots 9–16) |
| Between module and connectors | 2 × TCA9548A (0x70 for slots 1–8, 0x71 for 9–16), rotated so each pin row faces its connectors, plus 8 × 2.2 kΩ pull-up arrays to 5V_SLOT_A/B (bus at 50 kHz) |
| Inboard of side jacks | 4 × M3 mounting holes at `(24, 4)`, `(92, 4)`, `(24, 84)`, `(92, 84)` |

### RJ45 → 2× Slot Cable Pinout (T568B)

Each of the 8 RJ45 ports carries **2 slots** over standard Cat5e/Cat6 twisted-pair cable (crimped T568B on the RJ45 plug, split to two 4-pin `XHP-4` housings at the slot end). Every striped wire carries an I²C signal and its twisted partner carries power (`GND` or `+5V`) so `SDA` and `SCL` never share a twisted pair:

| RJ45 Pin | T568B Wire Colour | Twisted Pair | Signal | Slot `XHP-4` Pin |
|---|---|---|---|---|
| 1 | White / Orange | Pair 2 (Slot A) | `SDA` (odd slot) | Slot A, Pin 3 |
| 2 | Orange | Pair 2 (Slot A) | `GND` | Slot A, Pin 2 |
| 3 | White / Green | Pair 3 (Slot A) | `SCL` (odd slot) | Slot A, Pin 4 |
| 6 | Green | Pair 3 (Slot A) | `+5V_SLOT` | Slot A, Pin 1 |
| 5 | White / Blue | Pair 1 (Slot B) | `SDA` (even slot) | Slot B, Pin 3 |
| 4 | Blue | Pair 1 (Slot B) | `GND` | Slot B, Pin 2 |
| 7 | White / Brown | Pair 4 (Slot B) | `SCL` (even slot) | Slot B, Pin 4 |
| 8 | Brown | Pair 4 (Slot B) | `+5V_SLOT` | Slot B, Pin 1 |

The 24 V input, the switched 24 V, and the PSU-to-switch section are pours on both outer layers
(fuse 15 A, load budget 10 A).

### Board finish (2026-12-04)

- **ESP32 antenna over the edge:** the module is turned round (antenna to the top edge, USB-C to
  the board centre), see the table. Its pin columns swap sides with it, so the I²C, buzzer and
  ADC lines now cross under the module.
- **No vias on SMD pads** (solder would wick into them). The router keeps every via at least
  0.1 mm off any SMD pad; pins boxed in by their neighbours (resistor-array pins, mux pins) get a
  short stub to a via of their own (`FANOUT` in `layout.py`). The build prints `via-in-pad: 0`.
- **Thermal relief** on all through-hole pads in pours: 4 spokes per layer, 1.0 mm wide on the
  24 V pours (10 A), 0.8 mm on GND, SMD pads solid.
- **Thermal vias around Q1** (bus switch, up to about 1.5 W at 10 A): a 1.2 mm grid of vias round
  its drain tab, joining the top and bottom +24V_SW pours. None sit in the tab itself.
- **GND return vias:** every via of another net has a GND via within 2 mm.
- **Test points** (bare 1.5 mm pads, net name beside each) right of the module: GND, +5V, +3V3,
  SDA, SCL, BUS_EN, MUX_RST.
- **Silkscreen:** board name + revision and the project URL on the top and the bottom; J1 is marked
  "PSU 24V DC".
- **Edges:** 1.5 mm rounded corners; the solder mask stops 0.5 mm short of the edge, copper keeps
  0.6 mm away.

## Assembly notes

- **ESP socket:** solder two 1×8 female Dupont headers (2.54 mm pin sockets) into the U2
  position. Solder male pin headers to the ESP32-C6 D1 (it usually ships with them). Plug the
  module in with the **antenna over the board edge** and the USB-C towards the board centre.
- The silkscreen next to the socket holes shows the module's pin names, so you can check the
  orientation before plugging it in.
- **TSR 1-2450:** fit it upright (SIP-3). The footprint also takes a RECOM R-78E5.0-1.0.

## Before ordering: check these

1. **Review the routing in KiCad.** The custom router routed this board automatically, and
   the KiCad DRC, with the JLCPCB custom rules from
   [labtroll/KiCad-DesignRules](https://github.com/labtroll/KiCad-DesignRules) in
   shows **no errors or unconnected items** and 0 parity issues. What's left: the KiCad library
   test-point circles sit 0.14 mm from their pads (rule 0.15) and expected silkscreen notices on
   overhanging connectors. All silkscreen text is at least 1.0 mm high; `J101–J104` (marked
   `S1-2`..`S15-16`) and `TP1–TP7` (marked by net name) keep their references on F.Fab only.
2. Standard 2.54 mm female headers fit the 1.0 mm holes; no special parts needed.
3. **External connectors:** `J101`/`J102` (slots 1–8) + `J2` (`XT30PW-F`, OUT A) protrude 3.25 mm
   past the left edge, and `J103`/`J104` (slots 9–16) + `J3` (`XT30PW-F`, OUT B) mirror them on the
   right edge so all six sit flush with the exterior case walls. `J1` (VH, from the PSU through the
   partition notch) stays vertical inside the box.
