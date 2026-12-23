# parkside-charger — Agent Instructions

Under-shelf modular charger rack for Parkside X20V (20 V / 5S Li-ion) battery packs, up to 16 slots (2 rows × 7 slots = 14 physical at 90 mm pitch).

## Repository Map
| Path | Purpose |
|---|---|
| `README.md`, `BOM.md` | Project overview and generated BOM |
| `procurement/tools/bom_data.py`, `gen_bom.py` | Parts source data + generator for `BOM.md` and `procurement/digikey_*.csv` (never edit outputs by hand) |
| `mechanical/parkside_shelf_charger.scad`, `mechanical/stl/` | Parametric OpenSCAD for all printed parts (`part = "..."`); re-export STLs after every parameter change |
| `docs/{mechanical,firmware}.md`, `docs/components/` | Mechanical assembly, firmware strategy, and ESPHome component docs |
| `electronics/electronics.md`, `electronics/pcl_lib.py` | Electronics architecture + project KiCad library (`pcl`: symbols, footprints, MPNs, render colours) |
| `electronics/{slot-board,controller-board}/` | `tools/{design,layout,build}.py`, KiCad 9 projects, `*.glb` 3D models, `fab/`, `img/`, `drc_report.txt` |
| `tools/agent-tools/` | Pinned git submodule (`Gultak/agent-tools`: `kicadgen`, `pcbtools`, `bom/bomgen.py`) |
| `esphome/` | `parkside-charger.yaml`, `slot.yaml`, `components/parkside_charger/`, `tests/sim/` (host C++ simulator) |

## Environment & Build Commands
- Always invoke **`/usr/bin/python3`** (system Python, where `pcbnew` lives — not pyenv/venv).
- Ubuntu 24.04 sandbox setup: `git submodule update --init --recursive && bash tools/agent-tools/env/setup-kicad9.sh` (wired in `.agents/environment.json`). Installs KiCad 9.0.9 + symbol/footprint libs + global lib tables (`~/.config/kicad/9.0/`), `librsvg2-bin`, `python3-{numpy,pil,openpyxl}`, `zip`, `openscad`, `xvfb`. Skip `kicad-packages3d`.
- **PCB builds (`sch | pcb | fab | img`; slot ~5 min, controller ~20 min, can run in parallel):**
  ```bash
  (cd electronics/slot-board && /usr/bin/python3 tools/build.py)
  (cd electronics/controller-board && /usr/bin/python3 tools/build.py)
  ```
  - Quick placement/silkscreen preview without routing: set `KICADGEN_PLACE_ONLY=<out.kicad_pcb>` and export SVG with `kicad-cli pcb export svg --layers F.Cu,F.Mask,F.Silkscreen,Edge.Cuts --exclude-drawing-sheet --page-size-mode 2`.
  - Exact KiCad DRC check (run inside the board folder with real filename so the `pcl` lib table loads):
    `kicad-cli pcb drc --severity-all --schematic-parity -o r.rpt <board>.kicad_pcb`
  - Refactor check (ignore UUIDs/item order): `/usr/bin/python3 tools/agent-tools/pcbtools/boardsig.py old.kicad_pcb new.kicad_pcb` (`--no-fill` hides tiny pour-boundary jitter).
  - Via-in-pad check: `/usr/bin/python3 tools/agent-tools/pcbtools/viainpad.py --allow U1.29 <board>.kicad_pcb`.
- **OpenSCAD headless STL export & interference check:**
  ```bash
  cd mechanical
  xvfb-run -a openscad -D 'part="controller"' -o stl/controller.stl parkside_shelf_charger.scad
  xvfb-run -a openscad -D 'part="controller_lid"' -o stl/controller_lid.stl parkside_shelf_charger.scad
  xvfb-run -a openscad -D 'part="controller_lid_check"' -o /tmp/x.stl parkside_shelf_charger.scad  # MUST be empty
  ```
- **Firmware validation & host simulator:**
  - Config check: `esphome config esphome/parkside-charger.yaml` (in a venv with `esphome`).
  - Simulator (7 scenarios):
    `cd esphome/tests/sim && g++ -std=gnu++20 -O2 -Istubs -I../../components sim.cpp ../../components/parkside_charger/parkside_charger.cpp -o sim && ./sim` (pass `v` for verbose log).
- **BOM regeneration:** Edit `procurement/tools/bom_data.py` and run `/usr/bin/python3 procurement/tools/gen_bom.py`.
- **Sync rule:** Keep `README.md`, `docs/*.md`, `electronics/*.md`, board READMEs, `BOM.md`, DigiKey CSVs, STLs, and this file in sync after changes. Push `tools/agent-tools` changes in `Gultak/agent-tools` first, then bump the submodule here.

## Electronics Architecture (Rev C)
Both boards use JLCPCB 4-layer 1 oz rules (`FAB_RULES = "jlcpcb"`, `COPPER_OZ = 1`, `CORNER_R = 1.5`, `MASK_EDGE_SETBACK = 0.5`, copper 0.6 mm from edge, `ZONE_PAD_CONNECTION = "tht_thermal"`, `RETURN_VIAS`, silkscreen ≥1.0 mm / 0.15 mm stroke, `TP*` test points excluded from order/PCBWay BOMs).
- **Current DRC baseline:** 0 errors, 0 unconnected, 0 parity issues, via-in-pad 0 (except allowed `U1.29` EP thermal vias). Only expected silkscreen warnings remain (slot XT30 overhang, connector outlines over pads, library TP circles 0.14 mm vs 0.15 mm).
- **Silkscreen references:** `REF_FAB_ONLY` keeps `TP*` and controller `J101–J116` off silk; every other part has a 1.0 mm silk reference (`REF_FALLBACK_R` / `REF_POS`).

### Slot Board (72 × 47.5 mm, 4 layers, rev C)
- **ICs:** `LTC4162-LAD` (I²C `0x68`, exposed pad keeps 8× 0.3 mm tented thermal vias with bottom `ROUTE_KEEPOUTS`), `PCA9554` (`0x20`: IO0 microswitch, IO1/2/3 LED R/G/B, IO4 bleed MOSFET, IO5 SMBALERT, IO6 BMS-fault comparator, IO7 spare), `TLV7031` pack-ID comparator (10 k pull-up, 100 k / 4.7 µF filter, 4.55 V ref, placed front-left near `J3`).
- **Protection & power:** `F1` Bel `C1Q 5` (24 V input), `F2` Littelfuse NANO2 `0451005.MRL` (battery side, 300 A @ 32 VDC) — both **deliberately soldered** (Dec 8 decision; slot fuses only open on board fault). `D2` `SZSMF22AT1G` 22 V TVS on BAT after `F2`, `L1` Vishay `IHLP-2525CZ` 6.8 µH (no tracks under `L1`; `L1` silk ref centered on body; `BAT` test point above `L1`, level with `GND`/`BMS`).
- **Bulk caps & bleed:** `C7`/`C8` (BAT) & `C3`/`C4` (VOUT) 10 µF X5R 1206 + `C17`/`C18` (BAT) & `C19`/`C20` (VOUT) 10 µF X7R 1210 (`CL32B106KBJNNNF`) for ≥10 µF under DC bias. `R12 = 10 k` bleed-gate pull-down, `R5 = 100 k`. `R13`/`R14` 100 Ω 2 W axial bleed resistors mounted 2–3 mm off board.
- **Hot loop:** Follows LTC4162 datasheet Fig. 12/13 (`C3` across pins 27/28 → 23/24, `SW` → `L1` behind, `Q2` rotated next to `U1` pin 22; `BOOST`, `INTVCC`, sense lines, `Q2` gate/drain/source are `FIXED_TRACKS`; `NTC` on `In2` & `VCC2P5` on `In1` hop under `U1`).
- **Connectors:** `J1`/`J6` `XT30PW-M/F` (24 V IN/OUT, `y = 36.4`, pin 1 `GND`, pin 2 `+24 V`), `J3` 3-pole 5.0 mm screw terminal (`ID, GND, B+`; ref pinned left of outline), `J2` right-angle JST-XH 4-pin `S4B-XH-A-1` at rear edge `(52.5, 42.5)` (`5V GND SDA SCL`, protrudes through `slot_cover`), `J4` 2-pin switch header, `J5` 4-pin RGB LED header (`INL-5TB4URGB25`: `1 B, 2 R, 3 GND common cathode, 4 G`), `J7` 2-pin external pack NTC header (`1 NTC, 2 GND`; **fit `RT1` or `J7`, not both**).
- **Mechanical constraints:** Screwdriver hole at `(40.5, 25)` must match `pcb_hole` in SCAD; parts keep 2 mm off long edges (`EDGE_KEEP`) for card guides.

### Controller Board (116 × 88 mm, 4 layers, rev C)
- **MCU:** `ESP32-C6` D1-mini module (`xyzroe`, on-board `AMS1117-3.3` SOT-223) in 2× 1×8 female sockets at `(58, 14.6)`, unrotated: antenna overhangs top edge 3.5 mm (`OVERHANG {"U2", "J101".."J104", "J2", "J3"}`, all-layer copper keepout under remaining 2.6 mm), USB-C faces inward with 15 × 9.5 mm `PART_KEEPOUTS` (`usb_wall = false` in SCAD). Use nylon M3 hardware near antenna.
  - GPIOs broken out: `0, 1, 4–7, 16–19, 22, 23`.
  - Map: I²C `SDA/SCL = GPIO22/23`, mux reset `GPIO4`, bus switch `GPIO19`, buzzer `GPIO18`, PSU/bus ADC `GPIO0/1`, NTC `GPIO5`, fan PWM/tach `GPIO6/7`.
  - **Verified power budgets (Dec 9):** 3.3 V worst-case peak ~0.39 A vs 1 A `AMS1117-3.3` (keep any `J6` 3V3 expansion <150 mA); 5 V worst-case peak ~0.90 A (16 slots) / ~0.76 A (10 slots) vs 1 A `TSR 1-2450`.
- **I²C muxes & external RJ45 jacks:** 2× `TCA9548A` (`0x70` slots 1–8, `0x71` slots 9–16), 2.2 k pull-ups (`EXB-38V222JV`) to `5V_SLOT_A`/`5V_SLOT_B`, 50 kHz bus (accounts for ~72 pF ESD diode capacitance). 4× dual-port right-angle shielded RJ45 jacks (`J101–J104`, Amphenol `RJHSE538002`, no magnetics/LEDs, flush with exterior L/R walls: `J101`/`J102` left, `J103`/`J104` right; 2 slots per port using T568B twisted-pair pinout so SDA/SCL never share a pair). `R4`/`R13` 10 k pull-downs on `GPIO18`/`19` override ESP32-C6 reset pull-ups.
- **Power path:** Mean Well `LOP-300-24` PSU into `J1` (`B6P-VH`, pins 1–3 `+V`, 4–6 `−V`, 1:1 with PSU CN2), `F1` 15 A mini blade (`0297015.WXNV`; firmware budget stays 10 A), `SMBJ26A` TVS, `AOD4185` P-MOSFET bus switch (default off; soft-start `C11` 22 nF gate-drain + `C2` 1 µF gate-source to hold off on hot-plug, `R1` 47 k pull-up, `R2` 100 k to `BSS138`, ~4 ms ramp / ~4 A inrush / ~47 ms turn-off τ, `VIA_FIELDS` around `Q1` drain), `TSR 1-2450` 5 V regulator + `D5`/`D6` `B340A` back-feed Schottkys + `D7` freewheeling Schottky.
- **Slot 5 V:** Split across two 0.5 A PTCs (`F3` + `C12` 22 µF → `5V_SLOT_A` 1–8; `F2` + `C7` → `5V_SLOT_B` 9–16). *(Bench-check short trip against TSR 1 A limit; if 5 V sags before tripping, swap to `NANOSMDC035F` 1206.)*
- **Connectors & sensors:** `J2`/`J3` right-angle `XT30PW-F` (OUT A left / OUT B right, flush with exterior case walls), `J7` 4-pin PC fan, `J9` 2-pin JST PH (`+12 V` aux from PSU CN101, 1:1), `J8` 2-pin power LED (330 Ω from 5 V) with **test-bench LED `D4`** (red 0603 Kingbright `APT1608EC`, GaAsP/GaP 2.0/2.5 V matching Lumex case LED, wired straight across `J8` pins sharing `R17`), `J6` 7-pin expansion, `RT1` on-board 10 k B3380 NTC on `GPIO5`.

## Firmware (`esphome/`)
- Target: `esp32-c6-devkitc-1`, `esp-idf`, 4 MB. Substitutions: `room_temperature_entity: sensor.hotpress_temperature_sensor_temperature`, `budget_no_fan: "7.0"`, `budget_with_fan: "10.0"`.
- **Charging & limits:** Modes: `ready` 92 %, `storage` 60 % (after `storage_after_days`, default 14), `100 %` on demand with balancing tail at 4.20 V/cell. Slot NTC window 5–45 °C (`slot.yaml` `ntc_beta: 3435` for `MF52-103`); **LTC4162 JEITA must stay OFF** (`en_jeita` overwrites `charge_current_setting`/`vcharge_setting` every 11 ms). Max **2.0 A per slot**; die-temp formula `n × 0.0215 − 264.4`; bleed pulses at `bleed_duty` (40 % of 10 s, ~0.9 W).
- **Power budget:** Redistributed every 2 s (priority: 100 % requests, then emptiest packs; 0.1 A steps, 0.3 A min; CV slots reserve draw + 0.3 A). 7 A convection; 10 A only after 15 s fan tach confirmation; fan fault (<300 rpm for 10 s) drops budget to 7 A and buzzes.
- **Fan curve:** Off below 100 W and 35 °C; 30–100 % over 100–300 W or 35–45 °C (`ledc` GPIO6 inverted 25 kHz, `pulse_counter` GPIO7 ×0.5).
- **Safety interlock (`set_interlock`, fails safe at boot, suspends all slots before bus off):** Trips on enclosure NTC >45 °C (3 °C hyst) or invalid, HA room temp >36 °C (2 °C hyst) or unknown, or HA disconnected >120 s (overridable via "allow without HA"; `max_ambient_temperature: 50` backstop).

## Mechanics (`mechanical/parkside_shelf_charger.scad`)
- **Parts:** `slot`, `slot_cover`, `slot_end_left`, `slot_end_right`, `gauge`, `end_gauge`, `joint_gauge`, `switch_pins`, `ntc_holder`, `ntc_plunger`, `controller`, `controller_lid`, `controller_lid_check`, `controller_preview`, `controller_closed`, `assembly`, `single`.
- **Measured slot geometry (do not alter without new physical measurements):**
  - Rail: `chan_w = 46.9`, `lip_in = 4.2`, `lip_t = 5.0`, `lip_gap = 5.1`, `rail_len = 64`.
  - Dovetail: `jt_clear = 0.10` per side, `jt_tip = 9` (5→9 mm profile).
  - Pitch: 90 mm; slot module 132 mm deep × 44 mm tall; 7 slots per 63.0 cm row (`slot_end_left` + 5× `slot` + `slot_end_right`).
  - Contacts: 6.3 mm FASTON male crimp tabs glued into pockets (`lance_window = false`; `tab_w = 6.2`, `tab_t = 0.7`, `tab_flat = 14`, `contact_x = [-12, -4, 4, 12]` for `+, ID, T (unused — fixed resistor on packs), −`, `contact_z = 5.5`, `contact_len = 9.0`, `cblock_ch = 0.8`, `ear_w = 8.0` unverified).
  - Microswitch (`D2F-01L`, Dec 8 redesign): mounted flat under the plate (`2 × M2 × 10`, lever facing wall) actuated by a printed T-pin (`switch_pins`, channel at `sw_x = -17`). Measured from hole center: free `8.0`, click `7.0` (`sw_op`), pressed `5.0`, inner edge `4.3` (`sw_face`), body `13 × 5.8`, hole-to-end `3.2`; `pin_p = 2.5` (2.0 mm travel; `switch_pins` prints ±0.5 mm spare heads). Cover tongue is 3 pieces: `x −27…−17.5`, `1.5…6.5`, `17.5…27`.
  - Pack NTC holder (Dec 10, `N-S1` resolved): printed tube (`ntc_holder`) screwed to bay cover front face (`2 × M2 × 6`) with sprung plunger (`ntc_plunger` + ballpoint pen spring ~5 × 20–25 mm + `MF52-103` 10k B3435 bead glued flush with thermal epoxy), pressing horizontally on pack front face 14 mm below top, in line with `J7` (~2 mm travel on 2/4 Ah sloped face, ~4.5 mm on 8 Ah vertical face).
  - Cover: rear-first onto XT30 noses (`cov_xt30_x`, `xt30_nose` 10.2 × 5.2, `xt30_gap = 2.6`, `cov_drop = 1.2`) + I²C hole (`cov_i2c` 14.5 × 9), seats in 45° V furrow, 3-piece tongue slot, front corner spring tabs (`tab_back = 10`, `tab_root = 2`).
- **Controller box (122.5 × 195.0 × 50.4 mm):** Closed partition between LV (8 mm standoffs, `ctl_gap_x = 0.85`, `ctl_chan = 4`) and mains PSU (6 mm standoffs) with 14 × 10 mm lead slot; hard-wired M20 gland → Wago 221s + 70 °C NC `KSD301` thermostat in L + Class I PE earth to PSU mounting hole; screwless snap-in lid (6 tapered tabs into blind pockets `snap_skin = 1`, 8 mm pry slots); flush L/R open-top U-cutouts for `2× RJHSE538002` + `1× XT30PW-F` per side closed down onto connector shells by tongue-and-groove lid fins (`fin_groove`); 90/92 mm lid fan on self-tapping screws (`fan_hole_d = 5.2`); front LED `led_pos = [0, 37]`.

## Key Technical Gotchas
- **KiCad 9 API:** `GetDefaultNetclass()`, `GetParentFootprint()`, layer arg on `GetEffectivePolygon(layer)` / `GetWidth(layer)`, `PCB_TEXT`/`PCB_FIELD`, absolute text angles in KiCad 8+, `Q_NMOS_GSD`/`Q_PMOS_GDS` in `Transistor_FET`. Save/reload before zone fill (in-memory fill crashes `pcbnew`).
- **Parity & footprints:** Unused pins require `assign_unconnected_nets`; mounting holes need `in_bom no`; link footprints to symbols via stable `uuid5`; use centred text in generated footprints (left/right text flips at 180°). `F1`/`Q1` bbox courtyard warning is harmless (KiCad DRC is clean).
- **Mechanics:** Always run `controller_lid_check` after any box/lid edit (must render empty). Check new cut-outs against `ctl_snaps()`.
- **Crimps & connectors:** JST `SXH-001T-P0.6N` (LIF) requires insulation OD ≥1.3 mm; JST `SPH` contacts only fit 24–30 AWG.
- **ESPHome YAML:** `sensor:` appears multiple times — match anchors carefully.

## Open Technical Items
- [ ] **PCBWay ordering reminder:** Specify **resin-plugged & capped vias (VIPPO)** (or segmented window-pane paste aperture) on `slot-board` for `U1.29` (12 open thermal vias inside the QFN-28 exposed pad), and confirm `RT1` stays DNP (external pack NTC on `J7`).
- [x] Verify physical dimensions: 22 AWG cable OD, spade tab `ear_w`, Lumex LED `led_cut`/`led_panel_t`, fan screws, `xt30_nose` (`[10.2, 5.2, 0]`, no chamfer), `xt30_gap` (`2.6`, flush on PCB) — all verified Dec 15.
- [ ] Test-print updated `end_gauge` (includes switch pin channel + `contact_len = 9.0`), `joint_gauge` (`jt_clear = 0.10`, `jt_tip = 9`), `switch_pins`, and `ntc_holder`/`ntc_plunger`.
- [ ] Bench-test `N-C2` (`Q1` temp at full 10 A budget), controller 5 V `F2`/`F3` short trip behavior (`NANOSMDC035F` fallback if 5 V sags), and `D5`/`D6` USB-C/TSR back-feed isolation.
- [ ] Current-limited hardware bring-up (see `docs/firmware.md` bring-up checklist; first real ESPHome 2026.11.3 / ESP-IDF 5.5.6 ESP32-C6 compile passed with all 16 slots: RAM 38.9 %, Flash 61.1 %).
