// SCK 3.0 Sensor Carrier - shared enclosure massing model
// Holds: carrier PCB + 21700 + Wio Tracker L1 E-ink + plug-in sensors
// (Option A: everything cabled, one printed case). First-pass layout to
// visualize the whole assembly. Units mm. Parametric - tweak and re-render.
$fn = 48;

// ---- component dimensions ----
carrier   = [95, 75, 1.6];   // carrier PCB
cell_d    = 21.5;            // 21700 diameter
cell_l    = 70;             // 21700 length
holder_h  = 4;              // cell sits this far above PCB (Keystone 1121)
tracker   = [48, 34, 11];    // Wio Tracker L1 board + components
eink      = [59, 29, 1.5];   // 2.13" e-ink (detachable, overhangs the board)
sen5x     = [41, 41, 13];    // SEN55 PM sensor module
grove_mod = [20, 20, 10];    // Grove sensor module (SCD41/BME280/SHT41)
stand_h   = 26;             // standoff height to clear the 21700
wall      = 2.5;
gap       = 1.5;            // clearance between parts and walls

// ---- helper ----
module blk(d, c, a=1) color(c, a) cube(d);

// ================= ASSEMBLY LAYOUT =================
// carrier PCB flat in XY; 21700 along the "bottom" strip, electronics/Tracker above.
module assembly() {
    // carrier PCB
    blk(carrier, "SeaGreen");

    // 21700 cell in holder along the lower strip (carrier y ~ 45..75)
    translate([carrier.x/2, 60, carrier.z + holder_h + cell_d/2])
        rotate([0,90,0]) color("Silver") cylinder(h=cell_l, d=cell_d, center=true);
    // holder end plates (just for bulk)
    for (x=[6, 89]) translate([x, 60, carrier.z]) blk([4, cell_d+2, holder_h+2], "DimGray");

    // boost + protection cluster (bulk block, mid strip)
    translate([40, 33, carrier.z]) blk([40, 12, 6], "SaddleBrown");

    // edge connectors (Grove x4 + SEN5x + battery JST) along top edge y~9
    for (x=[13,32,51,70]) translate([x-6, 2, carrier.z]) blk([12,14,7], "Gold");        // Grove
    translate([3, 19, carrier.z]) blk([44,10,7], "Peru");                                // SEN5x conn
    translate([54, 19, carrier.z]) blk([33,9,7], "Peru");                                // battery JST

    // ---- Wio Tracker L1 mounted on standoffs above the electronics strip ----
    translate([24, 4, carrier.z + stand_h]) {
        blk(tracker, "RoyalBlue");                       // Tracker board
        translate([(tracker.x-eink.x)/2, tracker.y-2, tracker.z])
            blk(eink, "WhiteSmoke");                     // e-ink display (overhangs)
    }
    // standoffs
    for (p=[[26,6],[70,6],[26,36],[70,36]])
        translate([p.x, p.y, carrier.z]) color("Gray") cylinder(h=stand_h, d=4);

    // ---- plug-in sensors (cabled; shown where they'd mount) ----
    translate([carrier.x+gap+6, 8, 0]) blk(sen5x, "DarkSlateGray");        // SEN5x beside
    for (i=[0:2]) translate([carrier.x+gap+2, 46+i*23, 0]) blk(grove_mod, "Teal"); // Grove sensors stacked
}

// ================= ENCLOSURE SHELL (translucent) =================
inner = [carrier.x + sen5x.x + gap*3,
         carrier.y + gap*2,
         stand_h + tracker.z + eink.z + gap*2];
module shell() {
    color("LightSteelBlue", 0.18)
    translate([-wall-gap, -wall-gap, -wall])
    difference() {
        cube([inner.x + 2*wall, inner.y + 2*wall, inner.z + wall]);
        translate([wall, wall, wall]) cube(inner);
        // front window for the e-ink display
        translate([24+wall, -1, stand_h+wall-4])
            cube([eink.x, wall+2, eink.y+4]);
    }
}

assembly();
shell();
