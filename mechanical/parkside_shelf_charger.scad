// =====================================================================
//  Parkside X20V under-shelf charging rack: slot module + controller box
//  OpenSCAD 2021.01+   units: mm
//
//  One SLOT MODULE per battery (print 10). Modules are screwed side by
//  side to the underside of the shelf; the battery slides in from the
//  front and hangs from two rails, like on a tool.
//
//  Battery interface: measured on a real pack (see docs/mechanical.md);
//  contact_z is still an estimate.
//  Print part="gauge" and part="end_gauge" (short slices, ~15 min each)
//  and test-fit them on your pack before
//  printing the full modules. See docs/mechanical.md.
//
//  Export:
//    openscad -D 'part="slot"'           -o slot.stl            parkside_shelf_charger.scad
//    openscad -D 'part="slot_cover"'     -o slot_cover.stl      parkside_shelf_charger.scad
//    openscad -D 'part="gauge"'          -o gauge.stl           parkside_shelf_charger.scad
//    openscad -D 'part="end_gauge"'      -o end_gauge.stl       parkside_shelf_charger.scad
//    openscad -D 'part="joint_gauge"'    -o joint_gauge.stl     parkside_shelf_charger.scad
//    openscad -D 'part="ntc_plunger"'    -o ntc_plunger.stl     parkside_shelf_charger.scad
//    openscad -D 'part="ntc_holder"'     -o ntc_holder.stl      parkside_shelf_charger.scad
//  End modules: add -D joint_left=false (leftmost) or -D joint_right=false (rightmost).
//    openscad -D 'part="controller"'     -o controller.stl      parkside_shelf_charger.scad
//    openscad -D 'part="controller_lid"' -o controller_lid.stl  parkside_shelf_charger.scad
//  part="assembly" shows everything in mounted orientation (not for printing).
//
//  Coordinates (mounted orientation): X = across the shelf, Y = slide
//  direction (0 = front edge, where you insert the battery), Z = up.
//  Z = 0 is the channel ceiling (battery side of the mounting plate); the
//  plate occupies 0..plate_t and its top face touches the shelf.
// =====================================================================

part = "assembly"; // [slot, slot_cover, switch_pins, ntc_plunger, ntc_holder, ntc_section, switch_section, gauge, end_gauge, joint_gauge, controller, controller_preview, controller_lid, assembly, single, joint_section, joint_check]

/* [Battery interface: MEASURE YOUR PACK] */
chan_w   = 46.9;  // clear width between the rail walls, above the lips (tongue width 46.3 + 0.6)
lip_in   = 4.2;   // how far each lip sticks inward (groove depth 4.5 - 0.3)
lip_t    = 5.0;   // lip thickness (groove height 5.4 - 0.4)
lip_gap  = 5.1;   // plate face -> top face of lip (tongue top -> groove 4.8 + 0.3)
rail_len = 64;    // measured: tongue end (release button) -> contact face
// The tongue does not end square: two side prongs (left/right of the contact
// pocket) reach past the contact face, and the wide part above the grooves
// tapers off towards their tips. Taken from a reference holder model.
prong_l  = 14;    // prong tips -> this far beyond the contact face
prong_cl = 0.5;   // extra room in front of the prong tips
cblock_w = 29.6;  // contact block width (fills the pocket between the prongs, 30 on the reference)
cblock_ch = 0.8;  // small 45 deg chamfer on the contact block's front corners (the original charger has a square block)
wing_l   = 7;     // the wide part tapers to the groove width over the last 7 mm
// Battery top surface: beside the tongue there is a trough (at least as wide as
// the reference holder, +-34.9 mm) down to below the grooves; further out the
// pack's top surface is only 4-5 mm below the tongue top (measured).
trough_x = 34.9;  // half-width of the free trough beside the tongue
body_top = 4;     // pack top surface outside the trough, below the tongue top (measured 4-5)
keep_z   = -(body_top - 0.5);   // nothing outside the trough may reach below this
// Front (latch) end, taken from the reference holder model; distances are measured
// FORWARD from the contact face. The grooves only start ~29 mm in front of the contact
// face; further forward the pack rises (45 deg up to the plate face, then higher), and
// only a narrow nose with the latch pocket reaches over the latch.
lip_l    = 28.6;  // lips (grooves) start
lead_in  = 4;     // 45 deg lead-in on the lip entry
slope_l  = 43;    // rail walls/edge bars slope away at 45 deg, reaching the plate face here
front_l  = 45.5;  // front edge of the frame (outside the nose)
nose_l   = 55;    // nose tip
nose_w   = 41;    // nose width at its root (tapers to ~25 at the tip)
latch_w  = 25;    // latch pocket width (reference holder)
// latch pocket profile in the nose: [distance forward of the contact face, depth]
latch_prof = [[nose_l + 0.2, 1.7], [52.9, 1.8], [50.5, 5], [49.5, 5], [front_l, 2]];

/* [Battery contacts: FASTON 250 male crimp tabs (TE 42475-4, 6.35 x 0.81 mm, 22-18 AWG)] */
// X positions of the contact tabs, measured from the channel centre line.
// Parkside X20V: B+, ID (BMS status, ~10k to B-), T (unused: a fixed ~10-12k on Peter's packs, no NTC), B-
contact_x   = [-12, -4, 4, 12];   // measured: 8 mm pitch; seen from the front: +, ID, T, - (T not used)
contact_z   = 5.5;  // tab centre below the plate face
contact_used = [true, true, false, true];   // + ID T -: T needs no tab
contact_len = 9.0;  // how far the tab tip sticks out of the contact face (battery slots are 9.8 deep;
                    // 6.5 test-fitted too short to catch between the battery's contacts)
tab_w       = 6.2;  // tab width            (measured on the user's 6.3 mm housing-lock tabs)
tab_t       = 0.7;  // tab thickness
tab_flat    = 14;   // flat tab length, tip to where the side ears widen it
ear_w       = 8.0;  // width across the side ears (the forward stop)  CHECK on your part
lance_root  = 9;    // locking lance: root, measured from the tip
lance_end   = 13;   // free end of the lance from the tip (measured 12.5-13: use the far value)
lance_h     = 2;    // how far the lance end stands off the blade
lance_window = false; // false: no window for the lance, the tab is glued in (the lance
                    // gets pressed flat in the slot and doesn't spring back)
barrel_w    = 5.0;  // pocket for the crimped barrel + wire, across the tab plane (the tab is vertical);
                    // barrel and lance sit on the same side of the tab plane: fit them facing inwards
tab_vertical = true; // blade plane vertical (the pockets assume this)

/* [Module frame] */
pitch    = 90;    // module width = slot spacing (battery bodies measured <= 85 mm; 86 until 2026-11-29)
plate_t  = 10;    // mounting plate thickness (carries the dovetail and the LED; as on the reference holder)
wall_t   = 5;     // rail wall thickness
stop_t   = 8;     // end wall thickness (behind the prong tips)
bay_l    = 4 + 47.5 + 0.5 + 1.8 + 0.8;   // electronics bay: 4 mm gap, PCB, 0.5 mm, cover back face, 0.8 mm rim
bay_h    = 34;    // electronics bay height below the plate (must clear the battery body)
bay_wall = 2.4;
screw_d  = 4.5;   // wood screws 4 x 25 (plate 10 + shelf, stay 2 mm short of the top)
screw_head_d = 9;
csk_d    = 8.6;   // countersink for the flat-head screws inside the channel
csk_recess = 0.4; // heads sit this far below the channel ceiling (battery slides over)

/* [Interlocking joint between neighbouring modules] */
// Sliding dovetail along the full length: tongue on the right (+X) edge,
// groove on the left (-X) edge. A new module slides on from the front;
// the groove is closed at the front so all front edges end up flush.
joint_left  = true;   // groove on the left edge  (false for the leftmost module)
joint_right = true;   // tongue on the right edge (false for the rightmost module)
jt_gap   = 0.4;       // gap between neighbouring plates
jt_d     = 5;         // dovetail depth
jt_root  = 5;         // dovetail height at the root (narrow end)
jt_tip   = 9;         // dovetail height at the tip (wide end); 7 gave ~5x clearance of sideways play, 9 ~2.5x
jt_zc    = (keep_z + plate_t) / 2;   // dovetail centre height (0 = channel ceiling)
jt_clear = 0.10;      // clearance per side (0.2 and 0.15 test-fitted loose; raise to 0.15 if it binds)
jt_front = 3;         // closed front end of the groove (front-edge alignment stop)
jt_r     = 1.0;       // radius on the tongue's edges (groove follows with r + clearance)
// The tongue's front end and the groove's closed end are both bevelled at 45 deg
// (rising towards the back), so neither has a flat overhang when printed face-down.
bar_w    = 9;         // width of the edge bar carrying the joint
bar_bot  = keep_z;    // underside of the edge bar (must stay above the battery body)

/* [Slot PCB (slides into card guides from the rear)] */
pcb_w = 72;     // across (X); edges ride 0.8 mm deep in the card guides
pcb_l = 47.5;   // along (Y)
pcb_hole = [40.5, 25];   // screwdriver hole in the PCB (board coords: x from the left edge, y from the front edge)
pcb_t = 1.6;
pcb_z = 9;      // PCB bottom face below plate face

/* [Microswitch: Omron D2F-01L / similar, M2 holes 6.5 mm apart] */
// The switch lies flat under the plate, lever facing the end wall, held by 2 M2 screws
// driven up into the plate. A push pin slides in a channel through the end wall: the
// pack's left prong pushes it in, the pin presses the lever.
sw_x    = -17.0;    // pin channel centre from channel centre: middle of the left prong tip (x -19.25 ... -14.8)
sw_z    = 3.5;      // pin channel centre below the plate face
sw_size = [13, 6.5, 5.8];     // switch body: length (X), actuator face to back (Y), thickness (Z); measured 13 x 5.8 (Peter 2026-12-08)
sw_hole = 3.25;     // M2 holes at +-3.25 mm from the body centre (6.5 mm apart)
sw_face = 4.3;      // hole centre -> lever fully pressed (measured): nothing of the body is further forward
sw_op   = 7.0;      // hole centre -> lever where it clicks (measured; free 8.0, fully pressed 5.0)
sw_ot   = 1.0;      // the seated pack pushes the lever this far past the click
sw_tip  = 1.5;      // pin hits the lever this far in from the body end (the lever's free end)
pin_wh  = [3.0, 2.4];   // push pin cross-section (X, Z); channel +0.4
pin_p   = 2.5;      // pin sticks out of the end wall this far with no pack (travel = pin_p - prong_cl);
                    // 2.0 mm travel: the free lever (8.0) just touches the pin, click at 7.0, seated 6.0
pin_head = [5.0, 1.8];  // head behind the wall: height (Z), thickness (Y) for the nominal pin
pin_adj = [-0.5, 0, 0.5];   // head thickness variants printed in switch_pins (pick the one that clicks)

/* [Status LED: 5 mm RGB (T-1 3/4) in the front face of the right edge bar, inserted FROM THE FRONT] */
// Standard 5 mm LED: 5.0 mm body, 5.8 mm flange, ~8.6 mm flange-to-dome-tip.
// Thread the wires out through the front, solder + heat-shrink them to the
// trimmed leads, pull them back and push the LED in until the flange seats.
led_cb_d   = 6.3;   // front counterbore for the LED body + flange
led_cb_l   = 8.6;   // its depth: the dome ends flush with the front face
led_lip_d  = 5.0;   // lip the flange stops against (wires + heat-shrink pass through)
led_lip_l  = 1;
led_bore_d = 7.0;   // bore behind the lip for the solder joints
bezel_l    = 18;    // LED bore length along Y
wire_ch    = 5;     // wire channel / groove width
wire_gd    = 3;     // depth of the wire groove on the shelf side of the plate

/* [Pack NTC: 10k bead (MF52-103, 2 mm head) on a sprung plunger against the pack's front face] */
// The pack's front face (below the tongue, the end that goes in first) sits next to the cells.
// Measured by Peter (2026-12-10), from the body's top surface (where the tongue starts):
// 8 Ah: vertical, 15 mm behind the prong tips; 2 Ah / 4 Ah: 15 mm behind at the top, sloping
// back to 20 mm at 30 mm down; pack thickness 37 (2 Ah) / 55 (4 Ah) / 57 mm (8 Ah).
// A printed tube (ntc_holder) is screwed to the outside of the bay cover's front face with
// 2 x M2 and reaches forward under the end wall; the plunger in it is pushed forward by a pen
// spring that rests against the cover. The seated pack pushes the plunger back by ~2 (2/4 Ah)
// to ~4.5 mm (8 Ah). Wires run back through the plunger, the spring and a hole in the cover to J7.
ntc_on      = true;
ntc_x       = -11;          // across: in line with J7 on the slot PCB  CHECK: face flat here on your packs
ntc_dz      = 14;           // plunger axis below the body's top surface (all three packs are flat there)
ntc_z       = -body_top - 0.3 - ntc_dz;   // = -18.3: axis below the plate face
ntc_tip     = 58.5;         // plunger tip (Y) with no pack; faces seated at ~63.0 (8 Ah) and ~60.7 (2/4 Ah)
ntc_tube_y  = 64.5;         // front end of the tube (stays clear of the 8 Ah face at ~63.0)
ntc_nose    = [6.0, 6.7];   // plunger nose: diameter, length to the cone (tip at ntc_tip with the cone on the lip)
ntc_flange  = [8.0, 1.5];   // flange: diameter, thickness (behind a 1 mm 45 deg cone from the nose)
ntc_bore    = 8.6;          // tube bore (flange + clearance); the front lip is nose + 0.4
ntc_tube_t  = 1.6;          // tube wall
ntc_foot    = [20, 13, 4];  // foot against the cover: X, Z, thickness (Y); 2 x M2 at +-7.5 mm
ntc_bead    = [2.4, 2.0];   // pocket for the bead in the plunger face: diameter, depth (bead flush)
ntc_leads   = [2.6, 1.0];   // slot for the two leads (1.7 mm pitch) through the plunger

/* [Cable access, slot bay] */
// Rear part of the bay floor is open: 24 V IN/OUT screws and the I2C plug of the
// slot board (all facing down) are reachable from below with the bay closed.

/* [Clip-on bay cover (front + bottom + back in one U-shaped part)] */
cov_t      = 1.8;    // wall thickness
cov_cl     = 0.3;    // clearance to the side walls (per side)
tongue_h   = 2.5;    // the cover's front tongue goes this far up into a slot under the end wall
tongue_w   = 54;     // its width (the end wall is 2 * outer_x wide)
// Back face: closed except for the XT30 noses and the I2C cable (2026-11-29: was two wide cut-outs)
cov_xt30_x  = [-28.15, 5.5];   // X centres of the J1 / J6 XT30 noses (courtyard centres, board x - 36)
xt30_nose   = [10.2, 5.2, 0];    // XT30 nose: width, height, corner chamfer (verified Dec 15: plain rectangular cutout)
xt30_gap    = 2.6;  // nose centre below the PCB's component side (verified Dec 15: sits flush on PCB)
xt30_cl     = 0.3;  // clearance around the nose in the cover's hole
cov_drop    = cov_t / 2 + 0.3;   // the holes reach this much further down: the back face slides onto the
                    // noses this far below its seat, then rises into the V furrow
cov_i2c     = [13.6, 26.9, 10.3, 19.1];   // closed hole for the right-angle S4B-XH-A-1 nose (J2 at board x=56.25,
                    // protruding 2.65 mm past rear edge; includes cov_drop = 1.2 mm slide-on clearance)
tab_z      = [-32, -24];     // spring tabs rising from the floor near the rear corners
tab_l      = 8;      // their length along Y
hook       = 0.8;    // hook height (into the side-wall grooves)
tab_back   = 10;     // spring tabs start this far behind the end wall (room for the side wall to flex)
tab_root   = 2;      // the tabs' inner face flares out by this much towards the floor (stronger root)
// Vents (2026-12-05): the charger dissipates ~1.3-1.6 W per slot at 1.5 A and ~1.8 W at the 2 A cap; a closed
// PETG bay would run some 20-40 K above ambient. Cool air in through the floor, warm air out of
// the back face just below and above the PCB (the board itself is the ceiling of the parts side).
cov_vents  = true;
cov_vent_w = 2.5;    // slot width (finger-safe)

/* [Controller box (controller board 116 x 88 mm, rev C)] */
ctl_pcb   = [116, 88];
ctl_gap   = 4;             // PCB front/rear gap to inner wall (ESP32 antenna overhangs 3.5 mm at front)
ctl_gap_x = 0.85;          // PCB left/right gap to inner wall (0.85 + 2.4 wall = 3.25 mm -> RJ45 & XT30PW-F flush outside)
ctl_wall  = 2.4;
ctl_standoff = 8;          // PCB above the base
ctl_holes = [[24, 84], [92, 84], [24, 4], [92, 4]];        // PCB mounting holes (board coords, inboard of L/R jacks)
ctl_chan  = 4;             // clearance between the board's rear edge and the PSU partition (PSU leads only)

/* [Built-in power supply (Mean Well LOP open frame)] */
psu = "LOP-300";          // [LOP-400, LOP-300, none]
psu_gap = 8;              // PSU board edge to the compartment walls (wiring, airflow)
psu_standoff = 6;         // M3 standoffs (datasheet: max 3 mm of pins below the PSU board)
part_t = 2.4;             // partition wall between the mains and the low-voltage compartment
mains_entry = "gland";    // [gland, iec] hard-wired flex through a cable gland, or an IEC C14 inlet
gland_d = 20.5;           // M20 cable gland: clearance hole (the nut goes inside)
mains_bay = 25;           // extra room between the PSU and the rear wall for the gland nut, the
                          // flex bend, the Wago connectors and the KSD301 (gland version only)
iec_cut = [47.2, 28.1];   // IEC C14 inlet with fuse + switch, 50 mm snap-in size: Schurter DD11.0121.1111 (47.1 x 28.1)
                          // or ISL MIS-I-80485 (47 x 27.9, flange 50 x 30.5) both fit
iec_panel_t = 2.0;        // wall thickness at the inlet for its snap-in clips (recessed from the inside; CHECK)
psu_fan = true;           // 90/92 mm 12 V PWM fan on the lid, blowing onto the PSU (finger-safe grille)
fan_size = 92;            // fan frame
fan_hole_pitch = 82.5;    // fan screw holes (92 mm fan: 82.5, 80 mm fan: 71.5)
fan_hole_d = 5.2;         // clearance for the fan's own self-tapping screws (about 5 mm), through the lid into the fan frame
power_led = true;         // panel LED (Lumex SSI-LXMP059ID, snap-in) in the front wall (opposite the mains entry)
led_pos = [0, 37];        // its centre: X in the box, Z above the base (centred on the front wall)
led_cut = [6.6, 4.6];     // its rectangular cut-out (catalogue: 0.258 x 0.177 in)  CHECK against your part
led_panel_t = 1.6;        // lid thickness at the LED, for its snap-in clips (recessed from the inside)  CHECK
vent_w = 2.5;             // vent slot width (finger-safe)
// cable openings: notches open towards the lid, closed by fins on the lid down to a slot
cable_floor = 8;          // notch floor above the controller board's top face
cable_gap = 5;            // height of the slot the lid's fins leave for the cables
fin_groove = [1.0, 1.0];  // groove (width, depth) in the notches' vertical edges for the lid fins' tongues
psu_lead_slot = 10;       // depth (from the top) of the slot for the PSU leads in the partition
// ESP32-C6 D1: its antenna end points at the front wall (stops 0.5 mm short of the inside face)
// and its USB-C points into the box, so USB is plugged in with the lid off (2026-12-04, for the
// WiFi range). usb_wall = true brings back the old USB-C hole + plug pocket in the front wall for
// a module turned the other way round.
usb_wall = false;
esp_x = 56;               // module centre on the controller board (board X, as in layout.py)
usb_h = 14.2;             // USB-C centre above the controller board's top face: 8.5 socket + 2.5 pin spacer + 1.6 module + 1.6 (receptacle on the module's top face)
usb_hole = [9.6, 4.0];    // through the wall: the receptacle (8.94 x 3.26) + clearance
usb_plug = [13.5, 7.5];   // pocket from outside for the plug's overmold
usb_skin = 0.8;           // wall left between the pocket and the inside face
// snap-in lid: tabs on the lid hook into pockets in the walls (pry the wall off them through the lid's slots)
lid_snap = true;
lid_mains_screws = false; // true: 2 screws over the mains compartment as well (opening it then needs a tool)
pry_w = 8; pry_ch = 1.5;   // pry slot in the lid edge over each snap, 45 deg chamfer on the wall below it
snap_w = 10; snap_t = 1.8; snap_t_base = 3.6; snap_l = 12; snap_hook = 1.2;   // tabs taper from 3.6 at the lid to 1.8
snap_skin = 1.0;            // outer skin left over the hook pockets (smooth outside); 0 = windows through the wall

$fn = 48;
eps = 0.01;

// ---------------- derived ----------------
wall_h   = lip_gap + lip_t;          // rail wall height below the plate
inner_x  = chan_w / 2;               // inner face of a rail wall
outer_x  = inner_x + wall_t;         // outer face
mod_w    = pitch - jt_gap;           // neighbours interlock with a small gap
y_stop   = rail_len;                 // contact face (front of the contact block)
y_front  = rail_len - front_l;       // frame front edge
y_nose   = rail_len - nose_l;        // nose tip
y_lip    = rail_len - lip_l;         // lips start
y_slope  = rail_len - slope_l;       // nothing below the plate face in front of this
led_x    = mod_w / 2 - bar_w / 2;    // LED in the right edge bar, inside the plate
led_z    = plate_t / 2;
y_wall   = rail_len + prong_l + prong_cl;   // end wall front face (prong tips)
y_bay0   = y_wall + stop_t;          // start of bay
mod_l    = y_bay0 + bay_l;           // total length
bay_x    = pcb_w / 2 - 0.8;          // bay inner half-width
rear_tab = 0;                        // (no plate extension: the rear screw sits inside the bay)
total_l  = mod_l + rear_tab;
cage_l   = total_l - y_bay0;         // bay walls run to the rear edge (module prints standing on it)
// microswitch placement: body centre X and hole-centre line Y. Pack seated: the pin's rear end
// is pin_head[1] + travel behind the wall and holds the lever sw_ot past the click. No pack: the
// lever (free position 8.0 from the hole centre) reaches the pin when its head rests on the wall.
sw_cx    = sw_x + sw_tip - sw_size[0] / 2;
sw_hy    = y_bay0 + pin_head[1] + (pin_p - prong_cl) + (sw_op - sw_ot);
sw_y0    = sw_hy - sw_face;              // actuator face
sw_pock  = [sw_cx - sw_size[0] / 2 - 0.5, sw_cx + sw_size[0] / 2 + 0.5];   // X range of the pocket in the bevel
// all X ranges where the cover-tongue slot is left solid: the contact-tab pockets
function slot_fills() = [for (i = [0 : len(contact_x) - 1]) if (contact_used[i])
                         [contact_x[i] - barrel_w, contact_x[i] + barrel_w]];
// One screw front, one rear, both on the centre line: the dovetail joint
// carries the sideways and twisting loads between neighbouring modules.
front_screw_y = y_lip + 2;           // flat-head screw in the channel ceiling
rear_screw_x  = pcb_hole[0] - pcb_w / 2;   // under the PCB's hole (PCB components face down: no mirroring)
rear_screw_y  = y_bay0 + 4 + pcb_hole[1];

module hole_y(d, l) {               // hole along Y: vertical when printed face-down, so plain round
    rotate([-90, 0, 0]) cylinder(d = d, h = l);
}
module hole_z(d, h) { translate([0, 0, -h]) cylinder(d = d, h = h + 2 * eps); }
// vertical (Z) hole that prints horizontally (rear face on the bed, -Y up): teardrop pointing -Y
module teardrop_z(d, h) {
    linear_extrude(h) hull() {
        circle(d = d);
        polygon([[-d / 2 / sqrt(2), -d / 2 / sqrt(2)], [d / 2 / sqrt(2), -d / 2 / sqrt(2)], [0, -d / sqrt(2)]]);
    }
}

// ------------------- interlocking dovetail (XZ profile, extruded along Y) --
// c = clearance; x = 0 is where the dovetail starts to widen.
// offset(r) offset(delta=-r) rounds the convex (tip) corners.
module dovetail_2d(c = 0, neck = 0) {
    offset(r = jt_r + c) offset(delta = -(jt_r + c)) polygon([
        [-neck - eps, jt_zc - jt_root / 2 - c], [0, jt_zc - jt_root / 2 - c],
        [jt_d + c, jt_zc - jt_tip / 2 - c], [jt_d + c, jt_zc + jt_tip / 2 + c],
        [0, jt_zc + jt_root / 2 + c], [-neck - eps, jt_zc + jt_root / 2 + c]
    ]);
}
// keeps the region behind a 45 deg plane: y >= y0 + (x - x0) * dir
module bevel_45(x0, y0, dir = 1) {
    translate([x0, y0, -60]) linear_extrude(120)
        polygon([[-100 * dir, -100], [100 * dir, 100], [100 * dir, 500], [-100 * dir, 500]]);
}
module joint_tongue() {     // on the right edge, reaches across the gap
    xm = mod_w / 2 + jt_gap;    // the neighbour's edge = groove mouth
    intersection() {
        translate([xm, total_l, 0]) rotate([90, 0, 0])
            linear_extrude(total_l) dovetail_2d(0, jt_gap + 0.5);
        bevel_45(xm, y_front + jt_front + jt_clear);
    }
}
module joint_groove() {     // cut into the left edge, open at the rear
    intersection() {
        translate([-mod_w / 2, total_l + 1, 0]) rotate([90, 0, 0])
            linear_extrude(total_l + 2) dovetail_2d(jt_clear, 1);
        bevel_45(-mod_w / 2, y_front + jt_front);
    }
}
module edge_bars() {
    for (sx = [-1, 1]) translate([sx > 0 ? mod_w / 2 - bar_w : -mod_w / 2, 0, bar_bot])
        cube([bar_w, total_l, plate_t - bar_bot]);
}

// ------------------- the rail profile (XZ), extruded along Y ----------
module rail_profile_2d() {
    // one side, mirrored. Origin = plate face (Z=0 is the plate underside here)
    for (m = [0, 1]) mirror([m, 0])
        polygon([
            [inner_x, 0], [outer_x, 0],
            [outer_x, -wall_h],
            [inner_x - lip_in, -wall_h],
            [inner_x - lip_in, -wall_h + lip_t],
            [inner_x, -wall_h + lip_t]
        ]);
}

module rails(len) {
    translate([0, len, 0]) rotate([90, 0, 0]) linear_extrude(len) rail_profile_2d();
}

// The lips start at y_lip with a 45 deg lead-in; in front of that the pack has no grooves.
module lip_front_cut() {
    for (m = [0, 1]) mirror([m, 0, 0])
        translate([0, 0, -wall_h - eps]) linear_extrude(lip_t + 2 * eps) polygon([
            [inner_x - lip_in - eps, -1], [inner_x + eps, -1],
            [inner_x + eps, y_lip - lead_in], [inner_x - lip_in - eps, y_lip]]);
}
// Front envelope of the pack: below the plate face the walls/bars slope away at 45 deg
// towards the front; in front of y_front only the nose remains.
module front_cut() {
    translate([60, 0, 0]) rotate([0, -90, 0]) linear_extrude(120)     // (z, y) polygon
        polygon([[eps, -1], [eps, y_slope], [-60, y_slope + 60], [-60, -1]]);
    difference() {
        translate([-60, -1, -60]) cube([120, y_front + 1, 120]);
        nose_prism();
    }
}
function nose_pts() = let(h = nose_w / 2) [
    [-h, y_front + 1], [-h, y_front], [-16.6, y_nose + 1.4], [-12.5, y_nose + 0.5], [-5, y_nose],
    [5, y_nose], [12.5, y_nose + 0.5], [16.6, y_nose + 1.4], [h, y_front], [h, y_front + 1]];
module nose_prism() { translate([0, 0, -eps]) linear_extrude(plate_t + 2 * eps) polygon(nose_pts()); }

// Contact block: fills the battery's contact pocket between the two prongs and
// carries the contact tabs. Front corners chamfered 45 deg (prints without support
// face-down, and guides the pack in).
module contact_block() {
    h = cblock_w / 2;
    translate([0, 0, -wall_h]) linear_extrude(wall_h + eps) polygon([
        [-h + cblock_ch, y_stop], [h - cblock_ch, y_stop], [h, y_stop + cblock_ch],
        [h, y_wall + eps], [-h, y_wall + eps], [-h, y_stop + cblock_ch]]);
}
// The wide part of the tongue (above the grooves) narrows to the groove width
// over its last wing_l mm: fill the corners of the channel to match.
module wing_tapers() {
    for (m = [0, 1]) mirror([m, 0, 0])
        translate([0, 0, -lip_gap - eps]) linear_extrude(lip_gap + 2 * eps) polygon([
            [inner_x + eps, y_wall - wing_l], [inner_x + eps, y_wall + eps],
            [inner_x - lip_in, y_wall + eps]]);
}

// Groove / slot cutter for the upright print (rear face on the bed, so -Y is up):
// a box [x0..x0+w] x [y0..y1] x [z0..z0+h] that is open on one side ("open" = "-x", "+x",
// "-z" or "+z"); its upper end (y0) is a 45 deg slope that closes towards the open side, so the
// roof never overhangs into thin air.
module groove45(x0, w, y0, y1, z0, h, open) {
    d = (open == "-z" || open == "+z") ? h : w;   // depth measured from the open side
    hull() {
        if (open == "+z") {
            translate([x0, y0 - d, z0 + h - eps]) cube([w, y1 - y0 + d, eps]);
            translate([x0, y0, z0]) cube([w, y1 - y0, h]);
        } else if (open == "-z") {
            translate([x0, y0, z0]) cube([w, y1 - y0, eps]);            // open side starts at y0 - d
            translate([x0, y0 - d, z0]) cube([w, y1 - y0 + d, eps]);
            translate([x0, y0, z0 + h - eps]) cube([w, y1 - y0, eps]);
        } else {
            xo = open == "-x" ? x0 : x0 + w - eps;   // face on the open side
            translate([xo, y0 - d, z0]) cube([eps, y1 - y0 + d, h]);
            translate([x0, y0, z0]) cube([w, y1 - y0, h]);
        }
    }
}

// ---------------------------- slot module -----------------------------
module slot_module() {
    col = 7;  // corner columns in the bay
    difference() {
        union() {
            // mounting plate (full module width, with a rear screw tab)
            translate([-mod_w / 2, 0, 0]) cube([mod_w, total_l, plate_t]);
            // edge bars carrying the interlocking joint
            edge_bars();
            if (joint_right) joint_tongue();
            // rails
            rails(y_wall + eps);
            // end wall across the channel (the prong tips stop against it)
            translate([-outer_x, y_wall, -wall_h]) cube([2 * outer_x, stop_t, wall_h + eps]);
            contact_block();
            wing_tapers();
            // electronics bay shell
            translate([-bay_x - bay_wall, y_bay0 - eps, -bay_h])
                cube([2 * (bay_x + bay_wall), cage_l + eps, bay_h + eps]);
            // full-length fillets from the rail walls to the plate (stiffening; inside the trough)
            for (m = [0, 1]) mirror([m, 0, 0])
                translate([outer_x - eps, 0, -wall_h])
                    hull() {
                        cube([eps, y_bay0, wall_h]);
                        translate([trough_x - 0.9 - outer_x, 0, wall_h - eps]) cube([eps, y_bay0, eps]);
                    }
        }

        // groove for the neighbour's tongue
        if (joint_left) joint_groove();

        // lips only where the pack has grooves; front envelope of the pack
        lip_front_cut();
        front_cut();

        // latch pocket in the nose (profile from the reference holder; open at the tip)
        translate([latch_w / 2, 0, 0]) rotate([0, -90, 0]) linear_extrude(latch_w)    // (z, y) polygon
            polygon(concat([[-eps, rail_len - latch_prof[0][0]]],
                           [for (q = latch_prof) [q[1], rail_len - q[0]]],
                           [[-eps, rail_len - front_l + eps]]));

        // crimp-tab pockets: a slot for the flat tab at the front, a wedge-shaped window
        // the locking lance springs into, then a 45 deg taper where the side ears sit
        // (forward stop) and the pocket for the barrel and wire straight back into the bay;
        // a slit in the tab plane lets the ears through.
        // Pushed in from the bay until the ears sit on the taper; the battery pushes it
        // against that stop. With lance_window = false the tab is glued in from the bay side
        // (the lance only gets pressed flat); otherwise the lance clicks in behind a ledge.
        for (i = [0 : len(contact_x) - 1]) if (contact_used[i]) let (x = contact_x[i], zc = -contact_z,
                ya = y_stop - contact_len + tab_flat, h = tab_w + 0.3, ts = tab_t + 0.15,
                he = ear_w + 0.4,
                sd = x < 0 ? 1 : -1,                                     // barrel/lance side: towards the centre
                xf = x + sd * ts / 2,                                    // blade face on that side
                x0 = sd > 0 ? x - ts / 2 : x + ts / 2 - barrel_w,         // pocket [x0, x0 + barrel_w], flush with the slot
                yb = ya + barrel_w - ts - 0.15,                          // end of the 45 deg taper
                yl0 = y_stop - contact_len + lance_root - 0.3,           // lance window: root ...
                yl1 = y_stop - contact_len + lance_end + 0.15,           // ... to the ledge it catches on
                lw = lance_h + 0.4) {
            translate([x - ts / 2, y_stop - cblock_ch - eps, zc - h / 2]) cube([ts, ya - y_stop + cblock_ch + eps, h]);
            if (lance_window) hull() {                                     // lance window (wedge: no overhang)
                translate([xf - (sd > 0 ? eps : 0), yl0, zc - h / 2]) cube([eps, eps, h]);
                translate([sd > 0 ? xf - eps : xf - lw, yl1 - eps, zc - h / 2]) cube([lw + eps, eps, h]);
            }
            hull() {
                translate([x - ts / 2, ya - eps, zc - h / 2]) cube([ts, eps, h]);
                translate([x0, yb, zc - h / 2]) cube([barrel_w, eps, h]);
            }
            translate([x0, yb, zc - h / 2]) cube([barrel_w, y_bay0 + wall_h + 1 - yb, h]);
            // slit for the side ears in the tab plane, behind the stop; open at the bottom
            // (the ears reach to 0.4 mm above the block's underside: no skin worth keeping)
            // (same width as the blade slot and flush with the barrel pocket: no thin steps)
            translate([x - ts / 2, ya, -wall_h - 1]) cube([ts, y_bay0 + wall_h + 1 - ya, wall_h + 1 - contact_z + he / 2]);
        }

        // push-pin channel through the end wall
        translate([sw_x - pin_wh[0] / 2 - 0.2, y_wall - eps, -sw_z - pin_wh[1] / 2 - 0.2])
            cube([pin_wh[0] + 0.4, stop_t + 2 * eps, pin_wh[1] + 0.4]);
        // 2x M2 pilot holes up into the plate for the switch (lying flat under the plate)
        for (dx = [-sw_hole, sw_hole]) translate([sw_cx + dx, sw_hy, 6]) hole_z(1.8, 6);
        // pocket for the switch, the lever and the pin head in the end-wall bevel
        // (its roof, the end wall's rear face, bridges ~14 mm when printed)
        translate([sw_pock[0], y_bay0 - eps, -wall_h - eps])
            cube([sw_pock[1] - sw_pock[0], wall_h + 1, wall_h + eps]);

        // bay cavity, open to the rear and the bottom (the clip-on cover closes both)
        difference() {
            translate([-bay_x, y_bay0 - 2 * eps, -bay_h - eps]) cube([2 * bay_x, cage_l + 3 * eps, bay_h + eps]);
            // 45 deg bevel behind the end wall: printed standing on the rear face, the
            // end wall's rear face would otherwise be a 10 mm overhang
            translate([bay_x + eps, 0, 0]) rotate([0, -90, 0]) linear_extrude(2 * bay_x + 2 * eps)   // (z, y)
                polygon([[eps, y_bay0 - 3 * eps], [eps, y_bay0 + wall_h], [-wall_h, y_bay0 - 3 * eps]]);
        }
        // slot in the end wall's underside for the cover's front tongue
        // (left solid across the switch's screw holes and the contact-tab pockets, slot_fills();
        // short bits stay at the edges and between them)
        difference() {
            // (z, y) profile: 1.6 mm wide, with a 45 deg V roof for the fingers' pointed edges
            translate([tongue_w / 2 + 0.4, 0, 0]) rotate([0, -90, 0]) linear_extrude(tongue_w + 0.8) polygon([
                [-wall_h - eps, y_bay0 - 1.7], [-wall_h - eps, y_bay0 - 0.1],
                [-wall_h + tongue_h + 0.3 - 0.8, y_bay0 - 0.1], [-wall_h + tongue_h + 0.3, y_bay0 - 0.9],
                [-wall_h + tongue_h + 0.3 - 0.8, y_bay0 - 1.7]]);
            for (f = slot_fills()) translate([f[0], y_bay0 - 5, -wall_h - 1]) cube([f[1] - f[0], 6, tongue_h + 2]);
        }
        // rectangular windows through the side walls for the cover's spring-tab hooks, as for the
        // controller lid's snaps with snap_skin = 0 (press the hooks in from outside to release)
        for (m = [0, 1]) mirror([m, 0, 0])
            translate([bay_x - eps, cov_tab_y() - 0.5, tab_z[1] - 3.4]) cube([bay_wall + 1, tab_l + 1, 3.9]);
        // 45 deg V furrow in the plate for the cover's pointed back edge (0.3 mm clearance)
        translate([bay_x, 0, 0]) rotate([0, -90, 0]) linear_extrude(2 * bay_x) polygon([   // (z, y)
            [-eps, cov_back_y() - 0.3 - eps], [-eps, cov_back_y() + cov_t + 0.3 + eps],
            [cov_t / 2 + 0.3, cov_back_y() + cov_t / 2]]);
        // card guides for the PCB (stop 4 mm short of the end stop)
        for (m = [0, 1]) mirror([m, 0, 0])
            groove45(bay_x - eps, 1.2, y_bay0 + 4.4, y_bay0 + cage_l + 1, -pcb_z - pcb_t - 0.2, pcb_t + 0.4, "-x");

        // mounting screws (vertical). Front: flat-head, countersunk flush into the
        // channel ceiling (fit before the battery goes in). Rear: pan-head in the rear tab.
        translate([0, front_screw_y, plate_t + eps]) hole_z(screw_d, plate_t + 1);
        translate([0, front_screw_y, -csk_recess - 1]) cylinder(d = csk_d, h = 1 + eps);
        translate([0, front_screw_y, -csk_recess - eps]) cylinder(d1 = csk_d, d2 = 0, h = csk_d / 2);
        // rear screw: inside the bay, under the PCB's screwdriver hole
        translate([rear_screw_x, rear_screw_y, plate_t + eps]) hole_z(screw_d, plate_t + 1);

        // status LED in the front bezel: round holes (vertical when printed face-down).
        // Counterbore for body + flange from the front, a lip as flange stop, and a
        // wider bore behind for the solder joints.
        wy = y_front + bezel_l - wire_ch - 1;   // wire channel position along Y
        gx = led_x - wire_ch / 2;               // wire groove (shelf side) above the LED
        translate([led_x, y_front - eps, led_z]) rotate([-90, 0, 0]) cylinder(d = led_cb_d, h = led_cb_l + eps);
        translate([led_x, y_front + led_cb_l - eps, led_z]) rotate([-90, 0, 0]) cylinder(d = led_lip_d, h = led_lip_l + 2 * eps);
        translate([led_x, y_front + led_cb_l + led_lip_l, led_z]) rotate([-90, 0, 0])
            cylinder(d = led_bore_d, h = bezel_l - led_cb_l - led_lip_l - 1);
        // ... wires go straight up into a groove on the shelf side of the plate and back to the bay
        translate([led_x - wire_ch / 2, wy, led_z]) cube([wire_ch, wire_ch, plate_t - led_z + eps]);
        translate([gx, wy, plate_t - wire_gd]) cube([led_x + wire_ch / 2 - gx, wire_ch, wire_gd + eps]);
        translate([gx, wy, plate_t - wire_gd]) cube([wire_ch, y_bay0 + 18 - wy, wire_gd + eps]);
        groove45(bay_x - col - 8, gx + wire_ch - (bay_x - col - 8), y_bay0 + 12, y_bay0 + 18, plate_t - wire_gd,
                 wire_gd + eps, "+z");
        translate([bay_x - col - 8, y_bay0 + 12, -bay_wall]) cube([wire_ch, wire_ch + 1, plate_t + bay_wall + eps]);
    }
}
function cov_back_y() = total_l - 0.8 - cov_t;          // inner face of the cover's back face
function cov_tab_y() = y_bay0 + tab_back;              // start of the spring tabs along Y (front corners)

// Clip-on U-shaped bay cover: front face + floor + back face. Fit it after the module is
// screwed on and the I2C cable is threaded through its hole and plugged in: rear first - push
// the back face forward onto the XT30 noses with the front tilted down, then swing the front up
// until the tongue is in the slot under the end wall and the two spring tabs at the front
// corners click into the side walls. To remove it, press the hooks in through the windows
// in the side walls. Print with the floor on the bed.
module slot_cover() {
    w2 = bay_x - cov_cl;            // half width (fits between the side walls)
    yf = y_bay0 + 0.2;              // front face, just behind the end wall
    difference() {
        union() {
            // front face, a web forward under the end wall, and the tongue up into its slot
            translate([-w2, yf, -bay_h]) cube([2 * w2, cov_t, bay_h - wall_h - 0.2]);
            // its top edge follows the end wall's 45 deg bevel (0.2 mm off it), except where the
            // crimp barrels sit in the bevel
            difference() {
                translate([w2, 0, 0]) rotate([0, -90, 0]) linear_extrude(2 * w2) polygon([   // (z, y)
                    [-wall_h - 0.2 - eps, yf], [-wall_h - 0.2 - eps, yf + cov_t],
                    [-wall_h - 0.3 + (yf + cov_t - y_bay0), yf + cov_t], [-wall_h - 0.3 + (yf - y_bay0), yf]]);
                for (i = [0 : len(contact_x) - 1]) if (contact_used[i])
                    translate([contact_x[i] - barrel_w - 0.5, yf - 1, -wall_h - 0.2]) cube([2 * barrel_w + 1, cov_t + 2, 5]);
            }
            // web: its underside slopes at 45 deg from the front face (prints without overhang)
            translate([tongue_w / 2, 0, 0]) rotate([0, -90, 0]) linear_extrude(tongue_w)    // (z, y) polygon
                polygon([[-wall_h - 0.2, y_bay0 - 1.5], [-wall_h - 0.2, yf + cov_t],
                         [-wall_h - 0.6 - (yf + cov_t - y_bay0 + 1.5), yf + cov_t],
                         [-wall_h - 0.6 - (yf - y_bay0 + 1.5), yf], [-wall_h - 0.6, y_bay0 - 1.5]]);
            // fingers up into the slot, with a 45 deg pointed edge like the back face's
            translate([tongue_w / 2, 0, 0]) rotate([0, -90, 0]) linear_extrude(tongue_w) polygon([   // (z, y)
                [-wall_h - 0.4, y_bay0 - 1.5], [-wall_h - 0.4, y_bay0 - 0.3],
                [-wall_h + tongue_h - 0.6, y_bay0 - 0.3], [-wall_h + tongue_h, y_bay0 - 0.9],
                [-wall_h + tongue_h - 0.6, y_bay0 - 1.5]]);
            // floor
            translate([-w2, yf, -bay_h]) cube([2 * w2, cov_back_y() + cov_t - yf, cov_t]);
            // back face, its top edge a 45 deg point that seats in the plate's V furrow
            translate([-w2, cov_back_y(), -bay_h]) cube([2 * w2, cov_t, bay_h + eps]);
            translate([w2, 0, 0]) rotate([0, -90, 0]) linear_extrude(2 * w2) polygon([   // (z, y)
                [0, cov_back_y()], [0, cov_back_y() + cov_t], [cov_t / 2, cov_back_y() + cov_t / 2]]);
            // spring tabs with hooks (lead-in on top, 45 deg latch face below: prints without
            // overhang, and lets go with a firm pull)
            for (m = [0, 1]) mirror([m, 0, 0]) {
                // tab: cov_t at the top, its inner face flaring out to cov_t + tab_root at the floor
                translate([0, cov_tab_y() + tab_l, 0]) rotate([90, 0, 0]) linear_extrude(tab_l) polygon([
                    [w2, -bay_h], [w2, tab_z[1]], [w2 - cov_t, tab_z[1]], [w2 - cov_t - tab_root, -bay_h + cov_t],
                    [w2 - cov_t - tab_root, -bay_h]]);
                translate([w2 - eps, cov_tab_y(), 0]) rotate([90, 0, 0]) mirror([0, 0, 1])
                    linear_extrude(tab_l) polygon([[0, tab_z[1] - 2 - cov_cl - hook], [cov_cl + hook, tab_z[1] - 2],
                                                   [cov_cl + hook, tab_z[1] - 1.4], [0, tab_z[1]]]);
            }
        }
        // tongue cut away where the slot is left solid (contact-tab pockets)
        for (f = slot_fills())
            translate([f[0] - 0.5, y_bay0 - 2, -wall_h - 0.5]) cube([f[1] - f[0] + 1, 2, tongue_h + 1]);
        // closed holes in the XT30 noses' outline: the cover is pushed forward onto the noses
        for (x = cov_xt30_x) let (w = xt30_nose[0] / 2 + xt30_cl, h = xt30_nose[1] / 2 + xt30_cl,
                                  c = xt30_nose[2], zc = -pcb_z - pcb_t - xt30_gap)
            translate([x, cov_back_y() - eps, zc]) rotate([-90, 0, 0]) linear_extrude(cov_t + 2 * eps)
                let (hb = h + cov_drop) polygon(c > 0
                    ? [[-w, -h], [w, -h], [w, hb - c], [w - c, hb], [-w + c, hb], [-w, hb - c]]
                    : [[-w, -h], [w, -h], [w, hb], [-w, hb]]);
        if (cov_vents) {
            // floor: two columns of slots along X, clear of the spring tabs and the front web
            for (y = [cov_tab_y() + tab_l + 2 : 2 * cov_vent_w + 1 : cov_back_y() - 5], s = [-1, 1])
                translate([s > 0 ? 2 : -w2 + 6, y, -bay_h - eps]) cube([w2 - 8, cov_vent_w, cov_t + 2 * eps]);
            // back face: a row above the PCB, and one below it (component side) between the XT30 and I2C holes
            for (x = [-w2 + 4 : 2 * cov_vent_w : w2 - 4 - cov_vent_w]) {
                translate([x, cov_back_y() - eps, -pcb_z + 1.5]) cube([cov_vent_w, cov_t + 2 * eps, 5]);
                if (min([for (n = cov_xt30_x) abs(x + cov_vent_w / 2 - n)]) > xt30_nose[0] / 2 + xt30_cl + 3
                    && (x + cov_vent_w < cov_i2c[0] - 1.5 || x > cov_i2c[1] + 1.5))
                    translate([x, cov_back_y() - eps, -pcb_z - pcb_t - 1 - 6]) cube([cov_vent_w, cov_t + 2 * eps, 6]);
            }
        }
        // pack NTC holder: wire + spring hole and 2 x M2 clearance holes in the front face
        if (ntc_on) {
            translate([ntc_x, yf - eps, ntc_z]) rotate([-90, 0, 0]) cylinder(d = 4, h = cov_t + 2 * eps);
            for (dx = [-7.5, 7.5]) translate([ntc_x + dx, yf - eps, ntc_z]) rotate([-90, 0, 0]) cylinder(d = 2.4, h = cov_t + 2 * eps);
        }
        // closed hole for the I2C cable: thread the plug through before plugging it in
        translate([cov_i2c[0], cov_back_y() - eps, -cov_i2c[3]]) cube([cov_i2c[1] - cov_i2c[0], cov_t + 2 * eps, cov_i2c[3] - cov_i2c[2]]);
    }
}

// Test print: 20 mm slice of the rail profile incl. lead-in and latch recess
module gauge() {
    intersection() {
        slot_module();
        translate([-outer_x - 1, y_nose - 1, -wall_h - 1]) cube([2 * outer_x + 2, y_lip + 6 - y_nose + 1, wall_h + plate_t + 2]);
    }
}

// Test print: the end of the channel (contact block, prong pockets, end wall,
// contact slots). Slide the pack in and check it seats against the contact face.
module end_gauge() {
    intersection() {
        slot_module();
        translate([-outer_x - 1, y_stop - 6, -wall_h - 1]) cube([2 * outer_x + 2, y_bay0 - y_stop + 6, wall_h + plate_t + 2]);
    }
}

// --------------------------- controller box ---------------------------
// Tray for the controller board, plus (optional) a separate mains compartment for a
// Mean Well LOP-300/400 open-frame PSU. Base on the shelf, boards on standoffs.
// Low-voltage compartment: every connector group gets a U-notch open towards the lid,
// so all cables can be plugged in first and the lid put on afterwards:
//   left/right walls: slot cables 1-8 / 9-16, and OUT A/B (they run along the cable
//   channel behind the board); front wall: expansion (the ESP32's USB-C is inside, lid off).
// Mains compartment: closed walls, M20 cable gland (or IEC C14 inlet) in the rear wall,
// finger-safe vent slots; the PSU's 24 V leads pass the partition in one small notch.
// PSU data [L, W, H], first hole from the corner [x, y], hole spacing [x, y] (datasheets)
function psu_spec() = psu == "LOP-300" ? [[101.6, 50.8, 25.4], [3.175, 3.175], [95.25, 44.45]]
                                       : [[127, 76.2, 27.5], [5.7, 5.7], [115.6, 64.8]];
function has_psu() = psu != "none";
function ctl_ix() = max(ctl_pcb[0] + 2 * ctl_gap_x, has_psu() ? psu_spec()[0][0] + 2 * psu_gap : 0);
function ctl_iz() = 48;   // room above the board for the ESP32, PSU leads, and airflow
function ctl_y1() = ctl_wall + ctl_gap + ctl_pcb[1] + (has_psu() ? ctl_chan : ctl_gap);  // end of LV cavity
function psu_y0() = ctl_y1() + part_t;                                                   // start of PSU cavity
function psu_y1() = psu_y0() + psu_spec()[0][1] + 2 * psu_gap + (mains_entry == "gland" ? mains_bay : 0);
function ctl_o() = [ctl_ix() + 2 * ctl_wall, (has_psu() ? psu_y1() : ctl_y1()) + ctl_wall, ctl_iz() + ctl_wall];
function ctl_pcb_xy(p) = [p[0] - ctl_pcb[0] / 2, ctl_wall + ctl_gap + p[1]];   // board -> box coords
function psu_xy0() = [-psu_spec()[0][0] / 2, psu_y0() + psu_gap];              // PSU board corner
function psu_holes() = [for (i = [0, 1], j = [0, 1])
    psu_xy0() + psu_spec()[1] + [i * psu_spec()[2][0], j * psu_spec()[2][1]]];
// lid ears: [side, y of the ear's start]; mid pair at the partition for the long box
function ctl_ears() = let(o = ctl_o())
    lid_snap ? (lid_mains_screws ? [[-1, o[1] - 22], [1, o[1] - 22]] : [])
             : concat([[-1, 3], [1, 3], [-1, o[1] - 22], [1, o[1] - 22]], has_psu() ? [[-1, psu_y0() + 2], [1, psu_y0() + 2]] : []);
function ctl_pz() = ctl_wall + ctl_standoff + 1.6;      // controller board top face
function cable_z() = ctl_pz() + cable_floor;
// wall cutouts: [wall, from, to, z_bot, z_fin]; open to the lid so the PCB drops in straight down,
// then the lid's tongue-and-groove fins close each cutout down to z_fin right above the connector.
function ctl_notches() = let(pz = ctl_pz()) concat(
    // L/R: 2x dual-port RJ45 (RJHSE538002, 13.5 mm tall) + 1x XT30PW-F (5.2 mm tall), flush with outer walls
    [["L", ctl_pcb_xy([0, 1.0])[1],  ctl_pcb_xy([0, 70.2])[1], pz - 0.3, pz + 14.0],
     ["L", ctl_pcb_xy([0, 74.0])[1], ctl_pcb_xy([0, 85.0])[1], pz - 0.3, pz + 5.8],
     ["R", ctl_pcb_xy([0, 1.0])[1],  ctl_pcb_xy([0, 70.2])[1], pz - 0.3, pz + 14.0],
     ["R", ctl_pcb_xy([0, 74.0])[1], ctl_pcb_xy([0, 85.0])[1], pz - 0.3, pz + 5.8]],
    [["F", ctl_pcb_xy([70.5, 0])[0], ctl_pcb_xy([79.0, 0])[0], cable_z(), cable_z() + cable_gap]],   // expansion header
    has_psu() ? [] : [["B", ctl_pcb_xy([14, 0])[0], ctl_pcb_xy([92, 0])[0], cable_z(), cable_z() + cable_gap]]);
// snaps: [wall, position along it]
function ctl_snaps() = let(o = ctl_o(), ym = (psu_y0() + psu_y1()) / 2)
    concat([["F", -46], ["F", 38], ["B", -30], ["B", 30]], has_psu() ? [["L", ym], ["R", ym]] : []);
// a block in the plane of a wall: along = [a, b], z = [z0, z1], inset = clearance off the
// along-ends, t = [t0, t1] depth into the wall from its outside face
module wall_block(w, a, b, z0, z1, inset = 0, t = [-0.01, 0]) {
    o = ctl_o(); tw = ctl_wall + t[1] - t[0];
    if (w == "L") translate([-o[0] / 2 + t[0], a + inset, z0]) cube([tw, b - a - 2 * inset, z1 - z0]);
    if (w == "R") translate([o[0] / 2 - ctl_wall - t[1], a + inset, z0]) cube([tw, b - a - 2 * inset, z1 - z0]);
    if (w == "F") translate([a + inset, t[0], z0]) cube([b - a - 2 * inset, tw, z1 - z0]);
    if (w == "B") translate([a + inset, o[1] - ctl_wall - t[1], z0]) cube([b - a - 2 * inset, tw, z1 - z0]);
}
// local frame of a wall's inside face: origin on the face at "pos", +Y into the box
module at_wall(w, pos) {
    o = ctl_o(); ix = ctl_ix();
    if (w == "F") translate([pos, ctl_wall, 0]) children();
    if (w == "B") translate([pos, o[1] - ctl_wall, 0]) mirror([0, 1, 0]) children();
    if (w == "L") translate([-ix / 2, pos, 0]) rotate([0, 0, -90]) children();
    if (w == "R") translate([ix / 2, pos, 0]) rotate([0, 0, 90]) children();
}
module controller_box() {
    o = ctl_o();
    top = o[2];
    ix = ctl_ix();
    pz = ctl_wall + ctl_standoff + 1.6;      // PCB top surface
    difference() {
        union() {
            translate([-o[0] / 2, 0, 0]) cube(o);
            // shelf mounting flanges
            for (sx = [-1, 1]) translate([sx * (o[0] / 2 + 6) - 6, 0, 0]) cube([12, o[1], 4]);
            // lid ears (outside the walls, on solid wall), each with a 45 deg gusset
            // down to the wall so it prints without support (box printed base down)
            for (e = ctl_ears())
                hull() {
                    translate([e[0] * (o[0] / 2 + 4) - 4, e[1], top - 10]) cube([8, 8, 10]);
                    translate([e[0] > 0 ? o[0] / 2 - eps : -o[0] / 2, e[1], top - 10 - 8.5]) cube([eps, 8, eps]);
                }
        }
        // low-voltage cavity
        translate([-ix / 2, ctl_wall, ctl_wall]) cube([ix, ctl_y1() - ctl_wall, ctl_iz() + eps]);
        // mains cavity
        if (has_psu()) translate([-ix / 2, psu_y0(), ctl_wall]) cube([ix, psu_y1() - psu_y0(), ctl_iz() + eps]);
        // shelf screws in the flanges (clear of the lid ears above)
        for (sx = [-1, 1]) for (y = has_psu() ? [25, ctl_y1() - 30, o[1] - 35] : [25, o[1] - 35])
            translate([sx * (o[0] / 2 + 6), y, -eps]) cylinder(d = screw_d, h = 5);
        for (e = ctl_ears())
            translate([e[0] * (o[0] / 2 + 4), e[1] + 4, top - 6]) cylinder(d = 4.2, h = 6 + eps);
        // ---- connector & cable cutouts, open towards the lid; the lid's fins close them down to n[4]
        for (n = ctl_notches()) {
            wall_block(n[0], n[1], n[2], n[3], top + 1, 0, [-1, 1]);
            // grooves in the notch's vertical edges: the lid fin's tongues slide down in them
            let(g = (ctl_wall - fin_groove[0]) / 2) {
                wall_block(n[0], n[1] - fin_groove[1], n[1] + eps, n[4] - 0.3, top + 1, 0, [g, -g]);
                wall_block(n[0], n[2] - eps, n[2] + fin_groove[1], n[4] - 0.3, top + 1, 0, [g, -g]);
            }
        }
        // ---- USB-C of the ESP32 module: hole for the receptacle, pocket for the plug from outside
        if (usb_wall) let(ux = ctl_pcb_xy([esp_x, 0])[0], uz = ctl_pz() + usb_h) {
            translate([ux, -1, uz]) rotate([-90, 0, 0])
                linear_extrude(ctl_wall + 2) offset(r = 1.6) offset(delta = -1.6) square(usb_hole, center = true);
            translate([ux, -1, uz]) rotate([-90, 0, 0])
                linear_extrude(1 + ctl_wall - usb_skin) offset(r = 1.5) offset(delta = -1.5) square(usb_plug, center = true);
        }
        // ---- power LED in the front wall, thinned from inside for its snap-in clips
        if (power_led) {
            translate([led_pos[0] - led_cut[0] / 2, -1, led_pos[1] - led_cut[1] / 2]) cube([led_cut[0], ctl_wall + 2, led_cut[1]]);
            if (led_panel_t < ctl_wall)
                translate([led_pos[0] - led_cut[0] / 2 - 3, led_panel_t, led_pos[1] - led_cut[1] / 2 - 3])
                    cube([led_cut[0] + 6, ctl_wall, led_cut[1] + 6]);
        }
        // ---- pockets for the lid's snap hooks, closed on the outside by snap_skin (opened with the
        // pry slots); snap_skin = 0 makes them windows through the wall
        if (lid_snap) for (sn = ctl_snaps()) at_wall(sn[0], sn[1]) {
            let(d = snap_skin > 0 ? ctl_wall - snap_skin : ctl_wall + 1)
                translate([-(snap_w + 1) / 2, -d, top - snap_l - 0.2]) cube([snap_w + 1, d + 0.01, snap_l - 8.7 + 0.2 + 0.2]);
            // pry chamfer: a screwdriver pushed down through the lid's slot wedges the wall outwards,
            // off the hook
            translate([pry_w / 2, 0, 0]) rotate([0, -90, 0]) linear_extrude(pry_w) polygon([   // (z, y)
                [top + eps, eps], [top + eps, -pry_ch - eps], [top - pry_ch - eps, eps]]);
        }
        if (has_psu()) {
            // 24 V leads from the PSU output terminals (right end) through the partition
            translate([ix / 2 - psu_gap - 22, ctl_y1() - eps, top - psu_lead_slot]) cube([14, part_t + 2 * eps, psu_lead_slot + 1]);
            // mains entry in the rear wall, next to the PSU's AC input (left end): an M20 cable
            // gland for the hard-wired flex (default), or an IEC C14 inlet with fuse + switch
            if (mains_entry == "gland")
                translate([-ix / 2 + psu_gap + 4 + 14, o[1] + eps, ctl_wall + 5 + 14]) rotate([90, 0, 0])
                    cylinder(d = gland_d, h = ctl_wall + 2 * eps, $fn = 64);
            if (mains_entry == "iec")
                translate([-ix / 2 + psu_gap + 4, o[1] - ctl_wall - eps, ctl_wall + 5]) cube([iec_cut[0], ctl_wall + 2 * eps, iec_cut[1]]);
            if (mains_entry == "iec" && iec_panel_t < ctl_wall)   // thinner wall around the cut-out, for the snap-in clips
                translate([-ix / 2 + psu_gap + 4 - 2, o[1] - ctl_wall - eps, ctl_wall + 5 - 2])
                    cube([iec_cut[0] + 4, ctl_wall - iec_panel_t + eps, iec_cut[1] + 4]);
            // vent slots in both side walls of the mains compartment (low and high rows)
            // (upper row ends 2 mm below the lid's snap windows)
            for (sx = [-1, 1]) for (y = [psu_y0() + 14 : 6 : psu_y1() - 8]) for (z = [ctl_wall + 4, ctl_wall + 20])
                translate([sx > 0 ? o[0] / 2 - ctl_wall - eps : -o[0] / 2 - eps, y, z])
                    cube([ctl_wall + 2 * eps, vent_w, min(14, top - snap_l - 0.2 - 2 - z)]);
        }
    }
    // board standoffs (M3 heat-set inserts)
    for (h = ctl_holes) translate([ctl_pcb_xy(h)[0], ctl_pcb_xy(h)[1], ctl_wall - eps])
        difference() { cylinder(d = 7, h = ctl_standoff); translate([0, 0, 1]) cylinder(d = 4.2, h = ctl_standoff); }
    // PSU standoffs (M3 heat-set inserts). The PSU's earth-marked hole gets PE (ring lug).
    if (has_psu())
        for (h = psu_holes()) translate([h[0], h[1], ctl_wall - eps])
            difference() { cylinder(d = 7.5, h = psu_standoff); translate([0, 0, 1]) cylinder(d = 4.2, h = psu_standoff); }
}
// lid as installed (on top of the box); controller_lid() turns it over for printing
module controller_lid_installed() {
    o = ctl_o();
    ix = ctl_ix();
    top = o[2];
    difference() {
        union() {
            translate([-o[0] / 2, 0, top]) cube([o[0], o[1], 2.4]);
            for (e = ctl_ears())
                translate([e[0] * (o[0] / 2 + 4) - 4, e[1], top]) cube([8, 8, 2.4]);
            // locating lips in the inside corners
            lips_y = has_psu() ? [ctl_wall + 0.3, psu_y0() + 0.3, o[1] - ctl_wall - 8.3]
                               : [ctl_wall + 0.3, o[1] - ctl_wall - 8.3];
            for (sx = [-1, 1]) for (y = lips_y)
                translate([sx > 0 ? ix / 2 - 8.3 : -ix / 2 + 0.3, y, top - 3]) cube([8, 8, 3 + eps]);
            // fins that close the connector/cable cutouts down to n[4]
            for (n = ctl_notches()) {
                wall_block(n[0], n[1], n[2], n[4], top + eps, 0.3, [0.15, -0.15]);
                // tongues into the grooves (0.2 mm play all round)
                let(g = (ctl_wall - fin_groove[0] + 0.4) / 2) {
                    wall_block(n[0], n[1] - fin_groove[1] + 0.2, n[1] + 0.3 + eps, n[4], top + eps, 0, [g, -g]);
                    wall_block(n[0], n[2] - 0.3 - eps, n[2] + fin_groove[1] - 0.2, n[4], top + eps, 0, [g, -g]);
                }
            }
            // snap tabs with a hook at the tip (45 deg lead-in, flat catch)
            if (lid_snap) for (sn = ctl_snaps()) at_wall(sn[0], sn[1]) {
                translate([snap_w / 2, 0, 0]) rotate([0, -90, 0]) linear_extrude(snap_w) polygon([   // (z, y)
                    [top - snap_l, 0.2], [top + eps, 0.2], [top + eps, 0.2 + snap_t_base], [top - snap_l, 0.2 + snap_t]]);
                translate([snap_w / 2, 0, 0]) rotate([0, -90, 0]) linear_extrude(snap_w) polygon([
                    [top - snap_l, 0.2 + eps], [top - snap_l + snap_hook, 0.2 - snap_hook],
                    [top - 8.7, 0.2 - snap_hook], [top - 8.7, 0.2 + eps]]);
            }
        }
        for (e = ctl_ears())
            translate([e[0] * (o[0] / 2 + 4), e[1] + 4, top - 1]) cylinder(d = 3.4, h = 10);
        if (lid_snap) for (sn = ctl_snaps()) at_wall(sn[0], sn[1])
            translate([-pry_w / 2, -ctl_wall - 1, top - 1]) cube([pry_w, ctl_wall + 1.2, 2.4 + 2]);
        // vent slots above the regulator / bus switch area
        for (i = [0:7]) translate([-30 + i * 8, ctl_y1() - 26, top - 1]) cube([3, 18, 5]);
        // above the PSU: the fan's grille and screw holes, or plain vent slots (finger-safe width)
        if (has_psu() && psu_fan) {
            fc = [0, (psu_y0() + psu_y1()) / 2];                // fan centred over the mains compartment
            intersection() {
                translate([fc[0], fc[1], top - 1]) cylinder(d = fan_size - 6, h = 5, $fn = 96);
                for (y = [-fan_size / 2 : vent_w + 2.5 : fan_size / 2])
                    translate([fc[0] - fan_size / 2, fc[1] + y, top - 1]) cube([fan_size, vent_w, 5]);
            }
            for (dx = [-1, 1], dy = [-1, 1])
                translate([fc[0] + dx * fan_hole_pitch / 2, fc[1] + dy * fan_hole_pitch / 2, top - 1])
                    cylinder(d = fan_hole_d, h = 10, $fn = 24);
            // slot for the fan's 4-pin plug into the low-voltage side (to J7, right of the ESP32)
            translate([fan_size / 2 + 7 - 6, ctl_y1() - 7 - 3, top - 1]) cube([12, 6, 5]);
        } else if (has_psu())
            for (y = [psu_y0() + psu_gap + 6 : 6 : psu_y1() - psu_gap - 6])
                translate([-psu_spec()[0][0] / 2 + 12, y, top - 1]) cube([psu_spec()[0][0] - 24, vent_w, 5]);
    }
}
module controller_lid() rotate([0, 180, 0]) translate([0, 0, -(ctl_o()[2] + 2.4)]) controller_lid_installed();
// for previews: the PSU as a block
module dummy_psu() {
    if (has_psu()) color("darkgreen", 0.8)
        translate([psu_xy0()[0], psu_xy0()[1], ctl_wall + psu_standoff]) cube(psu_spec()[0]);
}

// ------------------------------ output --------------------------------
// Print orientation for the slot module: REAR FACE ON THE BED (Y -> Z).
// Every layer then contains the complete rail profile, so the load-bearing
// lips are strong; the bay walls reach the bed, the end wall has a 45 deg bevel
// behind it and the floor window a pointed front edge, so nothing needs support. Use PETG/ASA, 4 walls, 30 % gyroid.

// generic 5 mm LED (T-1 3/4) for the previews: 5.0 body, 5.8 x 1 mm flange,
// 8.6 mm flange-to-tip, 4 leads 0.5 mm square trimmed to 5 mm
// Push pin for the microswitch, printed lying on its side (T profile on the bed).
// adj = extra head thickness: longer pin = the lever clicks earlier.
// flat = false: in place, tip at the origin, pointing -Y, centred on Z.
module switch_pin(adj = 0, flat = true) {
    l  = stop_t + pin_p;                  // shaft: tip to head
    th = pin_head[1] + adj;
    pts = [[0, -pin_wh[1] / 2], [l, -pin_wh[1] / 2], [l, -pin_head[0] / 2], [l + th, -pin_head[0] / 2],
           [l + th, pin_head[0] / 2], [l, pin_head[0] / 2], [l, pin_wh[1] / 2], [0, pin_wh[1] / 2]];
    if (flat) linear_extrude(pin_wh[0]) translate([0, pin_head[0] / 2]) polygon(pts);   // (y, z) on the bed
    else translate([-pin_wh[0] / 2, 0, 0]) rotate([90, 0, 90]) linear_extrude(pin_wh[0]) polygon(pts);
}
// NTC plunger, face (towards the pack) at z = 0: printed face down, so the face is bed-flat.
// Glue the bead into the face pocket with thermal epoxy (flush), leads back through the slot.
module ntc_plunger() {
    n = ntc_nose; f = ntc_flange; c = 0.8;   // c: 45 deg chamfer on the face edge
    difference() {
        union() {
            cylinder(d1 = n[0] - 2 * c, d2 = n[0], h = c);
            translate([0, 0, c]) cylinder(d = n[0], h = n[1] - c);
            translate([0, 0, n[1]]) cylinder(d1 = n[0], d2 = f[0], h = (f[0] - n[0]) / 2);
            translate([0, 0, n[1] + (f[0] - n[0]) / 2]) cylinder(d = f[0], h = f[1]);
        }
        translate([0, 0, -eps]) cylinder(d = ntc_bead[0], h = ntc_bead[1] + eps);
        translate([-ntc_leads[0] / 2, -ntc_leads[1] / 2, -eps]) cube([ntc_leads[0], ntc_leads[1], 20]);
    }
}
// NTC holder tube, foot (cover side) at z = 0, front lip at the top: printed standing on its foot.
// The lip's underside is a 45 deg cone (no overhang); the plunger goes in from the foot end.
function ntc_tube_l() = (y_bay0 + 0.2) - ntc_tube_y;    // cover front face (yf) -> tube front
module ntc_holder() {
    l = ntc_tube_l(); od = ntc_bore + 2 * ntc_tube_t; lip = ntc_nose[0] + 0.4; ft = ntc_foot;
    difference() {
        union() {
            translate([-ft[0] / 2, -ft[1] / 2, 0]) cube([ft[0], ft[1], ft[2]]);
            cylinder(d = od, h = l);
        }
        translate([0, 0, -eps]) cylinder(d = ntc_bore, h = l - 2);
        translate([0, 0, l - 2 - eps]) cylinder(d1 = ntc_bore, d2 = lip, h = (ntc_bore - lip) / 2 + eps);
        translate([0, 0, -eps]) cylinder(d = lip, h = l + 2 * eps);
        for (dx = [-7.5, 7.5]) translate([dx, 0, -eps]) cylinder(d = 1.8, h = ft[2] + 2 * eps);
    }
}
module dummy_led() {
    color("white", 0.9) rotate([90, 0, 0]) {
        cylinder(d = 5.8, h = 1);
        cylinder(d = 5, h = 8.6 - 2.5);
        translate([0, 0, 8.6 - 2.5]) sphere(d = 5);
    }
    color("silver") for (i = [0:3]) translate([-1.9 + i * 1.27, 0, -0.25]) cube([0.5, 5, 0.5]);
}
module dummy_battery() {
    color("forestgreen", 0.85) translate([-43, 3, -wall_h - 75]) cube([86, rail_len - 3, 75]);
    color("forestgreen", 0.85) for (m = [0, 1]) mirror([m, 0, 0])
        translate([trough_x + 0.5, 3, -wall_h - eps]) cube([43 - trough_x - 0.5, rail_len - 3, wall_h - body_top + eps]);
    color("darkgreen", 0.85) translate([-chan_w / 2 + 0.3, 3, -wall_h + 0.2])
        cube([chan_w - 0.6, rail_len - 3, wall_h - 0.5]);
}

if (part == "slot") rotate([-90, 0, 0]) translate([0, -total_l, 0]) slot_module();   // rear face on the bed
else if (part == "slot_cover") translate([0, 0, bay_h]) slot_cover();   // floor on the bed
else if (part == "gauge") rotate([-90, 0, 0]) translate([0, -(y_lip + 6), 0]) gauge();
else if (part == "end_gauge") rotate([-90, 0, 0]) translate([0, -y_bay0, 0]) end_gauge();
else if (part == "controller") controller_box();
else if (part == "controller_preview") { controller_box(); dummy_psu(); }
else if (part == "controller_lid") controller_lid();
else if (part == "controller_closed") { controller_box(); color("steelblue", 0.6) controller_lid_installed(); }
else if (part == "controller_lid_check") intersection() { controller_box(); translate([0, 0, 0.01]) controller_lid_installed(); }
else if (part == "single") slot_module();
else if (part == "ntc_plunger") ntc_plunger();
else if (part == "ntc_holder") ntc_holder();
// cut through the NTC holder at its axis, 8 Ah pack seated (plunger pushed back), seen from the left
else if (part == "ntc_section") intersection() {
    union() {
        color("lightgray") slot_module();
        color("dimgray") slot_cover();
        color("orange") translate([ntc_x, y_bay0 + 0.2, ntc_z]) rotate([90, 0, 0]) ntc_holder();
        color("red") translate([ntc_x, 63.0, ntc_z]) rotate([-90, 0, 0]) ntc_plunger();
        color("darkgreen") translate([-pcb_w / 2, y_bay0 + 4.4, -pcb_z - pcb_t]) cube([pcb_w, pcb_l, pcb_t]);
        color("forestgreen", 0.6) translate([ntc_x - 15, 30, -body_top - 0.3 - 57]) cube([30, 33, 57]);   // 8 Ah body
    }
    translate([ntc_x - 50, 0, -70]) cube([50, 200, 100]);
}
else if (part == "switch_pins") for (i = [0 : len(pin_adj) - 1]) translate([0, i * 8, 0]) switch_pin(pin_adj[i]);
// cut through the switch, pin and end wall at the pin (pack seated), seen from the left
else if (part == "switch_section") {
    color("steelblue") translate([sw_x + 0.3, 0, 0]) rotate([0, -90, 0]) linear_extrude(0.3)   // the cut face only
        projection(cut = true) rotate([0, 90, 0]) translate([-sw_x, 0, 0]) slot_module();
    color("dimgray") translate([sw_cx - sw_size[0] / 2, sw_y0, -sw_size[2]]) cube(sw_size);
    color("gold") for (dx = [-sw_hole, sw_hole]) translate([sw_cx + dx, sw_hy, -sw_size[2] - 1.3]) cylinder(d = 2, h = 10);
    color("silver") translate([sw_x, y_wall - prong_cl, -sw_z]) switch_pin(0, flat = false);
    color("red") translate([sw_cx - sw_size[0] / 2, sw_hy - sw_op + sw_ot - 0.4, -sw_size[2] + 0.6])   // lever, pressed
        cube([sw_size[0] + 0.5, 0.4, sw_size[2] - 1.2]);
    color("darkgreen") translate([-pcb_w / 2, y_bay0 + 4.4, -pcb_z - pcb_t]) cube([pcb_w, pcb_l, pcb_t]);
}
// cut through the LED bezel with the LED in place
else if (part == "led_section") intersection() {
    union() { slot_module(); translate([led_x, y_front + led_cb_l, led_z]) dummy_led(); }
    translate([led_x - 30, y_front - 10, -20]) cube([30, 40, 40]);
}
// two neighbours overlapped: renders EMPTY if the joint does not collide
// cross-section through two neighbours at y = 60 (for checking the joint fit)
else if (part == "joint_section") projection(cut = true) rotate([-90, 0, 0]) translate([0, -60, 0])
    for (i = [0, 1]) translate([i * pitch, 0, 0]) slot_module();
// 20 mm test pieces of both edges (tongue + groove) to check the joint clearance
else if (part == "joint_gauge") rotate([90, 0, 0]) translate([0, -y_front, 0]) for (sx = [-1, 1])
    translate([-sx * (mod_w / 2 - 20), 0, 0]) intersection() {
        slot_module();
        translate([sx > 0 ? mod_w / 2 - bar_w - 2 : -mod_w / 2 - 1, y_front - 1, bar_bot - 1])
            cube([bar_w + 3 + jt_gap + jt_d + 1, 21, plate_t - bar_bot + 2]);
    }
else if (part == "joint_check") intersection() { slot_module(); translate([pitch, 0, 0]) slot_module(); }
else if (part == "assembly") {
    // the right-hand module is shown half slid on, to show the dovetail joint
    for (i = [0:2]) translate([(i - 1) * pitch, i == 2 ? -80 : 0, 0]) {
        color("lightgray") slot_module();
        color("dimgray") slot_cover();
        if (i != 1) dummy_battery();
    }
    translate([2.4 * pitch, 0, plate_t]) mirror([0, 0, 1]) color("silver") controller_box();
    %translate([-1.6 * pitch, -10, plate_t]) cube([4.2 * pitch, mod_l + 40, 18]); // shelf
}
