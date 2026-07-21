// SCK 3.0 Sensor Carrier - compact DESKTOP WEDGE enclosure concept (v3)
// Everything CONTAINED inside the shell. Tracker e-ink tilts up on the front
// face; carrier + 21700 on the floor; SEN5x + Grove sensors on an interior
// vented shelf above the electronics. All cabled (Option A). Units mm.
$fn = 32;
show_labels = true;

// ---- parts ----
carrier   = [92, 62, 1.6];
cell_d    = 21.5; cell_l = 70;
tracker   = [48, 34, 11];
eink      = [50, 24, 1.5];
sen5x     = [41, 41, 13];
grove_mod = [20, 20, 10];

// ---- compact body sized to CONTAIN just carrier + 21700 (sensors go EXTERNAL) ----
wall = 2.5; clr = 2;
W = carrier.x + 2*wall + 2*clr;     // ~104 (carrier 95mm along X)
D = carrier.y + 2*wall + 2*clr;     // ~84  (carrier 75mm along Y)
Hb = wall + carrier.z + cell_d + 4;  // body just clears the 21700 (~30)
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
    // 4 mounting posts at the carrier's hole positions
    for (p=[[6,6],[89,18],[6,56],[86,56]])
        translate([ox+p[0], oy+p[1], 0]) color("Gray") difference(){ cylinder(h=wall+1,d=6); translate([0,0,-1]) cylinder(h=wall+3,d=2.7); }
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
    // grommets on the BACK wall for the external sensor Grove cables
    for(x=[20,W/2,W-20]) translate([x, D-1, wall+8]) cube([6,wall+2,5]);
    // USB-C left side
    translate([-1, D/2, wall+5]) cube([wall+2, 10, 4]);
}

// ================= EXTERNAL sensors on the back face (cabled in) =================
module external_sensors() {
    // SEN5x pod on the back, with its own vent slots (drawn as a bay)
    translate([ox+6, D+2, wall]) { blk([sen5x.x, sen5x.z, sen5x.y],"DarkSlateGray");
        world_lbl("SEN5x PM (clip-on)", ox+6+sen5x.x/2, D+2+sen5x.z, wall+sen5x.y+0.3, 3); }
    // small Grove sensors clipped along the back beside it
    for(i=[0:2]) translate([ox+58, D+2, wall+i*24]) blk([grove_mod.x, grove_mod.z, grove_mod.y],"Teal");
    world_lbl("Grove sensors (plug-in)", ox+58+grove_mod.x/2, D+2+grove_mod.z, wall+3*24+2, 2.6);
}
module tracker_front() {
    translate([W/2, wall+2, Hb+6]) rotate([90-tilt,0,0]) {
        translate([-tracker.x/2,-tracker.y/2,-tracker.z]) blk(tracker,"RoyalBlue");
        translate([-eink.x/2,-eink.y/2,0.2]) blk([eink.x,eink.y,eink.z],"WhiteSmoke");
        lblflat("WIO TRACKER L1 e-ink", 0,0, eink.z+0.3, 2.6);
    }
}

internals();
tracker_front();
external_sensors();
shell();
