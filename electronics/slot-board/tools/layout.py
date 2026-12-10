"""Slot board layout: placement, copper pours, routing priorities, silkscreen and
schematic sheet placement. Board coordinates in mm, y = 0 is the FRONT edge
(towards the battery / end stop), y = 47.5 the REAR edge (bay lid)."""

PROJECT = "slot_board"
REV = "C"
ROOT_UUID = "5a1c0b0a-7d1e-4c3a-9a47-2f6f3c0b0001"
BW, BH = 72.0, 47.5     # rides in the card guides of the printed bay with its 72 mm edges
EDGE_KEEP = 2.0         # keep parts this far from the long (guide) edges
GND_VIA_SKIP = {("U1", str(n)) for n in range(1, 30)}   # EP has thermal vias, PGND sits in the pour

# ref: (x, y, rotation)  board coordinates, y = 0 is the FRONT edge (towards the
# battery / end stop), y = 47.5 the REAR edge (bay lid)
PLACE = {
    # input: J1/J6 rear-left; TVS, bulk cap and fuse in the (otherwise empty) left column
    "J1": (5.35, 36.4, 180), "J6": (44.0, 36.4, 180), "F1": (12.2, 32.95, 0), "D1": (4.6, 27.5, 90), "C1": (11.0, 27.05, 90),
    "Q1": (17.0, 33.0, 90), "R1": (17.0, 25.5, 90),
    # LTC4162 + hot loop + LDO caps
    # LTC4162-L datasheet p.35 Fig. 12/13 (Peter, 2026-12-04): the VOUT bypass cap C3 sits right at the
    # package's short side, across VOUT pins 27/28 and PGND pins 23/24 on top copper; SW leaves between
    # its two terminals straight into L1, which sits directly behind it
    "U1": (26.0, 30.0, 0), "C3": (26.0, 25.6, 0), "L1": (28.3, 20.8, 0),
    "C6": (21.4, 23.3, 90),    # BOOST cap: left of L1's SW pad (SW end on top), BOOST end towards pin 1
    "C4": (13.6, 18.4, 90),    # second VOUT cap, next to C19/C20 on the VOUT pour
    "R2": (34.9, 15.4, 90), "C7": (38.1, 15.0, 270), "C8": (40.5, 15.0, 270),
    "Q2": (31.9, 29.7, 270),   # BATFET, turned 90 deg right: gate (pin 4) faces U1 pin 22
    "C9": (21.4, 27.4, 180), "C5": (21.4, 29.05, 180), "C2": (21.4, 31.9, 180), "C10": (22.5, 34.5, 270),
    # bottom-row parts kept ~4 mm below the pins so pins 9..14 can fan out
    "R3": (26.5, 37.2, 0), "R4": (29.6, 37.2, 0), "R5": (32.7, 37.2, 0), "C11": (30.4, 32.6, 0),
    # battery output, front edge
    "F2": (49.0, 10.0, 90), "J3": (44.0, 5.4, 180),   # F2 NANO2 (6.1 mm) upright right of J3
    # 2026-12 review: extra 1210 bulk caps on BAT (right of C8) and VOUT (below the VOUT pour), battery TVS
    "C17": (43.35, 16.3, 270), "C18": (46.65, 16.3, 270), "C19": (17.1, 18.4, 90), "C20": (20.6, 18.4, 90),
    "D2": (44.2, 12.6, 0),
    # board NTC at the front edge, next to the battery contacts
    "RT1": (28.5, 3.5, 0),
    "J7": (24.0, 7.5, 90),   # external pack NTC (fit RT1 or J7), front edge like J4
    # pack ID / BMS input: pull-up, RC filter, reference, comparator
    # (front left, next to the ID contact of J3, where the board had room to spare)
    "R15": (6.0, 6.0, 0), "R16": (10.5, 6.0, 0), "R17": (15.0, 6.0, 0), "R18": (19.5, 6.0, 0),
    "C15": (6.0, 10.5, 0), "U4": (12.0, 11.0, 0), "C16": (18.0, 11.0, 0),
    # logic, right half
    "U2": (52.85, 34.0, 0), "C13": (56.8, 29.6, 0), "J2": (60.0, 42.5, 180), "U3": (65.0, 35.5, 0),
    "R6": (60.0, 32.0, 0), "R7": (60.0, 35.0, 0), "C12": (69.0, 36.0, 90),
    "J4": (54.0, 4.0, 270), "C14": (54.0, 10.5, 0), "J5": (66.5, 4.0, 270),
    "R8": (61.0, 10.5, 90), "R9": (63.6, 10.5, 90), "R10": (66.2, 10.5, 90),
    # bleed resistors (2 x 1 W dissipation) lying flat in the right half, driver beside them
    "R11": (65.0, 27.0, 90), "R12": (68.0, 27.0, 90), "Q3": (62.0, 27.0, 0),
    "R13": (52.6, 15.5, 0), "R14": (52.6, 21.0, 0),
}

# screwdriver hole for the module's rear mounting screw (centred across the board;
# must match pcb_hole in mechanical/parkside_shelf_charger.scad)
CUTOUTS = [(40.5, 25.0, 10.0)]

# the XT30 bodies reach past the rear edge into the cable cut-out of the bay cover
OVERHANG = {"J1", "J6"}

# copper pours on F.Cu: (net, priority, polygon)
POURS = [
    ("+24V", 2, [(9.6, 32.0), (11.9, 32.0), (11.9, 34.4), (14.2, 34.4), (14.2, 39.4), (36.8, 39.4),
                 (36.8, 34.6), (41.2, 34.6), (41.2, 47.0), (8.8, 47.0), (8.8, 34.4), (9.6, 34.4)]),
    ("VIN", 2, [(2.3, 28.4), (14.9, 28.4), (14.9, 33.95), (17.25, 33.95), (17.25, 34.0), (12.4, 34.0),
                (12.4, 31.6), (2.3, 31.6)]),
    ("CLP", 3, [(15.1, 27.6), (18.9, 27.6), (18.9, 33.75), (15.1, 33.75)]),
    ("VOUT", 3, [(12.6, 18.9), (22.2, 18.9), (22.2, 24.45), (24.0, 24.45), (24.0, 24.0), (25.2, 24.0), (25.2, 24.45), (25.4, 24.45), (25.4, 28.05), (24.5, 28.05),
                 (24.5, 26.45), (15.1, 26.45), (15.1, 21.2), (12.6, 21.2)]),
    ("GND", 3, [(26.65, 24.45), (28.6, 24.45), (28.6, 27.4), (27.45, 27.4), (27.45, 28.0), (26.6, 28.0)]),
    # L1's CSP pad -> R2 pad 1; under L1 only as wide as its own pad
    ("CSP", 3, [(30.0, 17.4), (36.6, 17.4), (36.6, 19.3), (34.1, 19.3), (34.1, 22.5), (30.0, 22.5)]),
    ("BAT", 3, [(31.8, 10.3), (40.35, 10.3), (40.35, 10.9), (50.2, 10.9), (50.2, 15.3), (40.6, 15.3),
                (40.6, 14.5), (31.8, 14.5)]),
    ("BAT_F", 3, [(42.3, 3.9), (50.0, 3.9), (50.0, 9.0), (42.3, 9.0)]),
]
# Q2 (rotated 270): gate pin 4 and the source row (pins 3..1), from its footprint offsets
_q2x, _q2y = PLACE["Q2"][0], PLACE["Q2"][1]
Q2G = (round(_q2x - 0.97, 2), round(_q2y - 1.44, 2))
Q2S = (round(_q2x - 0.33, 2), round(_q2y - 1.44, 2), round(_q2x + 0.97, 2))
# hand-placed copper: (net, layer, width, [points])
FIXED_TRACKS = [
    ("SW", "F", 0.75, [(26.0, 27.5), (26.0, 22.2)]),   # SW pins 25/26 -> between C3's pads -> L1 pad 1 (Fig. 12)
    ("SW", "F", 0.4, [(21.4, 22.53), (24.6, 22.53), (24.9, 22.2)]),   # C6 (BOOST cap) SW end -> L1 pad 1
]
FIXED_VIAS = [("GND", (28.55, 25.3)), ("GND", (28.55, 26.5))]   # C3's PGND end, right of its pad
# 2026-12 review: U1 pin 16 / C11 GND lost their router via in the rebuild; D2 (battery TVS) GND
FIXED_VIAS += [("GND", (29.8, 31.3)), ("GND", (46.6, 12.6))]
# escapes for pins that are boxed in by their neighbours, now that vias may not sit on SMD pads
# (2026-12-04): each pin gets a short F.Cu stub to a via just outside its pad
FIXED_TRACKS += [
    # BATFET: U1 pin 22 straight across to Q2's gate (pin 4), which faces it (Peter, 2026-12-05)
    ("BATFET", "F", 0.2, [(27.95, 28.25), (Q2G[0], 28.25), Q2G]),
    # charge-current sense: pin 21 (CSP) and pins 19/20 (CSN, BATSENS+) drop to B.Cu between U1 and Q2
    # and run up the right side of L1 to R2 (no copper under L1)
    ("CSP", "F", 0.2, [(27.95, 28.75), (29.35, 28.75), (29.7, 29.1)]),
    ("CSP", "B", 0.2, [(29.7, 29.1), (33.6, 25.2), (33.6, 20.2)]),
    ("BAT", "F", 0.2, [(27.95, 29.25), (28.6, 29.25), (28.6, 29.75), (27.95, 29.75)]),
    ("BAT", "F", 0.2, [(28.6, 29.75), (29.25, 29.75), (29.8, 30.3)]),
    ("BAT", "B", 0.2, [(29.8, 30.3), (32.7, 27.4), (34.4, 25.7), (34.4, 10.9)]),
    # Q2 drain (VOUT): via in the VOUT pour above C3 -> B.Cu just below L1 -> via right of L1 -> F.Cu down
    # the right side of Q2 into its drain pad (only the BATFET's ideal-diode current, so 0.4 mm is plenty)
    ("VOUT", "B", 0.4, [(25.0, 24.4), (32.9, 24.4)]),
    ("VOUT", "F", 0.4, [(32.9, 24.4), (34.0, 25.5), (34.0, 30.4), (33.0, 30.9)]),
    # VCC2P5 (pins 17/18 = CELLS straps -> pin 8 / C10): In1 under U1, between the EP's thermal vias
    # (B.Cu has the EP's bottom pad there); quiet DC, so a 0.15 mm slot in the plane under the EP only
    ("VCC2P5", "In1", 0.15, [(29.0, 30.5), (28.5, 30.0), (24.3, 30.0), (23.9, 30.4), (23.9, 33.1), (23.6, 33.4)]),
    ("VCC2P5", "F", 0.2, [(23.6, 33.4), (22.5, 33.72)]),
    # NTC (pin 10 -> RT1 at the front edge) crosses VCC2P5 and the hot loop on In2: via below pin 10,
    # In2 between the EP's thermal-via columns, up past C3 to a via left of L1; B.Cu from there (router)
    ("NTC", "F", 0.2, [(25.25, 32.45), (25.25, 34.0)]),
    ("NTC", "In2", 0.15, [(25.25, 34.0), (25.46, 33.2), (25.46, 27.0), (23.6, 23.4)]),
    # Q2 sources (pins 1-3) -> via above them -> the same B.Cu BAT line
    ("BAT", "F", 0.2, [(Q2S[0], Q2S[1]), (Q2S[2], Q2S[1])]),
    ("BAT", "F", 0.2, [(32.7, Q2S[1]), (32.7, 27.4)]),
    # VCC2P5: U1 pins 17 + 18 -> via right of them
    ("VCC2P5", "F", 0.2, [(28.2, 30.75), (28.2, 30.25)]),
    ("VCC2P5", "F", 0.2, [(28.2, 30.5), (29.0, 30.5)]),
    # VIN: U1 pin 7 -> via between the pin row and C2 (below the INFET track) -> C2 pin 1
    ("VIN", "F", 0.2, [(24.0, 31.25), (23.4, 31.25), (23.1, 31.6), (22.4, 31.9)]),
    # BOOST: the VOUT pour (C3 -> C4) lies between pin 1 and C6, so BOOST hops under it on B.Cu
    ("BOOST", "F", 0.2, [(24.05, 28.25), (23.4, 28.25), (23.4, 27.0)]),
    ("BOOST", "B", 0.2, [(23.4, 27.0), (23.4, 24.9), (22.6, 24.1)]),
    ("BOOST", "F", 0.2, [(22.6, 24.1), (21.4, 24.08)]),
    # INTVCC: U1 pin 2 -> C9 pin 1, below the BOOST via
    ("INTVCC", "F", 0.2, [(24.05, 28.75), (23.1, 28.75), (22.17, 27.82), (22.17, 27.4)]),
]
FIXED_VIAS += [("CSP", (29.7, 29.1)), ("CSP", (33.6, 20.2)), ("BAT", (29.8, 30.3)), ("BAT", (32.7, 27.4)),
               ("BAT", (34.4, 10.9)), ("VOUT", (25.0, 24.4)), ("VOUT", (32.9, 24.4)),
               ("VCC2P5", (23.6, 33.4)), ("NTC", (25.25, 34.0)), ("NTC", (23.6, 23.4)), ("VCC2P5", (29.0, 30.5)),
               ("VIN", (23.1, 31.6)), ("BOOST", (23.4, 27.0)), ("BOOST", (22.6, 24.1))]

# explicit Kelvin / priority connections: route pad -> specific pad
KELVIN = [
    # left pin column of U1, strictly top to bottom so every pin keeps its escape
    # pins 1 (BOOST) and 2 (INTVCC) are FIXED_TRACKS above
    ("U1", "3", "C5", "1"),    # VOUTA pin -> its 100 nF
    ("U1", "4", "R1", "2"),    # CLN sense (VOUT side of RSNSI)
    ("U1", "5", "R1", "1"),    # CLP sense
    ("U1", "6", "Q1", "4"),    # INFET gate
    ("U1", "7", "C2", "1"),    # VIN pin -> its 100 nF
    ("U1", "8", "C10", "1"),   # VCC2P5 pin -> its 1 uF
    # right column: charge-current sense
    # pins 19-21 (CSN, BATSENS+, CSP sense) are FIXED_TRACKS above
]
# fine-pitch escapes first; nets that cross under the IC (VCC2P5 to CELLS0/1) last
ROUTE_ORDER_FIRST = ["SCL", "BOOST", "RT", "NTCBIAS", "NTC", "ALERT", "SCL", "SDA", "+5V", "INFET", "BATFET",
                     "INTVCC"]
ROUTE_ORDER_LAST = ["VCC2P5"]


# silkscreen labels: (text, x, y, size); pin labels read left to right as seen
# on the board (J2/J3/J4/J5 are rotated 180 deg)
LABELS = [
    ("PARKSIDE X20V SLOT rev C", 57.0, 46.0, 0.9), ("FRONT (battery side)", 20.0, 1.3, 0.9),
    ("24V IN", 10.0, 45.6, 0.8), ("24V OUT", 41.0, 45.6, 0.8),
    # J3 pin labels inside its 1.5 mm band (y 1.3-2.8)
    ("ID", 34.0, 2.05, 0.8), ("GND", 39.0, 2.05, 0.8), ("B+", 44.0, 2.05, 0.8), ("SCL SDA GND 5V", 56.2, 37.6, 0.8),
    ("GND SW", 54.0, 6.6, 0.8), ("G GND R B", 63.5, 6.6, 0.8),
]


# pours on B.Cu as well: 24 V pass-through IN -> OUT carries the chain current
POURS.append(("+24V", 2, POURS[0][2], "B"))

# thermal relief on through-hole pads in every pour (easier hand soldering); the XT30 pins carry the
# chain current (up to 10 A): +24V spokes 4 x 1.0 mm on F and B, GND spokes 4 x 0.8 mm on all 4 layers
ZONE_PAD_CONNECTION = "tht_thermal"
THERMAL_SPOKE_NET = {"+24V": 1.0, "VIN": 1.0, "BAT_F": 0.8, "GND": 0.8}   # BAT_F: J3 B+ (charge current)

# ------------------------------------------------------------------ schematic --
TITLE = "Parkside X20V slot charger board"
COMMENTS = ["LTC4162-LAD 5S Li-ion charger, PCA9554 slot I/O",
            "Generated by kicadgen from tools/design.py + tools/layout.py - edit those, not this file"]
SCH_PLACE = {
    # input
    "J1": (25, 45), "J6": (25, 62), "F1": (45, 45), "D1": (62, 58), "C1": (80, 50), "C2": (92, 50),
    "Q1": (110, 50), "R1": (126, 50),
    # charger
    "U1": (170, 85), "C3": (110, 85), "C4": (120, 85), "C5": (130, 85), "C6": (215, 50),
    "L1": (230, 50), "R2": (245, 50), "C7": (262, 50), "C8": (272, 50), "Q2": (250, 85),
    "C9": (110, 115), "C10": (120, 115), "R4": (130, 115), "R3": (225, 105), "C11": (240, 120),
    "R5": (250, 120),
    # battery
    "F2": (300, 50), "J3": (330, 60), "C17": (282, 50), "C18": (290, 50), "C19": (140, 85), "C20": (150, 85),
    "D2": (282, 75),
    # I2C / logic
    "J2": (40, 170), "U3": (65, 175), "R6": (85, 165), "R7": (95, 165), "C12": (105, 170),
    "U2": (170, 175), "C13": (130, 175), "J4": (250, 160), "C14": (262, 165),
    "R8": (225, 175), "R9": (235, 175), "R10": (245, 175), "J5": (275, 180),
    # bleed
    "R11": (225, 215), "R12": (237, 222), "Q3": (265, 215), "R13": (290, 205), "R14": (300, 205),
    # board NTC, pack ID / BMS input
    "RT1": (212, 118), "J7": (224, 118),
    "R15": (320, 105), "R16": (335, 115), "C15": (347, 125), "R17": (362, 100), "R18": (362, 122),
    "U4": (385, 112), "C16": (400, 125),
}

SCH_TEXTS = [
        ("INPUT 24 V, reverse-blocking INFET, input current sense", 20, 30),
        ("LTC4162-LAD CHARGER (datasheet typ. application, 5 cells)", 150, 30),
        ("BATTERY", 295, 30),
        ("I2C (5 V slot bus via TCA9548A channel), PCA9554 @0x20, LTC4162 @0x68", 20, 150),
        ("PRESENCE SWITCH / RGB LED (common cathode)", 220, 150),
        ("BLEED-DOWN TO STORAGE VOLTAGE (~0.1 A)", 220, 200),
        ("PACK ID CONTACT = BMS STATUS (low = OK, released = fault)", 312, 90),
]

# ------------------------------------------- 2026-12-04: board finish (Peter's PCB checklist) --
# test points: 1.5 mm pads, net name under each. Four in the free area at the left (next to the
# pack-ID circuit and above the input / VOUT pours), BAT above L1 level with GND/BMS (Peter, 2026-12-08)
_TP_XY = [(3.5, 13.6), (7.0, 13.6), (3.5, 19.2), (7.0, 19.2), (28.3, 13.6)]
_TP_NETS = ["GND", "BMS", "VIN", "VOUT", "BAT"]   # = design.TEST_POINTS
for _i, ((_x, _y), _n) in enumerate(zip(_TP_XY, _TP_NETS), 1):
    PLACE[f"TP{_i}"] = (_x, _y, 0)
    LABELS.append((_n, _x, _y + 1.65, 0.8))
    SCH_PLACE[f"TP{_i}"] = (30 + 25 * (_i - 1), 262)
SCH_TEXTS.append(("TEST POINTS", 20, 250))
URL = "github.com/Gultak/parkside-charger"
# board ID and project URL on the bottom too (mirrored, reads from below)
LABELS += [("PARKSIDE X20V SLOT rev C", 18.0, 19.0, 1.0, "B"), (URL, 18.0, 21.0, 0.8, "B")]
# top: at 1.0 mm (JLCPCB minimum) the URL is 28 mm long and no free strip is that wide; two lines
# in the free area above the 24 V input fuse, left of J6
LABELS += [("github.com/Gultak/", 25.0, 43.9, 0.8), ("parkside-charger", 25.0, 45.6, 0.8)]
CORNER_R = 1.5               # rounded corners
MASK_EDGE_SETBACK = 0.5      # solder mask 0.5 mm back from the edge (no chipping)
FAB_RULES = "jlcpcb"         # JLCPCB custom DRC rules (labtroll/KiCad-DesignRules) in the .kicad_dru; refs + labels >= 1.0 mm
COPPER_OZ = 1                # 1 oz outer copper (JLCPCB 4-layer default)
RETURN_VIAS = True           # GND via next to every signal via
VIA_IN_PAD_OK = {"U1.29"}    # the LTC4162's exposed pad keeps its 12 thermal vias (Peter, 2026-12-04)
# pads that had their via on the pad before 2026-12-04: they get a stub + via next to the pad
# (C5.1, R1.2 sit at the VOUT pour; C10.1 joins VCC2P5 on F.Cu from U1 pin 8)
FANOUT = ["U4.2", "U2.8", "U2.1", "C9.2", "C11.1", "R5.2", "R2.2", "R11.2", "U4.3", "R16.2", "U4.1", "C6.1", "R8.2", "R6.1", "Q1.3", "Q2.5"]
# B.Cu under the LTC4162 stays one piece of GND with the exposed pad's thermal vias (review S-8)
ROUTE_KEEPOUTS = [("B", [(24.2, 27.4), (27.8, 27.4), (27.8, 32.6), (24.2, 32.6)])]
# nothing routed under L1 (Peter, 2026-12-05): its courtyard on both outer layers
_L1_KEEP = [(24.65, 17.35), (31.95, 17.35), (31.95, 24.25), (24.65, 24.25)]   # body + 0.2 mm
# no router vias on the NTC In2 / VCC2P5 In1 hops (outside the EP keepout)
ROUTE_KEEPOUTS += [("B", [(24.8, 32.6), (25.9, 32.6), (25.9, 34.5), (24.8, 34.5)]),
                   ("B", [(25.0, 27.4), (25.9, 27.4), (25.9, 26.6), (24.0, 23.4), (23.3, 23.9)]),
                   ("B", [(23.55, 30.2), (24.25, 30.2), (24.25, 33.0), (23.55, 33.0)]),
                   ("B", [(27.8, 29.7), (28.6, 29.7), (29.0, 30.1), (28.6, 30.4), (27.8, 30.4)])]
ROUTE_KEEPOUTS += [("F", _L1_KEEP), ("B", _L1_KEEP)]
ROUTE_ATTEMPTS = 12          # the slot board is tight without via-in-pad: give the net promotion more tries

# 3D: KiCad 9 ships no model for the EP 2.65 x 3.65 variant; the 3.25 one has the same 4 x 5 x 0.75 body
MODEL_SUBST = {"U1": "${KICAD9_3DMODEL_DIR}/Package_DFN_QFN.3dshapes/QFN-28-1EP_4x5mm_P0.5mm_EP2.65x3.25mm.step"}
# silkscreen designators (Peter, 2026-12-05): test points carry their net name, so no "TPx"; every
# other part gets a silk reference, if need be farther out or between pads under a body
REF_FAB_ONLY = ("TP*",)
REF_FALLBACK_R = 3.0
# hand-placed where the search finds nothing close enough (layout coordinates, angle)
REF_POS = {"C5": (21.4, 30.48, 0), "C9": (21.4, 25.7, 0), "D2": (44.2, 9.6, 0),
           "J3": (30.4, 11.0, 0),   # J3: left of its outline, right of the BAT test point
           "L1": (28.3, 20.8, 0)}   # L1: centred on its body (Peter, 2026-12-08)
