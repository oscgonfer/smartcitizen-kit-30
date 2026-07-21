// SCK 3.0 - PRINTABLE enclosure for the MODULES build (no custom PCB)
// Holds: Wio Tracker L1 (front, e-ink window) + 21700 holder + small boost &
// Grove-hub boards (taped to the floor). SEN5x + Grove sensors mount external,
// cabled out the side ports. Units mm.  part = base|lid|assembled|exploded
part = "assembled";
$fn = 48;

// ---------- module dimensions (edit to your actual parts) ----------
tracker   = [48, 34, 12];      // Wio Tracker L1 board+parts
eink_win  = [50, 25];
holder    = [78, 25, 23];      // 21700 holder + cell (L x W x H)
boost     = [26, 18, 8];       // 5V boost module
hub       = [42, 24, 10];      // Grove I2C hub (6-port)

wall = 2.5; tol = 0.5;
front_gap = tracker.z + 3;     // depth behind front wall for the Tracker

// interior: 21700 across the back, modules in front, Tracker at the very front
IX = max(holder[0], tracker.x+8) + 6;
IY = holder[1] + max(boost[1],hub[1]) + front_gap + 8;
IZ = max(holder[2] + 4, tracker.y + 4);
base_h = IZ; lip = 4;
EX = IX + 2*wall; EY = IY + 2*wall;

// zones (from front y=0): tracker gap | module strip | 21700 at back
mod_y  = wall + front_gap + 2;
cell_y = mod_y + max(boost[1],hub[1]) + 4;

module lidposts_xy() for (p=[[wall+4,wall+4],[EX-wall-4,wall+4],[wall+4,EY-wall-4],[EX-wall-4,EY-wall-4]]) children() translate([p[0],p[1]]);

// ================= BASE =================
module base() {
    difference() {
        union() {
            difference() { cube([EX,EY,base_h]); translate([wall,wall,wall]) cube([IX,IY,base_h]); }
            // 21700 holder cradle: end stops + a low back rail
            for (x=[wall+ (IX-holder[0])/2, wall+(IX-holder[0])/2+holder[0]-3])
                translate([x, cell_y, wall]) cube([3, holder[1], holder[2]*0.5]);
            translate([wall+(IX-holder[0])/2, cell_y+holder[1]-3, wall]) cube([holder[0], 3, 8]); // back rail
            // Tracker front support (2 side ribs + bottom shelf)
            translate([EX/2-tracker.x/2-1, wall, wall]) cube([2, front_gap, base_h-2]);
            translate([EX/2+tracker.x/2-1, wall, wall]) cube([2, front_gap, base_h-2]);
            translate([EX/2-tracker.x/2, wall, wall]) cube([tracker.x, 2, 6]);
            // small retaining nubs to locate the boost + hub on the floor
            translate([wall+6, mod_y, wall]) cube([2, boost[1], 3]);
            translate([wall+6+boost[0]+3, mod_y, wall]) cube([2, boost[1], 3]);
            translate([EX-wall-6-hub[0], mod_y, wall]) cube([2, hub[1], 3]);
            translate([EX-wall-6, mod_y, wall]) cube([2, hub[1], 3]);
            // lid screw posts
            lidposts_xy() translate([0,0,wall]) difference(){ cylinder(h=base_h-wall,d=7); translate([0,0,base_h-wall-8]) cylinder(h=9,d=2.3); }
        }
        // e-ink window (front wall)
        translate([EX/2-eink_win[0]/2, -0.1, base_h-6-eink_win[1]]) cube([eink_win[0], wall+0.2, eink_win[1]]);
        // USB-C slot (front wall)
        translate([EX/2+eink_win[0]/2-14, -0.1, wall+3]) cube([10, wall+0.2, 4]);
        // Grove/SEN5x cable ports (right wall) - 3 slots for sensor cables out
        for (i=[0:2]) translate([EX-wall-0.1, mod_y+3+i*7, wall+5]) cube([wall+0.2, 4, 6]);
        // battery cable port to Tracker (left wall)
        translate([-0.1, cell_y+6, wall+6]) cube([wall+0.2, 8, 8]);
        // side + top-edge vents over the cell
        for (s=[0,1]) for (i=[0:4]) translate([wall+16+i*13, s?EY-wall-0.1:cell_y-4, base_h-14]) cube([3, wall+0.2, 8]);
    }
}

// ================= LID =================
module lid() {
    difference() {
        union() {
            cube([EX,EY,wall]);
            translate([wall+tol, wall+tol, -lip]) difference(){ cube([IX-2*tol,IY-2*tol,lip]); translate([wall,wall,-0.1]) cube([IX-2*tol-2*wall,IY-2*tol-2*wall,lip+0.2]); }
        }
        lidposts_xy() translate([0,0,-lip-0.1]) cylinder(h=wall+lip+0.2,d=2.6);
        // vent grille over the cell/modules
        for (ix=[0:6]) for (iy=[0:3]) translate([wall+12+ix*11, mod_y+6+iy*11, -0.1]) cylinder(h=wall+0.2,d=3.5);
    }
}

// ghosts
module g_tracker() color("RoyalBlue",0.8) translate([EX/2-tracker.x/2, wall+1, base_h-4-tracker.y]) rotate([90,0,0]) translate([0,0,-tracker.z]) cube([tracker.x,tracker.y,tracker.z]);
module g_cell() color("Silver",0.7) translate([wall+IX/2, cell_y+holder[1]/2, wall+holder[2]/2]) rotate([0,90,0]) cylinder(h=holder[0]-4,d=holder[2]-2,center=true);
module g_boost() color("DarkGreen",0.8) translate([wall+8, mod_y, wall]) cube(boost);
module g_hub()  color("Teal",0.8) translate([EX-wall-6-hub[0], mod_y, wall]) cube(hub);

if (part=="base") base();
else if (part=="lid") lid();
else if (part=="assembled") { base(); g_tracker(); g_cell(); g_boost(); g_hub(); translate([0,0,base_h+0.2]) lid(); }
else if (part=="exploded") { base(); translate([0,0,base_h+28]) lid(); translate([0,0,-32]) {g_cell(); g_boost(); g_hub();} }
