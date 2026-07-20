// SCK 3.0 Sensor Carrier - shared enclosure LAYOUT STUDY (labeled)
// Option A: carrier PCB + 21700 + Wio Tracker L1 E-ink + plug-in sensors,
// all cabled, in one printed case. Units mm. Parametric.
// Render top view for the floor plan; iso for the 3D sense.
$fn = 40;
show_labels = true;
show_shell  = true;

// ---- component sizes ----
carrier   = [95, 75, 1.6];
cell_d    = 21.5; cell_l = 70; holder_h = 4;
tracker   = [48, 34, 11];
eink      = [59, 29, 1.5];
sen5x     = [41, 41, 13];
grove_mod = [20, 20, 10];
wall = 2.5; gap = 2;
stand_h = holder_h + cell_d + 4;   // clear the 21700

module lbl(s, x, y, z=1, sz=3.2)
    if (show_labels) color("black")
        translate([x, y, z]) linear_extrude(0.4)
            text(s, size=sz, halign="center", valign="center", font="Liberation Sans:style=Bold");

module blk(d,c,a=1) color(c,a) cube(d);

// ================= CARRIER + on-board parts (z from 0) =================
module carrier_stack() {
    blk(carrier, "SeaGreen");
    // 21700 along the BOTTOM strip (y 46..74), lying in X
    translate([carrier.x/2, 60, carrier.z+holder_h+cell_d/2])
        rotate([0,90,0]) color("Silver") cylinder(h=cell_l,d=cell_d,center=true);
    for (x=[6,89]) translate([x,60,carrier.z]) blk([4,cell_d+2,holder_h+2],"DimGray");
    // electronics (boost+protection) mid strip
    translate([28,30,carrier.z]) blk([44,12,6],"Chocolate");
    // Grove ports along FRONT edge (cables exit front, y=0 side)
    for (x=[13,32,51,70]) translate([x-6,1,carrier.z]) blk([12,13,7],"Gold");
    // SEN5x + battery connectors
    translate([4,17,carrier.z]) blk([42,9,7],"Goldenrod");
    translate([52,17,carrier.z]) blk([32,8,7],"Goldenrod");
    // labels (flat, readable from top)
    lbl("CARRIER PCB 95x75", 47, 68, carrier.z+0.1, 3.4);
    lbl("21700 CELL", 47, 60, carrier.z+holder_h+cell_d+0.5, 4);
    lbl("boost+protection", 28, 30, carrier.z+6.1, 2.6);
    lbl("Grove x4", 32, 6, carrier.z+7.1, 2.6);
    lbl("SEN5x conn", 20, 21, carrier.z+7.1, 2.2);
    lbl("bat->Tracker", 66, 21, carrier.z+7.1, 2.2);
}

// ================= TRACKER (stacked above the 21700, corner standoffs) =================
tracker_x = 24; tracker_y = 40;   // origin so it sits over the cell strip
module tracker_stack() {
    translate([tracker_x, tracker_y, carrier.z+stand_h]) {
        blk(tracker,"RoyalBlue");
        translate([(tracker.x-eink.x)/2, tracker.y-eink.y, tracker.z]) blk(eink,"WhiteSmoke");
        lbl("WIO TRACKER L1", tracker.x/2, tracker.y/2, tracker.z+0.1, 3.2);
        lbl("e-ink display", tracker.x/2, tracker.y+eink.y/2, tracker.z+eink.z+0.1, 2.6);
    }
    // standoffs at CLEAR board corners (outside the holder)
    for (p=[[3,44],[92,44],[3,73],[92,73]])
        translate([p.x,p.y,carrier.z]) color("Gray") cylinder(h=stand_h,d=4);
}

// ================= SENSOR BAY (vented, front shelf, cable-connected) =================
bay_y = carrier.y + gap;           // in front... actually behind (y+) here
module sensor_bay() {
    translate([0, bay_y, 0]) {
        // SEN5x
        translate([3,3,0]) { blk(sen5x,"DarkSlateGray"); lbl("SEN5x PM", 3+sen5x.x/2, 3+sen5x.y/2, sen5x.z+0.1, 3); }
        // Grove sensor modules
        for (i=[0:2]) translate([50+i*22, 8, 0]) { blk(grove_mod,"Teal");
            lbl(str("Grove\n#",i+1), 50+i*22+grove_mod.x/2, 8+grove_mod.y/2, grove_mod.z+0.1, 2.2); }
        lbl("VENTED SENSOR BAY (plug-in via Grove cables)", carrier.x/2, sen5x.y+6, 0.5, 3);
    }
}

// ================= SHELL =================
inner = [carrier.x, carrier.y + gap + sen5x.y + gap, stand_h + tracker.z + eink.z + gap];
module shell() if (show_shell) color("LightSteelBlue",0.14)
    translate([-wall,-wall,-wall]) difference() {
        cube([inner.x+2*wall, inner.y+2*wall, inner.z+wall]);
        translate([wall,wall,wall]) cube(inner);
        // e-ink window (top)
        translate([tracker_x+wall,tracker_y+wall,inner.z-2]) cube([tracker.x, tracker.y, wall+4]);
    }

carrier_stack();
tracker_stack();
sensor_bay();
shell();
