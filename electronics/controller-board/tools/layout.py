"""Controller board layout. Board coordinates in mm (x right, y down), 112 x 64.

Top edge: ESP32-C6 D1 with its antenna over the board edge (copper-free keepout on the strip
that is still over the board), USB-C pointing into the board, headers left/right of it.
Left / right edges: slot connectors 1-8 / 9-16.  Bottom edge: 24 V power.
"""

PROJECT = "controller_board"
REV = "C"
ROOT_UUID = "6b2d1c1b-8e2f-4d4b-8b58-3a7a4d1c0002"
BW, BH = 112.0, 64.0
EDGE_KEEP = 0.5
GND_VIA_SKIP = {("U3", "12"), ("U3", "21"), ("U4", "12"), ("U4", "2")}   # these get the fixed vias below

ESP_X, ESP_Y = 56.0, 14.6          # header centre; not rotated: antenna end at the top edge. The
# module's antenna end is 18.1 mm from its header centre, so it ends at board y = -3.5, 0.5 mm
# short of the box wall's inside face (4 mm gap): the antenna (module y -18.1 .. -12) sticks out
# 3.5 mm over the edge, its last 2.6 mm are over the board (keepout below). The USB-C mouth
# (+17.88) is at board y 32.5, facing into the board: the area in front of it stays free of
# parts (USB_CLEAR) so a plug fits with the lid off.

# Compact layout (rev B): slot connectors at a 7 mm pitch down both sides, the ESP32 at the
# top centre with the headers beside it, the 24 V power band along the bottom edge.
PLACE = {
    "U2": (ESP_X, ESP_Y, 0),
    # left of the module: mounting hole, enclosure NTC, I2C pull-ups, buzzer
    "H3": (36.5, 4.0, 0), "RT1": (33.0, 12.0, 0), "R18": (33.0, 14.5, 0), "C10": (33.0, 17.0, 0),
    "R9": (36.5, 23.4, 0), "R10": (36.5, 25.2, 0),
    "BZ1": (32.0, 34.5, 0), "Q3": (24.0, 38.0, 0), "R12": (20.5, 40.5, 0), "R13": (20.5, 42.3, 0),
    "D3": (20.5, 44.6, 0),
    # right of the module: mounting hole, expansion header, voltage dividers, mux reset pull-up
    "H4": (79.5, 4.0, 0), "J6": (72.6, 3.0, 0),
    "R7": (77.5, 10.0, 0), "R8": (77.5, 11.8, 0), "C4": (77.5, 13.6, 0),
    "R5": (77.5, 15.6, 0), "R6": (77.5, 17.4, 0), "C3": (77.5, 19.2, 0),
    "R11": (77.5, 21.6, 0),
    # PSU fan header + its PWM driver and tach pull-up, 12 V input pin, power LED header
    "J7": (82.4, 11.0, 0), "Q4": (84.0, 18.1, 0), "R16": (84.0, 21.3, 0),
    "R15": (84.0, 23.0, 0), "R14": (86.8, 17.0, 90), "J9": (94.0, 14.0, 90),
    "J8": (27.0, 9.0, 270), "R17": (27.0, 12.6, 0),   # power LED header, left of the module
    "D4": (25.8, 4.6, 0),   # bench LED across J8 (cathode over J8 pin 2 = GND, anode over pin 1), above the LED label
    # muxes + pull-up packs
    "U3": (25.2, 28.0, 270), "C8": (25.2, 34.0, 0),
    "U4": (86.0, 28.0, 90), "C9": (81.0, 22.4, 0),
    # 24 V power band along the bottom edge (left -> right): PSU in, fuse, bus switch, OUT A, OUT B
    "J1": (17.5, 58.2, 0), "F1": (43.1, 53.4, 0), "D1": (37.5, 45.4, 0), "C1": (28.0, 44.9, 0),
    "Q1": (62.7, 57.4, 0),
    "R1": (48.0, 43.4, 0), "D2": (48.0, 45.8, 0), "C2": (48.0, 48.6, 0),
    "R2": (54.0, 43.4, 0), "Q2": (58.6, 44.8, 0), "R3": (64.0, 43.4, 0), "R4": (64.0, 45.4, 0),
    "C11": (57.5, 49.0, 0),   # gate-drain soft-start cap, between the gate network and Q1
    "D7": (70.5, 49.0, 0),    # freewheeling Schottky on +24V_SW right above Q1/J2
    "J2": (77.0, 58.4, 180), "J3": (92.5, 58.4, 180),
    # 5 V regulator above OUT B + back-feed blocking Schottkys D5 (TSR out) and D6 (ESP 5V in)
    "U1": (80.5, 46.0, 0), "C5": (78.5, 49.6, 0), "C6": (84.5, 49.6, 0), "F2": (91.5, 44.0, 0),
    "D5": (84.5, 37.0, 0), "D6": (71.5, 44.2, 180),
    "C7": (89.5, 49.6, 0), "F3": (91.5, 41.2, 0), "C12": (91.5, 38.6, 0),
    # mounting holes in the bottom corners
    "H1": (5.5, 60.0, 0), "H2": (106.5, 60.0, 0),
}
for i in range(8):
    PLACE[f"J{101 + i}"] = (4.0, 3.5 + 7.0 * i, 0)       # slots 1-8, left edge
    PLACE[f"J{109 + i}"] = (108.0, 4.5 + 7.0 * i, 180)   # slots 9-16, right edge
for n in range(1, 5):                                     # packs for slots 1-8 / 9-16
    PLACE[f"RN{n}"] = (18.5, 7.0 + 14.0 * (n - 1), 0)
    PLACE[f"RN{n + 4}"] = (93.5, 7.0 + 14.0 * (n - 1), 0)

# copper pours: (net, priority, polygon[, layer])
_IN = [(15.0, 51.4), (46.6, 51.4), (46.6, 58.6), (40.2, 58.6), (40.2, 55.3), (27.6, 55.3), (27.6, 61.5),
       (15.0, 61.5)]
_V24 = [(50.0, 51.4), (55.5, 51.4), (55.5, 58.4), (59.3, 58.4), (59.3, 63.0), (50.0, 63.0)]
_SW = [(59.6, 51.4), (90.0, 51.4), (90.0, 61.6), (79.4, 61.6), (79.4, 55.6), (74.6, 55.6), (74.6, 61.6),
       (59.6, 61.6)]
POURS = [("+24V_IN", 2, _IN), ("+24V_IN", 2, _IN, "B"),
         ("+24V", 2, _V24), ("+24V", 2, _V24, "B"),
         ("+24V_SW", 2, _SW), ("+24V_SW", 2, _SW, "B")]
# mux GND pins (pin 12) sit at the end of a busy pin row: reserve their GND via before routing
FIXED_TRACKS = [("GND", "F", 0.3, [(21.625, 25.14), (21.625, 23.4)]),    # U3 (rot 270) pin 12
                ("GND", "F", 0.3, [(89.575, 30.86), (89.575, 32.6)]),    # U4 (rot 90) pin 12
                ("GND", "F", 0.2, [(83.075, 30.86), (83.075, 33.4)]),    # U4 pin 2 (A1), between two signals
                ("GND", "F", 0.2, [(26.875, 30.913), (26.875, 32.7)])]   # U3 pin 21, between two signals
FIXED_VIAS = [("GND", (21.625, 23.4)), ("GND", (89.575, 32.6)), ("GND", (83.075, 33.4)), ("GND", (26.875, 32.7))]
# the ESP module's antenna end overhangs the top edge; no copper (any layer) under the part of the
# antenna that is still over the board (antenna at y = ESP_Y - 18.1 .. - 12, plus 1 mm)
OVERHANG = {"U2"}
KEEPOUTS = [[(ESP_X - 15.0, 0.0), (ESP_X + 15.0, 0.0),
             (ESP_X + 15.0, ESP_Y - 11.0), (ESP_X - 15.0, ESP_Y - 11.0)]]
# USB-C plug in front of the module's mouth (overmold ~12.5 x 6.5 mm, its underside ~11 mm above the
# board): no part in a 15 x 9.5 mm box in front of the mouth, so fingers and the plug get in. Further
# out the plug passes high over the low SMD parts (bus switch). The build checks the box
# (x0, y0, x1, y1, "allowed refs: why").
PART_KEEPOUTS = [(ESP_X - 7.5, ESP_Y + 18.2, ESP_X + 7.5, ESP_Y + 27.7, "U2: USB-C plug of the ESP32 module")]
# thermal relief on through-hole pads in every pour (easier hand soldering); the 24 V pours carry
# up to 10 A through the XT30 / VH pins, so their spokes are wider (4 x 1.0 mm per layer, F + B)
ZONE_PAD_CONNECTION = "tht_thermal"
THERMAL_SPOKE_NET = {"+24V_IN": 1.0, "+24V": 1.0, "+24V_SW": 1.0, "GND": 0.8}
KELVIN = [("Q1", "1", "D2", "2")]
# slot pairs in physical order (outermost connector first), then the shared nets
ROUTE_ORDER_FIRST = [f"S{s}_{l}" for s in (1, 8, 2, 7, 3, 6, 4, 5, 9, 16, 10, 15, 11, 14, 12, 13)
                     for l in ("SDA", "SCL")] + ["SDA", "SCL", "MUX_RST", "+3V3", "+5V_REG", "+5V", "+5V_ESP", "+5V_SLOT_A", "+5V_SLOT_B"]
ROUTE_ORDER_LAST = []

LABELS = [
    ("PARKSIDE CHARGER CONTROLLER rev C 2026-12", ESP_X, 38.0, 0.9),
    ("PSU 24V DC", 21.5, 52.15, 0.8), ("OUT A: +24V GND", 74.5, 62.9, 0.8),
    ("OUT B: +24V GND", 90.0, 62.9, 0.8), ("15 A", 48.1, 50.4, 0.8),
    ("NTC", 33.0, 9.8, 0.8), ("FAN", 86.2, 7.6, 0.8), ("LED", 25.7, 6.4, 0.8),
    ("EXP:3V3 GND IO5 IO6 IO7 TX RX", 85.1, 1.3, 0.8),   # between J6's pin-1 mark and J109
]
# PSU input J1: one "+V"/"-V" over each pin (x of J1's pads), the PSU label above them
LABELS += [(_t, 17.5 + 3.96 * _i, 53.45, 0.8) for _i, _t in enumerate(["+V", "+V", "+V", "-V", "-V", "-V"])]
LABELS.append(("|", 27.4, 53.45, 0.8))   # +V | -V divider; also keeps J1's reference out of the pin-label row
for i in range(8):
    LABELS.append((f"S{1 + i}", 15.1, 3.5 + 7.0 * i + 0.5, 0.9))
    LABELS.append((f"S{9 + i}", 96.6 if i == 0 else 96.35, 4.5 + 7.0 * i + 0.5, 0.9))   # clear of J1xx outlines
LABELS.append(("5V GND SDA SCL", 8.0, 57.2, 0.8))
# J9 (PSU +12 V) sits where the S10 label would go: put that one at the top edge of its connector
LABELS[:] = [(t, x, 8.9, sz) if t == "S10" else (t, x, y, sz) for t, x, y, sz in LABELS]
LABELS.append(("SCL SDA GND 5V", 104.0, 57.2, 0.8))

# ------------------------------------------------------------------ schematic --
TITLE = "Parkside charger - controller board"
COMMENTS = ["ESP32-C6 D1 (Dupont sockets), 2x TCA9548A -> 16 slots, switched 24 V, 5 V regulator",
            "Generated by kicadgen from tools/design.py + tools/layout.py - edit those, not this file"]
PAPER = "A2"
SCH_PLACE = {
    "J1": (30, 50), "F1": (55, 45), "D1": (70, 55), "C1": (82, 55), "Q1": (115, 45),
    "R1": (100, 70), "D2": (112, 75), "C2": (124, 75), "R2": (140, 70), "Q2": (155, 80), "C11": (128, 55), "D7": (145, 45),
    "R3": (172, 82), "R4": (185, 92), "J2": (165, 40), "J3": (185, 40),
    "R5": (205, 45), "R6": (215, 55), "C3": (225, 55), "R7": (240, 45), "R8": (250, 55), "C4": (260, 55),
    "U1": (300, 50), "D5": (315, 42), "D6": (315, 78), "C5": (285, 60), "C6": (325, 60), "F2": (345, 45), "C7": (360, 60), "F3": (345, 75), "C12": (360, 90),
    "U2": (290, 150), "R9": (240, 135), "R10": (250, 135), "R11": (330, 130),
    "BZ1": (380, 140), "Q3": (400, 160), "R12": (370, 165), "R13": (385, 175), "D3": (405, 135),
    "RT1": (430, 50), "R18": (445, 40), "C10": (460, 50), "J6": (500, 50),
    "J7": (430, 90), "J9": (400, 90), "Q4": (455, 100), "R14": (470, 110), "R15": (480, 115), "R16": (445, 80),
    "J8": (500, 90), "R17": (515, 80), "D4": (530, 95),
    "U3": (150, 250), "C8": (115, 210), "U4": (380, 250), "C9": (345, 210),
    "H1": (520, 120), "H2": (535, 120), "H3": (550, 120), "H4": (565, 120),
}
for i in range(8):
    SCH_PLACE[f"J{101 + i}"] = (40, 200 + 22 * i)
    SCH_PLACE[f"J{109 + i}"] = (520, 200 + 22 * i)
for n in range(1, 5):
    SCH_PLACE[f"RN{n}"] = (90, 205 + 44 * (n - 1))
    SCH_PLACE[f"RN{n + 4}"] = (460, 205 + 44 * (n - 1))
SCH_TEXTS = [
    ("24 V INPUT, FUSE, SWITCHED 24 V FOR THE SLOT CHAINS (soft start), SUPPLY SENSING", 20, 25),
    ("5 V REGULATOR", 280, 25), ("HEADERS", 425, 25),
    ("ESP32-C6 D1 IN DUPONT SOCKETS, I2C 3.3 V", 220, 110), ("BUZZER", 365, 110),
    ("SLOTS 1-8: TCA9548A 0x70 + 2.2k PULL-UPS TO 5V_SLOT (level shift)", 20, 185),
    ("SLOTS 9-16: TCA9548A 0x71", 330, 185),
]

# ------------------------------------------- 2026-12-04: board finish (Peter's PCB checklist) --
# test points: 2 columns of 1.5 mm pads right of the ESP32, net name beside each
_TP_NETS = ["GND", "+5V", "+3V3", "SDA", "SCL", "BUS_EN", "MUX_RST"]   # = design.TEST_POINTS
_TP_XY = [(73.5, 27.0), (73.5, 30.5), (73.5, 34.0), (78.5, 27.0), (78.5, 30.5), (78.5, 34.0), (73.5, 37.5)]
for _i, ((_x, _y), _n) in enumerate(zip(_TP_XY, _TP_NETS), 1):
    PLACE[f"TP{_i}"] = (_x, _y, 0)
    LABELS.append((_n, _x, _y + 1.65, 0.8))
    SCH_PLACE[f"TP{_i}"] = (420 + 20 * (_i - 1), 170)
SCH_TEXTS.append(("TEST POINTS", 410, 155))
URL = "github.com/Gultak/parkside-charger"
LABELS.append((URL, ESP_X, 39.7, 0.8))
# board ID and project URL on the bottom too (mirrored, reads from below)
LABELS += [("PARKSIDE CHARGER CONTROLLER rev C 2026-12", 56.0, 36.0, 1.0, "B"), (URL, 56.0, 38.0, 0.8, "B")]
# thermal vias around the bus switch Q1 (AOD4185, up to 10 A): its drain tab (+24V_SW) to the
# B.Cu copy of the pour; they go round the tab, never into it
VIA_FIELDS = [("+24V_SW", (60.2, 53.2, 69.6, 61.2), 1.2)]
CORNER_R = 1.5               # rounded corners
MASK_EDGE_SETBACK = 0.5      # solder mask 0.5 mm back from the edge (no chipping)
FAB_RULES = "jlcpcb"         # JLCPCB custom DRC rules (labtroll/KiCad-DesignRules) in the .kicad_dru; refs + labels >= 1.0 mm
COPPER_OZ = 1                # 1 oz outer copper (JLCPCB 4-layer default)
RETURN_VIAS = True           # GND via next to every signal via
TEARDROPS = True             # KiCad 9 curved teardrops on pads and vias
FIDUCIALS = [(11.5, 60.5), (100.0, 60.5), (30.5, 4.0)]   # 3 asymmetric global fiducials for SMT assembly
VIA_FENCE = (6.0, 2.0)       # perimeter GND stitching via fence (skips ESP32 antenna keepout)
# pads that had their via on the pad before 2026-12-04: they get a stub + via next to the pad
FANOUT = ["C3.2", "C9.2", "R13.2", "R5.1", "R11.1", "R18.1", "U3.24", "R9.1", "R17.1", "RN7.5", "RN2.5", "RN8.5", "RN6.8", "F2.2",
          "RN6.5", "RN5.5", "C7.1", "R3.2", "R4.1", "R3.1", "R13.1", "R12.2", "R12.1", "Q3.3", "R15.1",
          "Q4.1", "R11.2", "RN5.3", "U4.16", "RN6.2", "RN7.1", "RN7.3", "U4.8", "RN8.1", "U4.6", "RN8.4",
          "RN8.3", "RN1.2", "RN1.3", "RN2.1", "RN2.3", "U3.10", "RN3.1", "RN3.4", "RN3.3", "U3.15", "RN4.2",
          "U3.17", "RN5.2", "U4.20", "R10.2", "R7.2", "R8.1", "R5.2", "R6.1"]
# silkscreen designators (Peter, 2026-12-05): the slot connectors are marked S1-S16 and the test
# points with their signal, so no "J101".."J116" / "TPx"; every other part gets a silk reference
REF_FAB_ONLY = ("TP*", "J1??")
REF_FALLBACK_R = 3.0
ROUTE_ATTEMPTS = 10

# 3D: KiCad 9 ships no model for JST B6P-VH, AMASS XT30UPB-F, or our custom ESP32-C6 D1-mini socket
_M3D = "${KIPRJMOD}/../../tools/agent-tools/models3d"
MODEL_SUBST = {
    "J1": f"{_M3D}/JST_VH_B6P-VH_1x06_P3.96mm_Vertical.wrl",
    "J2": f"{_M3D}/AMASS_XT30UPB-F_1x02_P5.0mm_Vertical.wrl",
    "J3": f"{_M3D}/AMASS_XT30UPB-F_1x02_P5.0mm_Vertical.wrl",
    "U2": f"{_M3D}/ESP32_C6_D1_Socket.wrl",
}

