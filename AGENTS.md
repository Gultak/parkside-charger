# parkside-charger — Agent Instructions

Under-shelf modular charger rack for Parkside X20V battery packs (3D-printed OpenSCAD mechanics, KiCad 9 slot & controller PCBs, ESPHome firmware).
**Read [`HANDOFF.md`](HANDOFF.md) first** for complete architecture, board specs, firmware details, gotchas, and open items.

## Environment & Build Commands
- Always run KiCad/kicadgen scripts with **`/usr/bin/python3`** (system Python, where `pcbnew` lives — not pyenv/venv).
- Cloud sandbox setup: `git submodule update --init --recursive && bash tools/agent-tools/env/setup-kicad9.sh` (also wired in `.agents/environment.json`).
- PCB builds (`sch | pcb | fab | img`; slot ~5 min, controller ~20 min, can run in parallel):
  ```bash
  (cd electronics/slot-board && /usr/bin/python3 tools/build.py)
  (cd electronics/controller-board && /usr/bin/python3 tools/build.py)
  ```
- Quick placement preview without routing: set `KICADGEN_PLACE_ONLY=<out.kicad_pcb>`.
- Compare generator/layout refactors by content:
  ```bash
  /usr/bin/python3 tools/agent-tools/pcbtools/boardsig.py old.kicad_pcb new.kicad_pcb
  ```
- OpenSCAD headless STL export: `xvfb-run -a openscad ...` (re-export STLs in `mechanical/stl/` after every parameter change).
- BOM generation: edit `procurement/tools/bom_data.py` and run `/usr/bin/python3 procurement/tools/gen_bom.py` (do not edit `BOM.md` or CSVs by hand).

## Working Conventions
- **Owner & locale:** Based in **Ireland** — DigiKey Ireland (EUR incl. VAT), Amazon.ie, Irish mains (230 V, BS 1362). Never put the owner's personal email address in external requests.
- **Communication style:** Plain, concrete, short. The owner reads board renders and KiCad files directly (has KiCad 9 locally).
- **Git workflow:** Commit directly to `main` and push unless the owner asks for a PR.
- **Keep docs in sync** with every change (`README.md`, `HANDOFF.md`, `docs/*.md`, `electronics/*.md`, `BOM.md`, DigiKey CSVs, and Google Sheets).
- **Shared tooling:** Changes to `tools/agent-tools` go to `Gultak/agent-tools` first, then bump the submodule here.
