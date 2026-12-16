"""Controller board layout. Board coordinates in mm (x right, y down), 116 x 88.

Top edge: ESP32-C6 D1 with its antenna over the board edge (copper-free keepout on the strip
that is still over the board), USB-C pointing into the board, headers left/right of it.
Left edge: J101 (slots 1-4), J102 (slots 5-8) dual-port R/A RJ45 + J2 (24V OUT A, XT30PW-F).
Right edge: J103 (slots 9-12), J104 (slots 13-16) dual-port R/A RJ45 + J3 (24V OUT B, XT30PW-F).
Bottom edge: 24 V PSU input (J1), fuse (F1), bus switch (Q1).
"""

PROJECT = "controller_board"
REV = "C"
ROOT_UUID = "6b2d1c1b-8e2f-4d4b-8b58-3a7a4d1c0002"
BW, BH = 116.0, 88.0
EDGE_KEEP = 0.5
GND_VIA_SKIP = {("U3", "12"), ("U3", "21"), ("U4", "12"), ("U4", "2")}   # these get the fixed vias below

ESP_X, ESP_Y = 58.0, 14.6          # header centre; not rotated: antenna end at the top edge. The
# module's antenna end is 18.1 mm from its header centre, so it ends at board y = -3.5, 0.5 mm
# short of the box wall's inside face (4 mm gap): the antenna (module y -18.1 .. -12) sticks out
# 3.5 mm over the edge, its last 2.6 mm are over the board (keepout below). The USB-C mouth
# (+17.88) is at board y 32.5, facing into the board: the area in front of it stays free of
# parts (USB_CLEAR) so a plug fits with the lid off.

PLACE = {
    "U2": (ESP_X, ESP_Y, 0),
    # 4 mounting holes inboard of the L/R edge connectors
    "H3": (24.0, 4.0, 0), "H4": (92.0, 4.0, 0),
    "H1": (24.0, 84.0, 0), "H2": (92.0, 84.0, 0),
    # left edge: 2x dual-port R/A RJ45 (protrude 3.25 mm past x=0, flush with outer box wall) + XT30PW-F
    "J101": (4.8, 29.0, 90),     # F.Fab x=[-3.25, 12.60], y=[1.39, 33.75]  (top=S1-2, bot=S3-4)
    "J102": (4.8, 65.0, 90),     # F.Fab x=[-3.25, 12.60], y=[37.39, 69.75] (top=S5-6, bot=S7-8)
    "J2":   (10.85, 82.0, 90),   # F.Fab x=[-3.25, 8.70],  y=[72.80, 86.20] (pin1=GND @82.0, pin2=+24V_SW @77.0)
    # right edge: exact mirror of left edge (protrude 3.25 mm past x=116, flush with outer box wall)
    "J103": (111.2, 6.15, 270),  # F.Fab x=[103.40, 119.25], y=[1.40, 33.76]  (top=S9-10, bot=S11-12)
    "J104": (111.2, 42.15, 270), # F.Fab x=[103.40, 119.25], y=[37.40, 69.76] (top=S13-14, bot=S15-16)
    "J3":   (105.15, 77.0, 270), # F.Fab x=[107.30, 119.25], y=[72.80, 86.20] (pin1=GND @77.0, pin2=+24V_SW @82.0)
    # left of the ESP32 module: power LED, enclosure NTC, I2C pull-ups, buzzer
    "J8": (32.5, 9.0, 270), "R17": (32.5, 12.6, 0),
    "D4": (31.3, 4.6, 0),        # bench LED across J8
    "RT1": (38.0, 12.0, 0), "R18": (38.0, 14.5, 0), "C10": (38.0, 17.0, 0),
    "R9": (39.5, 23.4, 0), "R10": (39.5, 25.2, 0),
    "BZ1": (36.0, 50.0, 0), "Q3": (27.0, 50.0, 0), "R12": (27.0, 54.0, 0), "R13": (27.0, 56.0, 0),
    "D3": (27.0, 46.5, 0),
    # right of the ESP32 module: expansion header, voltage dividers, mux reset pull-up, PSU fan + 12V in
    "J6": (74.6, 3.0, 0),
    "R7": (79.5, 10.0, 0), "R8": (79.5, 11.8, 0), "C4": (79.5, 13.6, 0),
    "R5": (79.5, 15.6, 0), "R6": (79.5, 17.4, 0), "C3": (79.5, 19.2, 0),
    "R11": (79.5, 21.6, 0),
    "J7": (84.4, 11.0, 0), "Q4": (85.0, 18.5, 0), "R16": (85.0, 21.8, 0),
    "R15": (85.0, 23.5, 0), "R14": (88.0, 17.5, 90), "J9": (91.5, 20.5, 90),
    # muxes + bypass caps (symmetric left/right between pull-up packs and centre)
    "U3": (28.0, 35.0, 270), "C8": (28.0, 41.5, 0),
    "U4": (88.0, 35.0, 90),  "C9": (88.0, 41.5, 0),
    # 5 V regulator + back-feed Schottkys D5/D6 + per-side 0.5 A PTCs F3 (A) / F2 (B)
    "U1": (78.0, 56.5, 0), "C5": (73.0, 60.5, 0), "C6": (82.5, 60.5, 0),
    "D5": (81.5, 45.5, 0), "D6": (70.0, 45.5, 180),
    "F2": (89.0, 52.0, 0), "C7": (89.0, 56.0, 0),
    "F3": (49.0, 52.0, 0), "C12": (49.0, 56.0, 0),
    # 24 V power band along bottom: PSU IN (J1), 15 A fuse (F1), bus switch (Q1) + gate/soft-start network
    "J1": (33.0, 81.5, 0), "F1": (38.0, 70.0, 0),
    "D1": (44.0, 61.5, 0), "C1": (33.5, 61.5, 0),
    "Q1": (59.5, 72.0, 0),
    "R1": (51.5, 58.5, 0), "D2": (55.5, 61.0, 0), "C2": (55.5, 64.0, 0),
    "R2": (61.5, 58.5, 0), "Q2": (61.5, 61.5, 0), "R3": (66.5, 58.5, 0), "R4": (66.5, 61.0, 0),
    "C11": (56.0, 67.0, 0),   # gate-drain soft-start cap, between gate network and Q1
    "D7": (72.5, 64.5, 0),    # freewheeling Schottky on +24V_SW right above Q1/right bus
}
# pull-up resistor arrays aligned with each RJ45 port
for _i, _y in enumerate((9.7, 25.5, 45.7, 61.5), 1):
    PLACE[f"RN{_i}"] = (18.0, _y, 0)       # slots 1-8 (left)
    PLACE[f"RN{_i + 4}"] = (98.0, _y, 0)   # slots 9-16 (right)

# copper pours: (net, priority, polygon[, layer])
_IN = [(30.5, 68.0), (42.0, 68.0), (42.0, 84.0), (30.5, 84.0)]
_V24 = [(45.5, 68.0), (52.5, 68.0), (52.5, 72.0), (56.5, 72.0), (56.5, 77.5), (45.5, 77.5)]
# +24V_SW: full continuous J2 <-> Q1 <-> J3 bus on B.Cu (leaves F.Cu open for Q1 gate/soft-start & +24V drop),
# plus F.Cu pour over Q1 -> J3 and around J2 pad.
_SW_B = [
    (8.5, 74.5), (14.0, 74.5), (14.0, 63.5), (65.5, 63.5), (65.5, 68.5),
    (101.5, 68.5), (101.5, 79.5), (107.5, 79.5), (107.5, 84.5), (97.5, 84.5),
    (97.5, 74.5), (68.0, 74.5), (68.0, 76.5), (58.0, 76.5), (58.0, 69.0),
    (18.0, 69.0), (18.0, 79.5), (8.5, 79.5),
]
_SW_F_R = [
    (58.0, 68.5), (101.5, 68.5), (101.5, 79.5), (107.5, 79.5), (107.5, 84.5),
    (97.5, 84.5), (97.5, 74.5), (68.0, 74.5), (68.0, 76.5), (58.0, 76.5),
]
_SW_F_L = [(8.5, 74.5), (16.0, 74.5), (16.0, 79.5), (8.5, 79.5)]
POURS = [("+24V_IN", 2, _IN), ("+24V_IN", 2, _IN, "B"),
         ("+24V", 2, _V24), ("+24V", 2, _V24, "B"),
         ("+24V_SW", 2, _SW_F_R), ("+24V_SW", 2, _SW_F_L), ("+24V_SW", 2, _SW_B, "B")]

# mux GND pins sit at busy pin rows: reserve their GND via before routing
# U3 at (28.0, 35.0, 270) = old (25.2, 28.0) + (2.8, 7.0); U4 at (88.0, 35.0, 90) = old (86.0, 28.0) + (2.0, 7.0)
FIXED_TRACKS = [("GND", "F", 0.3, [(24.425, 32.14), (24.425, 30.4)]),    # U3 (rot 270) pin 12
                ("GND", "F", 0.3, [(91.575, 37.86), (91.575, 39.6)]),    # U4 (rot 90) pin 12
                ("GND", "F", 0.2, [(85.075, 37.86), (85.075, 40.4)]),    # U4 pin 2 (A1)
                ("GND", "F", 0.2, [(29.675, 37.913), (29.675, 39.7)])]   # U3 pin 21
FIXED_VIAS = [("GND", (24.425, 30.4)), ("GND", (91.575, 39.6)), ("GND", (85.075, 40.4)), ("GND", (29.675, 39.7))]

# ESP32 antenna overhangs top edge; RJ45s and XT30PW-Fs overhang left/right edges to sit flush with case walls
OVERHANG = {"U2", "J101", "J102", "J103", "J104", "J2", "J3"}
KEEPOUTS = [[(ESP_X - 15.0, 0.0), (ESP_X + 15.0, 0.0),
             (ESP_X + 15.0, ESP_Y - 11.0), (ESP_X - 15.0, ESP_Y - 11.0)]]
PART_KEEPOUTS = [(ESP_X - 7.5, ESP_Y + 18.2, ESP_X + 7.5, ESP_Y + 27.7, "U2: USB-C plug of the ESP32 module")]

# keep routed traces >= 0.3 mm away from the 8x 3.25 mm NPTH locating pegs of J101-J104
_NPTH_PEGS = [
    (2.26, 3.34), (2.26, 31.79), (2.26, 39.34), (2.26, 67.79),
    (113.74, 3.36), (113.74, 31.81), (113.74, 39.36), (113.74, 67.81),
]
ROUTE_KEEPOUTS = [
    (lyr, [(x - 2.0, y - 2.0), (x + 2.0, y - 2.0), (x + 2.0, y + 2.0), (x - 2.0, y + 2.0)])
    for x, y in _NPTH_PEGS for lyr in ("F", "B")
]

ZONE_PAD_CONNECTION = "tht_thermal"
THERMAL_SPOKE_NET = {"+24V_IN": 1.0, "+24V": 1.0, "+24V_SW": 1.0, "GND": 0.8}
KELVIN = [("Q1", "1", "D2", "2")]

ROUTE_ORDER_FIRST = [f"S{s}_{l}" for s in (1, 8, 2, 7, 3, 6, 4, 5, 9, 16, 10, 15, 11, 14, 12, 13)
                     for l in ("SDA", "SCL")] + ["SDA", "SCL", "MUX_RST", "+3V3", "+5V_REG", "+5V", "+5V_ESP", "+5V_SLOT_A", "+5V_SLOT_B"]
ROUTE_ORDER_LAST = []

LABELS = [
    ("PARKSIDE CHARGER CONTROLLER rev C", 74.0, 81.5, 0.9),
    ("PSU 24V DC", 43.0, 77.8, 0.8),
    ("OUT A 24V", 13.0, 70.3, 0.8),
    ("OUT B 24V", 103.0, 70.3, 0.8),
    ("15 A", 43.0, 69.5, 0.8),
    ("NTC", 38.0, 9.8, 0.8), ("FAN", 84.4, 7.6, 0.8), ("LED", 31.2, 6.4, 0.8),
    ("EXP:3V3 GND IO5 IO6 IO7 TX RX", 83.5, 1.3, 0.8),
    # RJ45 port labels (T568B: 2 slots per port)
    ("S1-2", 14.5, 9.7, 0.9), ("S3-4", 14.5, 25.5, 0.9),
    ("S5-6", 14.5, 45.7, 0.9), ("S7-8", 14.5, 61.5, 0.9),
    ("S9-10", 101.5, 9.7, 0.9), ("S11-12", 101.5, 25.5, 0.9),
    ("S13-14", 101.5, 45.7, 0.9), ("S15-16", 101.5, 61.5, 0.9),
]
# PSU input J1: one "+V"/"-V" over each pin (x of J1's pads)
LABELS += [(_t, 33.0 + 3.96 * _i, 79.3, 0.8) for _i, _t in enumerate(["+V", "+V", "+V", "-V", "-V", "-V"])]
LABELS.append(("|", 42.9, 79.3, 0.8))

# ------------------------------------------------------------------ schematic --
TITLE = "Parkside charger - controller board"
COMMENTS = ["ESP32-C6 D1 (Dupont sockets), 2x TCA9548A -> 4x dual RJ45 (16 slots), switched 24 V, 5 V regulator",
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
    "U3": (150, 260), "C8": (115, 210), "U4": (380, 260), "C9": (345, 210),
    "J101": (40, 235), "J102": (40, 325), "J103": (520, 235), "J104": (520, 325),
    "H1": (520, 120), "H2": (535, 120), "H3": (550, 120), "H4": (565, 120),
}
for n in range(1, 5):
    SCH_PLACE[f"RN{n}"] = (95, 205 + 44 * (n - 1))
    SCH_PLACE[f"RN{n + 4}"] = (455, 205 + 44 * (n - 1))
SCH_TEXTS = [
    ("24 V INPUT, FUSE, SWITCHED 24 V FOR THE SLOT CHAINS (soft start), SUPPLY SENSING", 20, 25),
    ("5 V REGULATOR", 280, 25), ("HEADERS", 425, 25),
    ("ESP32-C6 D1 IN DUPONT SOCKETS, I2C 3.3 V", 220, 110), ("BUZZER", 365, 110),
    ("SLOTS 1-8: TCA9548A 0x70 + 2.2k PULL-UPS + 2x DUAL RJ45 (T568B)", 20, 185),
    ("SLOTS 9-16: TCA9548A 0x71 + 2.2k PULL-UPS + 2x DUAL RJ45 (T568B)", 330, 185),
]

# test points: 2 columns of 1.5 mm pads right of the ESP32, net name beside each
_TP_NETS = ["GND", "+5V", "+3V3", "SDA", "SCL", "BUS_EN", "MUX_RST"]   # = design.TEST_POINTS
_TP_XY = [(74.5, 27.0), (74.5, 30.5), (74.5, 34.0), (79.5, 27.0), (79.5, 30.5), (79.5, 34.0), (74.5, 37.5)]
for _i, ((_x, _y), _n) in enumerate(zip(_TP_XY, _TP_NETS), 1):
    PLACE[f"TP{_i}"] = (_x, _y, 0)
    LABELS.append((_n, _x, _y + 1.65, 0.8))
    SCH_PLACE[f"TP{_i}"] = (420 + 20 * (_i - 1), 170)
SCH_TEXTS.append(("TEST POINTS", 410, 155))
URL = "github.com/Gultak/parkside-charger"
LABELS.append((URL, 74.0, 83.5, 0.8))
LABELS += [("PARKSIDE CHARGER CONTROLLER rev C 2026-12", ESP_X, 36.0, 1.0, "B"), (URL, ESP_X, 38.0, 0.8, "B")]

# thermal vias around the bus switch Q1 (AOD4185, up to 10 A): drain tab (+24V_SW) to B.Cu pour
VIA_FIELDS = [("+24V_SW", (58.5, 68.8, 67.5, 76.0), 1.2)]
CORNER_R = 1.5
MASK_EDGE_SETBACK = 0.5
FAB_RULES = "jlcpcb"
COPPER_OZ = 1
RETURN_VIAS = True
TEARDROPS = True
FIDUCIALS = [(18.5, 84.0), (97.5, 84.0), (37.5, 4.0)]
VIA_FENCE = (7.5, 2.0)
FANOUT = ["R5.1", "R5.2", "R6.1", "R7.2", "R8.1", "R11.1", "R11.2", "C3.2", "RN5.5", "RN7.5"]
REF_FAB_ONLY = ("TP*", "J10?")
REF_FALLBACK_R = 3.0
ROUTE_ATTEMPTS = 15

# 3D: KiCad 9 ships no model for JST B6P-VH, AMASS XT30PW-F, or our custom ESP32-C6 D1-mini socket
_M3D = "${KIPRJMOD}/../../tools/agent-tools/models3d"
MODEL_SUBST = {
    "J1": f"{_M3D}/JST_VH_B6P-VH_1x06_P3.96mm_Vertical.wrl",
    "J2": f"{_M3D}/AMASS_XT30PW-F_1x02_P2.50mm_Horizontal.wrl",
    "J3": f"{_M3D}/AMASS_XT30PW-F_1x02_P2.50mm_Horizontal.wrl",
    "U2": f"{_M3D}/ESP32_C6_D1_Socket.wrl",
    "J101": f"{_M3D}/RJ45_Amphenol_RJHSE538X-02.wrl",
    "J102": f"{_M3D}/RJ45_Amphenol_RJHSE538X-02.wrl",
    "J103": f"{_M3D}/RJ45_Amphenol_RJHSE538X-02.wrl",
    "J104": f"{_M3D}/RJ45_Amphenol_RJHSE538X-02.wrl",
}
