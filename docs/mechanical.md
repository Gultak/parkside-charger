# Mechanical design

![3 modules + controller box, seen from below/front](img/assembly_below.png)
![Rear view with dummy batteries, bay covers and controller box](img/assembly_rear.png)
![One slot module from the battery side: rails with lips, nose with the latch pocket, countersunk screws, contact slots, switch pin channel, LED, dovetail edge bars](img/slot_from_front_below.png)
![Front end: the lips start with a lead-in, walls and edge bars slope away, only the nose with the latch pocket reaches forward; LED in the front face of the right edge bar](img/slot_front_nose.png)
![End of the channel: contact block with chamfered corners, prong pockets on both sides, tapered corners above the lips, switch pin channel in the end wall](img/channel_end.png)
![Cross-section through two neighbouring modules: the sliding dovetail](img/joint_section.png)
![Top-view section at the front of the joint: 45° bevel on the tongue and the groove end](img/joint_bevel_top_section.png)
![Slot module from below/rear without its cover: the bay is open at the bottom and rear; slot under the end wall, grooves for the cover's spring tabs](img/slot_cable_access.png)
![Clip-on bay cover: front face with the tongue, floor, back face with cable cut-outs open at the top, spring tabs near the rear](img/slot_cover.png)
![Inside the bay: 45° bevel behind the end wall, with the contact slots and the microswitch pocket](img/bay_bevel.png)
![Print orientation: rear face on the bed, nose on top](img/slot_print.png)
![Controller box: low-voltage side with cable notches open towards the lid, closed mains compartment for the LOP-300 (green) with cable gland hole and vent slots](img/controller_box.png)

## Concept

- **One printed module per battery** (89.6 mm wide, 132 mm deep from the nose tip to the rear
  face, 44 mm tall; the XT30 plugs and the chain cable need about 25 mm more behind it). Modules
  sit side by side at an **90 mm pitch** (batteries measured at 85 mm or less; you take them out
  from below, so no finger room is needed): a row of 7 needs **63.0 cm** of shelf (with the end modules, nothing sticks out). The controller drives up to 16 slots
  through two 24 V outputs; the build here is **two rows of 7** (14 slots) on two shelves, one chain each.
- **Neighbouring modules slot into each other** with a **sliding dovetail** that runs along the
  full length of each side. Every module has a tongue on its right edge and a groove on its left
  edge. The groove is closed for the first 3 mm at the front, so a module slid onto its neighbour
  stops with its front edge flush. This locks the row sideways and in height, and keeps every
  rail exactly parallel. Each layer of the print contains the full dovetail profile (front face on
  the bed), so it prints strong and without support. The tongue's front end and the groove's
  closed end are both **bevelled at 45°, rising towards the back**, so neither has a flat
  overhang. The bevels also form the front stop: a full contact face, not just an edge. The
  tongue's edges are **rounded** (`jt_r` = 1 mm), and the groove follows with r + clearance, so
  the joint slides smoothly and doesn't catch on elephant's foot or blobs.
- The battery **slides in from the front and hangs from two rails**, as it does on a tool. The
  front end copies the reference holder: the pack only has grooves over the last ~29 mm before
  the contact face, so the **lips start there** (45° lead-in). In front of that the pack rises: the
  rail walls and edge bars **slope away at 45°**, and the frame's front edge sits 45.5 mm in front
  of the contact face. Only a **nose** (41 mm wide, tapering to ~25 mm) reaches 9.5 mm further
  forward over the latch. The pack's latch clicks into the **pocket in the nose** (25 mm wide,
  5 mm deep, open at the tip). Press the release button to pull the pack out.
- The pack's tongue does **not end square**: two prongs, one on each side of the contact pocket,
  reach 14 mm past the contact face, and the wide part above the grooves tapers to the groove
  width over the last 7 mm. The channel follows that shape (taken from a reference holder model).
  A **contact block** (29.6 mm wide, 45° chamfered front corners) fills the pocket between the
  prongs and **holds the contact tabs**. The prong tips stop against the **end wall**, which holds
  a **push pin for the presence microswitch**: the left prong's tip pushes it in. Behind it, an **electronics bay** holds the slot PCB in card guides. The board's
  components face down. The printed frame has only the side walls and the plate: the bay is
  open at the bottom and at the rear, and a **clip-on U-shaped cover** closes front, bottom and
  back (see *Cabling*). The cover is **vented** (2.5 mm slots): cool air comes in through the floor and
  leaves through the back face just below and above the PCB, which is the bay's hottest spot
  (about 1.3–1.6 W per slot at 1.5 A, about 1.8 W at the 2 A firmware cap; closed, the bay would run 20–40 K above the room).
  Behind the end wall there is a **45° bevel** (the contact slots go
  through it, and the microswitch and the pin's head sit in a pocket in it), so the module prints **standing on
  its rear face without any support**.
- A **5 mm RGB LED** sits in the **front face of the right edge bar**, inside the 10 mm plate
  (outside the area the pack rises into), and is inserted **from the front**. A 6.3 mm
  counterbore, 8.6 mm deep, takes the LED body, so the dome ends **flush** with the front face.
  Its 5.8 mm flange stops on a 5.0 mm lip. Behind the lip, a 7 mm bore holds the solder joints.
  The wires go up into a 5 × 3 mm groove on the shelf side of the plate, back to the bay.
  These are plain round holes: printed face-down they are vertical, so they don't need a teardrop
  shape.

  **Fitting the LED:**
  1. Push the 4 wires from the bay along the groove and down the channel.
  2. Bring them out through the LED hole in the front face.
  3. Trim the LED leads to about 5 mm. Solder the wires and cover each joint with 1.5 mm
     heat-shrink.
  4. Pull the wires back from the groove side and press the LED in until the flange seats. A drop
     of hot glue or CA glue holds it.

  ![Section through the LED bore and wire channel](img/led_bore_section.png)
- The **presence microswitch** (Omron D2F-01L, hinge lever) lies **flat under the plate** in the
  pocket in the bevel, with its lever facing the end wall, held by **2 × M2 × 10 self-tapping
  screws** driven up into the plate (Ø1.8 pilot holes, 6.5 mm apart). A printed **push pin**
  (3 × 2.4 mm, T-shaped head) slides in a channel through the end wall, in the middle of the left
  prong's tip. With no pack, the pin's head rests on the wall and the pin sticks out 2.5 mm into
  the prong pocket. The free lever just touches it. The seated pack's prong pushes it in 2 mm.
  Measured on Peter's D2F-01L, from the hole centre: the lever is at 8.0 mm free, clicks at
  7.0 mm, and is fully pressed at 5.0 mm. The seated pin holds it at 6.0 mm, 1 mm past the click
  and 1 mm before it bottoms. The switch body stays 3.2 mm and the screw heads about 1.7 mm above
  the slot PCB, which has only SMD parts on its underside there (J4 is at the other side).

  ![Section through the switch, push pin and end wall, pack seated](img/switch_section.png)

  **Fitting the switch** (before the slot PCB goes in, with the cover off):
  1. Solder two Dupont wires (about 10 cm, female end) to the switch's **COM** and **NO**
     terminals for J4.
  2. Push the pin into the channel from the bay side, head last.
  3. Hold the switch flat against the plate underside, lever towards the pin, terminals towards
     the rear, and drive the two M2 screws up through it into the plate. Don't overtighten (the
     holes are printed).
  4. Check: with nothing in front, the switch must be **open** and the pin must stick out; pushing the
     pin flush with the wall face must **click** it. `switch_pins.stl` prints three pins with
     heads 1.3, 1.8 and 2.3 mm thick: a thicker head clicks earlier. Use the 1.8 mm one; the
     others are spares for a switch that clicks later or earlier (seated lever at 6.5 / 5.5 mm).
  5. Plug the wires onto J4 when the board goes in.
- The **pack thermistor** (10k MF52-103, 2 mm bead, B 3435) presses against the pack's **front
  face** (the end that goes in first, below the tongue), which sits right next to the cells. The bead
  is glued into the face of a printed **plunger** (`ntc_plunger.stl`) that slides in a printed
  **tube** (`ntc_holder.stl`). The tube is screwed to the outside of the bay cover's front face and
  reaches forward under the end wall, 14 mm below the pack's top surface, in line with J7
  (`ntc_x`, `ntc_dz`). A pen spring inside pushes the plunger forward until its cone sits on the
  tube's lip. The seated pack pushes it back by about 2 mm (2 Ah / 4 Ah, sloped face) to 4.5 mm
  (8 Ah, vertical face), using Peter's measurements: the face is 15 mm behind the prong tips at the
  top (2/4 Ah sloping back to 20 mm at 30 mm down), and packs are 37 / 55 / 57 mm thick.
  The wires run back through the plunger, the spring and a hole in the cover into the bay, to J7.

  ![Section through the NTC holder, 8 Ah pack seated](img/ntc_section.png)

  **Fitting the thermistor:**
  1. Solder about 10 cm of thin wire (a cut Dupont jumper, female end) to each lead and heat-shrink
     the joints. Keep them slim: they pass through the spring.
  2. Thread the wires through the plunger's slot from the face side and pull the bead into its
     pocket. Glue it in **flush** with thermal epoxy (or CA, then a thin smear of thermal paste on
     the face). Optional: a 6 mm copper or aluminium disc (0.3–0.5 mm) glued over the face.
  3. Push the wires and the plunger, face first, into the tube from its foot end, then the pen
     spring (about 5 mm across, 20–25 mm long) behind it, with the wires through the spring.
  4. Thread the wires through the middle hole of the cover's front face from the outside and screw
     the tube's foot to the cover with **2 × M2 × 6** self-tapping screws from inside the bay.
  5. When you clip the cover on, plug the wires onto J7 (polarity doesn't matter). Leave RT1 off
     the slot board when J7 is used.
  6. Check with each pack type: the plunger must go back smoothly and spring out again when the pack
     comes out. CHECK that the face is flat at the plunger on your packs (no label edge or vents).
- A separate **controller box** holds the ESP32-C6 main board and, in its own closed mains
  compartment, the **Mean Well LOP-300-24** (or LOP-400-24) open-frame PSU (`psu` parameter;
  `psu = "none"` gives the old board-only tray). Mount it at least 5 cm away from the batteries.

## Measured so far (Parkside X20V)

| Measurement | Value | Model parameter |
|---|---|---|
| Tongue width (above the grooves) | 46.3 mm | `chan_w` = 46.9 |
| Groove depth / height | 4.5 / 5.4 mm | `lip_in` = 4.2, `lip_t` = 5.0 |
| Tongue top → groove | 4.8 mm | `lip_gap` = 5.1 |
| Battery body width | ≤ 85 mm (measured) | `pitch` = 90 |
| Rail length | 64 mm, tongue end (release button) to the contact face | `rail_len` = 64 |
| Latch tooth | Measured: 4 mm from the tongue end, 29 mm wide, 4 mm long, sticks up about as far as the top surface (4–5 mm) | The pocket copies the reference holder: `latch_w` = 25, profile `latch_prof` (5 mm deep, open at the nose tip) |
| Front end | From the reference holder: lips start 28.6 mm in front of the contact face; walls slope away at 45° and reach the plate face 43 mm in front of it; frame front 45.5 mm, nose tip 55 mm in front of it | `lip_l`, `lead_in`, `slope_l`, `front_l`, `nose_l`, `nose_w` |
| Tongue end | Prongs beside the contact pocket reach 14 mm past the contact face; pocket 30 mm wide, square (the reference holder had 4 mm chamfers, the original charger a square block); wide part tapers 4 mm over the last 7 mm (from the reference holder model) | `prong_l` = 14, `cblock_w` = 29.6, `cblock_ch` = 0.8, `wing_l` = 7 |
| Battery top surface | 4–5 mm below the tongue top, about as high as the latch tooth. Beside the tongue there is a trough down to below the grooves, at least ±34.9 mm wide (the reference holder fills it) | `body_top` = 4, `trough_x` = 34.9. Inside the trough: rail walls and ribs. Outside it, nothing reaches more than 3.5 mm below the tongue top: the edge bars, dovetail and LED sit in the 10 mm plate (`plate_t` = 10) |
| Contacts | 4 slots at an 8 mm pitch, 9.8 mm deep, 0.8 mm blades fit. Seen from the front (tongue pointing away): **+, ID, T, −**. Tabs for **+, ID and −** only; T is not used | `contact_x` = −12, −4, 4, 12; `contact_used`; `contact_len` = 9.0 (tab: `tab_w`, `tab_t`, `tab_flat`, `ear_w`, `lance_*`, `barrel_w`) |

![Section through two slots with the measured battery profile](img/battery_fit_section.png)

**Still to measure** (placeholders in the model):
- **Contact height (`contact_z`):** the centre of the contact slots, measured down from the
  tongue top.

## Step 1: measure your battery and calibrate the model

Parkside has not published the rail geometry, and packs differ slightly between generations. The
values in the model come from one measured pack; check them on yours. With calipers, measure:

| Parameter | What to measure on the pack |
|---|---|
| `chan_w` | Width of the raised "tongue" on top of the pack, above the side grooves, **+ 0.6 mm** |
| `lip_in` | Depth of the side grooves (how far the tool's rail goes in), **− 0.3 mm** |
| `lip_t` | Height of the side grooves, **− 0.4 mm** |
| `lip_gap` | Top of the tongue down to the top edge of the groove, **+ 0.3 mm** |
| `rail_len` | Front of the tongue (latch end) to the terminal face |
| `latch_w`, `latch_prof` | Width and depth profile of the latch pocket in the nose |
| `lip_l`, `slope_l`, `front_l`, `nose_l` | Where the grooves start, and where the pack rises at the latch end, measured forward from the contact face |
| `contact_x`, `contact_z` | Centre of each terminal slot: X from the pack's centre line, Z down from the top of the tongue |
| `tab_vertical` | Orientation of the terminal slots |

Then:

1. Print `stl/joint_gauge.stl` (two 20 mm pieces, about 10 min) and slide the tongue piece into
   the groove piece from the open end. It should slide firmly without play. If it binds, raise
   `jt_clear` (default 0.10 mm per side with a 5→9 mm profile; 0.2 and 0.15 with the older 5→7 mm
   profile were loose). If it is loose, lower it.
2. Print `stl/gauge.stl` (rear face down, about 20 min): the front 37 mm of the channel with the
   nose, latch pocket, sloped walls and the start of the lips. Slide it onto the pack from the
   front until the lips engage. It should run smoothly without wobbling up and down, nothing may
   touch the raised part of the pack around the latch, and the latch should click into the nose. Adjust, re-render, and repeat.
3. Print `stl/end_gauge.stl`: the last 28 mm of the channel with the contact block, prong
   pockets, end wall and contact slots, printed standing on its rear face. Slide the pack in: the
   prongs must reach the end wall freely, and the contact face must sit against the block. Put a
   push pin in its channel: the left prong must push it flush. Fit
   two crimped tabs (not glued yet) to check that they meet the pack's slots (`contact_z`) and
   reach deep enough into them to catch between the battery's contacts (`contact_len`).
4. Print **one** full slot module and test it with the contacts in place before printing ten.

Export the parts:

```bash
openscad -D 'part="slot"' -o slot.stl parkside_shelf_charger.scad
```

The other parts work the same way: `slot_cover`, `switch_pins`, `gauge`, `end_gauge`, `joint_gauge`, `controller`,
`controller_lid`. Use `part="assembly"` for a preview, `part="joint_section"` for a cross-section of
the joint, and `part="joint_check"`, which must render empty, to confirm neighbours don't collide.
For the end modules, add `-D joint_left=false` (leftmost, no groove) or `-D joint_right=false`
(rightmost, no tongue that sticks out).

## Printing

| Part | Qty | Orientation | Notes |
|---|---|---|---|
| `slot.stl` | 5 per row of 7 | **Rear face on the bed** (as exported) | **No supports.** Every layer contains the full rail and dovetail profile, so the lips that carry the battery are as strong as possible. Small spots to expect: the 14 mm bridge over the switch pocket, and the 3 mm, 53° catch face of the latch pocket. Use a brim, 4 walls, 30–40 % gyroid, 0.2 mm layers |
| `slot_end_left.stl` | 1 per row | same | Leftmost module (no groove). Optional: a normal `slot.stl` works too |
| `slot_end_right.stl` | 1 per row | same | Rightmost module (no protruding tongue). Use it, so the row stays within 63.0 cm |
| `joint_gauge.stl` | 1 | as exported | Tests the dovetail fit |
| `gauge.stl`, `end_gauge.stl` | 1 each | as exported (rear face down) | Test the front end + latch, and the channel end + contacts |
| `switch_pins.stl` | 1 per slot (3 pins, use one) | as exported (lying flat) | Push pins for the microswitch, three head thicknesses. PETG, 100 % infill |
| `ntc_plunger.stl` | 1 per slot | as exported (face on the bed) | Thermistor plunger; the bed side touches the pack, so keep it flat (no brim). PETG, 100 % infill |
| `ntc_holder.stl` | 1 per slot | as exported (foot on the bed) | Tube for the plunger, screwed to the bay cover. PETG |
| `slot_cover.stl` | 1 per slot | floor on the bed (as exported) | Clip-on bay cover. Print it in **PETG (V-0)**: the spring tabs need its flexibility |
| `controller.stl` | 1 | open side up | All cable notches open to the top, so no support is needed (the gland hole is a short bridge). Print the box with the PSU in **ASA, PC or flame-retardant (V-0) PETG**: the PSU's heatsinks get warm |
| `controller_lid.stl` | 1 | flat | |

**Material: PETG or ASA** (PC-FR if you can). Do **not** use PLA: it creeps under the constant
1 kg load and softens near 55 °C.

## Hardware per slot module

| Qty | Part |
|---|---|
| 1 | Wood screw **4 × 25 mm countersunk (flat head)**, front, in the centre of the channel ceiling. The head sits 0.4 mm below the surface so the battery slides over it |
| 1 | Wood screw **4 × 25 mm pan head**, at the rear, inside the bay above the PCB: drive it from below (cover off) through the 10 mm hole in the slot PCB. The plate is 10 mm thick, leaving 15 mm in an 18 mm shelf. The screw must stay at least 2 mm shorter than plate + shelf |
| 3 | **Contact tabs:** 6.3 mm (FASTON 250) male crimp tabs with a **locking lance** (the housing-lock type: a springy tongue punched out of the blade near its root), uninsulated, one each for +, ID and − (the T contact stays empty). Crimp each onto about 15 cm of **0.75 mm² (18 AWG) silicone wire** (red for +, black for −, any colour for ID) with an open-barrel crimper. Before the slot board goes in, push each tab **tip first from the bay side** into its pocket, with the barrel (and lance) facing the **middle** of the block, until the side ears sit on the taper. It then sticks out of the contact face by about 9 mm (`contact_len`). **Glue it in** from the bay side with a drop of epoxy or CA: the lance gets pressed flat in the slot and doesn't hold it (set `lance_window = true` for the old click-in pocket). The ears take the battery's push; the glue keeps the tab from falling out. Try the fit on the end gauge before gluing. The pockets are sized for tabs 6.2 × 0.7 mm, 14 mm from the tip to the ears (`tab_flat`), lance from 9 to 13 mm (`lance_root`, `lance_end`), standing 2 mm off the blade (`lance_h`), ears 8 mm across (`ear_w`): measure yours and adjust. |
| 1 | Microswitch **Omron D2F-01L** (hinge lever; the pocket is sized for the D2F body, 13 × 6.5 × 5.8 mm) + **2 × M2 × 10** self-tapping screws + 1 printed push pin (`switch_pins.stl`) |
| 1 | 5 mm (T-1¾) RGB LED, **common cathode**, diffused, e.g. Kingbright L-154A4SUREQBFZGEW. Any standard 5 mm LED with a 5.8 mm flange fits. 4-wire cable to the slot PCB |
| 1 | 10k NTC thermistor **MF52-103** (B 3435, 2 mm bead), 2 × 10 cm thin wire with a female Dupont end, thermal epoxy, a pen spring (about 5 mm across, 20–25 mm long), **2 × M2 × 6** self-tapping screws, printed plunger + tube (`ntc_plunger.stl`, `ntc_holder.stl`) |
| 1 | Slot PCB 72 × 47.5 mm (slides into the card guides from the rear) |

## Mounting

1. Shelf thickness: at least 16 mm of solid wood or chipboard. Eight 8 Ah packs weigh about 9 kg.
   Use 2 screws per module, one front and one rear, both on the centre line. The dovetail joint
   carries the sideways and twisting loads between neighbouring modules.
2. For fire protection on wooden shelves, first screw a 0.5–1 mm steel or aluminium sheet to the
   underside of the shelf, then mount the modules through it.
3. Mount the modules **from left to right**, one at a time:
   1. Screw the first (leftmost) module in place, square to the front edge of the shelf.
   2. Put the next module against the shelf underside about 20 cm further forward. Engage its
      groove (left edge, open at the rear) with the tongue of the module already mounted, and
      push it backwards until it stops. Its front edge is now flush.
   3. Drive its 2 screws: the countersunk one in the channel, and the pan-head one inside the bay,
      from below through the hole in the slot PCB (this works with the PCB fitted; the bay cover
      goes on afterwards).
   4. Repeat for the rest of the row. The 0.4 mm gap between the plates is intended.

   This requires about 20 cm of free space in front of the shelf edge, as you slide each module
   on. To replace a module later, unscrew it and slide it out to the front.
4. Wire it up (next section).

## Cabling: everything plugs in with the enclosures closed

Every external connector on both the slot modules and the controller box is right-angle and accessible from outside — no cables need to be threaded through cover holes or wall slits.

**Slot module.** The slot board's rear connectors (`J1` XT30PW-M, `J6` XT30PW-F, `J2` right-angle JST-XH `S4B-XH-A-1`) all protrude out the rear edge into cut-outs in the bay cover.
- **Open bay:** without its cover the bay is open at the bottom and the rear.
- **Clip-on cover** (front face, floor and back face in one U-shaped part, no screws):
  1. Leave the XT30 and I²C cables unplugged.
  2. **Rear first:** hold the cover with its front tilted down a few millimetres, so the front
     tongue is below the end wall. Hold the back face about 1 mm below its final height just
     behind the board and push the cover forward over the two **XT30 noses** and the **J2 JST-XH
     shroud**, then lift the back so its **45° pointed top edge** seats in the **V furrow** in the
     plate (the holes include 1.2 mm of drop clearance for this).
  3. Swing the front up: the **tongue** goes up into the slot under the end wall (three short
     pieces; the slot is solid at the contact pockets) and the two **spring tabs** at the front
     corners click into the windows in the side walls. The rear connector noses now hold the back
     face, and the back face keeps the board in its card guides.
  4. Plug in both XT30 cables and the 4-pin `XHP-4` I²C plug from behind.

  To take it off, unplug the XT30s and `J2`, press the two hooks in through the windows in the side
  walls (the tab grooves go right through), swing the front down, then pull the cover back off the
  noses.
- **Internal wiring:** the battery contacts, microswitch, LED and external NTC connect to the front
  of the board (`J3`/`J4`/`J5`/`J7`). Wire these once, before you slide the board in.

**Daisy chain & I²C harnesses:**
- Each slot's 24 V OUT (`J6`, XT30 female) goes to the next slot's IN (`J1`, XT30 male) with a short
  cable: a pre-made XT30 male-female extension, 16 AWG, 20 cm (about 8 cm of free wire is needed;
  tuck the slack behind the module). XT30s are polarised and gendered, so a cable can't be plugged
  in reversed or OUT to OUT.
- The controller's `J2` OUT A (left wall) feeds the first slot of row 1, and `J3` OUT B (right
  wall) feeds the first slot of row 2.
- Each of the 8 RJ45 ports on the controller carries **2 slots** over a Cat5e/Cat6 splitter cable
  (T568B on the RJ45 plug → two 4-pin `XHP-4` housings at the slots; pinout table in
  `electronics/controller-board/README.md`).

**Controller box** (122.5 × 195.0 × 50.4 mm with the LOP-300; 147.8 × 220.4 × 50.4 mm with the LOP-400). Two compartments:
- **Low-voltage side:** the 116 × 88 mm board sits on 4 standoffs (`ctl_holes = [[24, 84], [92, 84], [24, 4], [92, 4]]`) with its components facing the lid and only 0.85 mm side clearance (`ctl_gap_x`), so the protruding right-angle connectors (`3.25 mm` overhang = `0.85 + 2.4 mm` wall) sit **flush with the exterior left and right walls**:
  - **Left & right walls:** two open-top U-cutouts per side — one for the 2× dual-port RJ45 jacks (`J101`/`J102` left, `J103`/`J104` right; 14.0 mm above PCB) and one for the right-angle `XT30PW-F` (`J2` OUT A left, `J3` OUT B right; 5.8 mm above PCB). Drop the populated PCB straight down onto the standoffs, then snap the lid on: stepped tongue-and-groove fins (`fin_groove`) on the lid close each U-cutout cleanly right down onto the top of the connector shells, leaving zero open cable slits.
  - **Front wall** (opposite the mains entry): one small U-notch for the `J6` expansion header (closed to a 5 mm slot by a lid fin).
  - **ESP32 antenna and USB-C:** the ESP32-C6 D1's antenna end points at the front wall and
    stops 0.5 mm short of its inside face (it sticks out 3.5 mm over the board edge, for the WiFi
    range). Its USB-C points into the box, so USB is plugged in **with the lid off**; the board
    keeps a 15 × 9.5 mm area in front of the USB-C free of parts. There is no USB hole in the
    front wall any more (`usb_wall` = false; true brings back the old 9.6 × 4 mm hole and plug
    pocket for a module turned the other way). The USB-C centre is `usb_h` = 14.2 mm above the
    controller board's top face: 8.5 mm female sockets (Sullins PPTC081LFBN-RC), the 2.5 mm
    plastic spacer of the module's pins, 1.6 mm module board and 1.6 mm to the receptacle's centre.
  - **power LED** (`power_led`, Lumex SSI-LXMP059ID snap-in) in the front wall, centred above
    the ESP32 (`led_pos`): cut-out `led_cut` 6.6 × 4.6 mm, wall thinned to `led_panel_t` = 1.6 mm
    around it from inside.
- **Snap-in lid** (`lid_snap`), no screws: six tabs on the lid hook into pockets in the walls
  (two in the front wall, two in the rear wall, one in each side wall of the mains compartment,
  above the vent slots). The pockets are closed on the outside by a 1 mm skin (`snap_skin`), so
  the box looks smooth; `snap_skin = 0` makes them windows through the wall. The tabs taper from
  3.6 mm at the lid to 1.8 mm at the hook (`snap_t_base`, `snap_t`), so the bending spreads along
  them instead of breaking them off at the root. To open the lid, push a flat screwdriver down
  through the 8 mm slot in the lid edge above each snap (`pry_w`): it wedges on a 45° chamfer at
  the top of the wall (`pry_ch`) and bends the wall outwards, off the hook. `lid_mains_screws =
  true` adds two screws over the mains side if the box is anywhere others can reach. The lid is modelled as fitted (`controller_closed`) and exported
  turned over for printing; `controller_lid_check` must render empty (no collision between lid
  and box).
- **Mains side**, behind a closed partition: the PSU on four 6 mm M3 standoffs (heat-set inserts),
  a 20.5 mm hole for an **M20 cable gland** in the rear wall (`mains_entry = "gland"`), and 2.5 mm
  vent slots in both side walls. The lid carries a **90/92 mm fan** over the PSU (`psu_fan`, finger-safe
  grille, fastened with the fan's own self-tapping screws through 5.2 mm holes in the lid (`fan_hole_d`), a slot for its plug into the low-voltage side). The PSU leads
  pass the partition in a 14 × 10 mm slot at its top (`psu_lead_slot`). The charger is **hard-wired**: 3-core flex from a
  switched fused spur (3 A fuse) comes in through the gland, which clamps it. Use **round**
  cable (flat twin & earth doesn't seal or clamp properly in a round gland; M20 grips 6-12 mm). A 25 mm wiring bay (`mains_bay`) between the PSU and the rear wall
  holds the gland nut, the flex bend, the Wagos and the KSD301. (`mains_entry = "iec"`
  gives the cut-out for a 50 mm snap-in IEC C14 inlet with switch and fuse instead: 47.2 × 28.1 mm,
  wall thinned to `iec_panel_t` = 2 mm around it.) The PSU's 24 V leads
  pass the partition through one small notch next to its output terminals, to J1 (a 6-pin JST VH plug).
  - **L and N:** three **Wago 221** lever connectors: cable L → KSD301 → PSU L, and cable N → PSU N.
    The PSU side is a JST VHR-3 plug on its AC input (pin 1 L, pin 3 N) with short leads.
  - **PE:** the cable's earth (sleeved green/yellow if it is bare) into a fourth Wago, and from there
    a short stranded green/yellow lead with a crimped ring lug to the PSU's earth-marked mounting
    hole (under that screw, with a star washer). The datasheet requires it for class I. Leave the
    earth a little longer than L and N, so it is the last to tear off.
  - **Thermal cut-out** (KSD301, 70 °C, NC) in the L line, fixed with a cable tie or
    high-temperature adhesive against the PSU's heatsink; insulating sleeves on its terminals.
  - All mains wiring stays in this compartment. Solid or stranded ends go straight into the
    Wagos, no ferrules needed. The Wagos lie in the
    wiring bay behind the PSU.

Drop the controller board onto its standoffs, connect the internal PSU/fan/LED leads, snap the lid
shut, and plug the RJ45 and XT30 cables in from outside. Mount the box with its base against the
shelf, like the slot modules.
