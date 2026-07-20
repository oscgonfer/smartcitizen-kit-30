// SCK 3.0 Sensor Carrier - compact DESKTOP WEDGE enclosure concept
// Front face tilts the Wio Tracker L1 e-ink toward the user; carrier + 21700
// in the body; SEN5x + Grove sensors in a vented side bay. All cabled (Option A).
// Units mm. Parametric.  $fn low for fast preview.
$fn = 32;
show_labels = true;

// ---- parts ----
carrier   = [95, 75, 1.6];
cell_d    = 21.5; cell_l = 70;
tracker   = [48, 34, 11];
eink      = [50, 24, 1.5];   // 2.13" active window
sen5x     = [41, 41, 13];
grove_mod = [20, 20, 10];
wall = 2.5;

// ---- enclosure envelope ----
W = 101;              // width (X)
D = 85;               // depth (Y), y=0 is the FRONT
Hb = 30;              // body height (holds carrier + cell)
Hf = 58;              // front peak height (display panel top)
tilt = 18;            // display tilt from vertical

module lbl(s,x,y,z,sz=3) if(show_labels) color("black")
    translate([x,y,z]) rotate([90,0,0]) linear_extrude(0.4)
        text(s,size=sz,halign="center",valign="center",font="Liberation Sans:style=Bold");
module lblflat(s,x,y,z,sz=3) if(show_labels) color("black")
    translate([x,y,z]) linear_extrude(0.4) text(s,size=sz,halign="center",valign="center",font="Liberation Sans:style=Bold");
module blk(d,c,a=1) color(c,a) cube(d);

// ================= INTERNALS =================
module internals() {
    // carrier PCB flat on floor, Grove edge toward the LEFT side
    translate([wall+1, wall+3, wall]) { blk([carrier.y,carrier.x,carrier.z],"SeaGreen");
        lblflat("CARRIER PCB", carrier.y/2, carrier.x/2, carrier.z+0.2, 4); }
    // 21700 along the BACK, lying in X
    translate([W/2, D-wall-cell_d/2-1, wall+1.6+cell_d/2])
        rotate([0,90,0]) color("Silver") cylinder(h=cell_l,d=cell_d,center=true);
    lbl("21700", W/2, D-cell_d/2-3, wall+cell_d, 4);

    // SEN5x in vented bay, RIGHT side, standing
    translate([W-wall-sen5x.z-2, wall+6, wall+2]) rotate([0,90,0]) blk([sen5x.y,sen5x.x,sen5x.z],"DarkSlateGray");
    lbl("SEN5x", W-14, wall+sen5x.x/2, wall+22, 3.2);
    // small Grove sensors in the same vented zone
    for(i=[0:2]) translate([W-wall-14, wall+8+i*22, wall+1]) blk(grove_mod,"Teal");
}

// ================= WEDGE SHELL =================
// side profile (Y-Z): box body + tilted front panel
module wedge_solid() {
    hull() {
        translate([0,0,0]) cube([W, D, Hb]);            // body block
        // front-top edge raised (tilted panel top)
        translate([0, -tan(tilt)*(Hf-Hb), Hb]) cube([W, 0.1, Hf-Hb]);
    }
}
module shell() color("LightSteelBlue",0.13) difference() {
    wedge_solid();
    translate([wall,wall,wall]) resize([W-2*wall, D-2*wall, Hf]) wedge_solid();
    // e-ink window on the tilted front face
    translate([W/2, 3, Hb+8]) rotate([90-tilt,0,0]) translate([-eink.x/2,-eink.y/2,-2])
        cube([eink.x, eink.y, wall*3]);
    // vent grilles on the RIGHT side (over the sensor bay)
    for(z=[6:4:26]) translate([W-1,wall+4,wall+z]) cube([wall+2, sen5x.x-4, 2]);
    // USB-C slot on the LEFT side
    translate([-1, D/2, wall+6]) cube([wall+2, 10, 4]);
}

// ================= TRACKER on the tilted front face =================
module tracker_front() {
    translate([W/2, wall+2, Hb+8]) rotate([90-tilt,0,0]) {
        translate([-tracker.x/2,-tracker.y/2,-tracker.z]) blk(tracker,"RoyalBlue");
        translate([-eink.x/2,-eink.y/2,0.2]) blk([eink.x,eink.y,eink.z],"WhiteSmoke");
        lblflat("WIO TRACKER L1 (e-ink)", 0, 0, eink.z+0.3, 2.8);
    }
}

internals();
tracker_front();
shell();
lbl("VENTED BAY ->", W-8, wall+2, wall+34, 2.6);
