// SCK 3.0 Sensor Carrier - compact DESKTOP WEDGE enclosure concept (v3)
// Everything CONTAINED inside the shell. Tracker e-ink tilts up on the front
// face; carrier + 21700 on the floor; SEN5x + Grove sensors on an interior
// vented shelf above the electronics. All cabled (Option A). Units mm.
$fn = 32;
show_labels = true;

// ---- parts ----
carrier   = [95, 75, 1.6];
cell_d    = 21.5; cell_l = 70;
tracker   = [48, 34, 11];
eink      = [50, 24, 1.5];
sen5x     = [41, 41, 13];
grove_mod = [20, 20, 10];

// ---- envelope sized to CONTAIN the carrier (95) + clearance ----
wall = 2.5; clr = 2;
W = carrier.x + 2*wall + 2*clr;     // ~104 (carrier 95mm along X)
D = carrier.y + 2*wall + 2*clr;     // ~84  (carrier 75mm along Y)
shelf_z = 17;                       // interior shelf height for sensors
Hb = shelf_z + max(sen5x.z, grove_mod.z) + 4;   // body just clears the shelf sensors
Hf = Hb + 26;                       // front display peak
tilt = 18;

module lblflat(s,x,y,z,sz=3) if(show_labels) color("black")
    translate([x,y,z]) linear_extrude(0.4) text(s,size=sz,halign="center",valign="center",font="Liberation Sans:style=Bold");
module blk(d,c,a=1) color(c,a) cube(d);

ox = wall+clr; oy = wall+clr;   // interior origin

// ================= INTERNALS (all within the envelope) =================
module internals() {
    // carrier PCB on the floor
    translate([ox, oy, wall]) { blk(carrier,"SeaGreen"); lblflat("CARRIER PCB",carrier.x/2,carrier.y/2,carrier.z+0.2,4); }
    // 21700 along the BACK strip
    translate([ox+carrier.x/2, oy+carrier.y-cell_d/2-1, wall+carrier.z+cell_d/2])
        rotate([0,90,0]) color("Silver") cylinder(h=cell_l,d=cell_d,center=true);
    lblflat("21700 CELL", ox+carrier.x/2, oy+carrier.y-cell_d/2-1, wall+carrier.z+cell_d+0.5, 3.5);
}

// (label helper for shelf parts, placed in world)
module world_lbl(s,x,y,z,sz=3) lblflat(s,x,y,z,sz);

// ================= WEDGE SHELL =================
module wedge_solid(w,d,hb,hf) hull() {
    cube([w, d, hb]);
    translate([0, -tan(tilt)*(hf-hb), hb]) cube([w, 0.1, hf-hb]);
}
module shell() color("LightSteelBlue",0.12) difference() {
    wedge_solid(W,D,Hb,Hf);
    translate([wall,wall,wall]) wedge_solid(W-2*wall, D-2*wall, Hb-wall, Hf-wall);
    // e-ink window on tilted front face
    translate([W/2, 2, Hb+6]) rotate([90-tilt,0,0]) translate([-eink.x/2,-eink.y/2,-2]) cube([eink.x,eink.y,wall*3]);
    // vent grilles: front-bottom (sensor intake) + right side (exhaust)
    for(x=[12:6:W-12]) translate([x, -1, wall+3]) cube([3, wall+2, 8]);
    for(z=[shelf_z-6:4:shelf_z+8]) translate([W-1, oy+4, z]) cube([wall+2, sen5x.x, 2]);
    // USB-C left side
    translate([-1, D/2, wall+5]) cube([wall+2, 10, 4]);
}

// ================= sensors on shelf (world coords) + Tracker front =================
module shelf_and_tracker() {
    // SEN5x
    translate([ox+3, oy+3, shelf_z]) blk(sen5x,"DarkSlateGray");
    world_lbl("SEN5x PM", ox+3+sen5x.x/2, oy+3+sen5x.y/2, shelf_z+sen5x.z+0.3, 3);
    // Grove sensors
    for(i=[0:2]) translate([ox+52, oy+3+i*23, shelf_z]) blk(grove_mod,"Teal");
    world_lbl("Grove sensors x3", ox+62, oy+3+grove_mod.y/2, shelf_z+grove_mod.z+0.3, 2.6);
    // Tracker on tilted front face
    translate([W/2, wall+2, Hb+6]) rotate([90-tilt,0,0]) {
        translate([-tracker.x/2,-tracker.y/2,-tracker.z]) blk(tracker,"RoyalBlue");
        translate([-eink.x/2,-eink.y/2,0.2]) blk([eink.x,eink.y,eink.z],"WhiteSmoke");
        lblflat("WIO TRACKER L1 e-ink", 0,0, eink.z+0.3, 2.6);
    }
}

internals();
shelf_and_tracker();
shell();
