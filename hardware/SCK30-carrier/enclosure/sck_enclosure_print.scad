// SCK 3.0 Sensor Carrier - PRINTABLE enclosure (base + lid)
// Desktop unit: carrier PCB + 21700 in the body, Wio Tracker L1 e-ink on the
// front, sensors external (cabled). All cabled = Option A. Units mm.
// part = "base" | "lid" | "assembled" | "exploded"
part = "assembled";
$fn = 48;

// ---------- key dimensions ----------
carrier   = [92, 62, 1.6];              // carrier PCB
holes     = [[6,6],[89,18],[6,56],[86,56]];  // carrier mounting holes (M2.5)
cell_h    = 24;                         // 21700 height above the PCB (holder + cell)
tracker   = [48, 34, 12];               // Wio Tracker L1 board+parts
eink_win  = [50, 25];                   // e-ink window (W x H)

wall      = 2.5;
tol       = 0.4;                        // fit clearance
boss_h    = 5;                          // carrier standoff height
front_gap = tracker.z + 3;             // depth reserved behind the front wall for the Tracker

// interior footprint (carrier at the back, Tracker at the front)
IX = carrier.x + 2*tol + 4;
IY = carrier.y + front_gap + 2*tol + 2;
IZ = max(boss_h + carrier.z + cell_h + 2, tracker.y + 4);   // clears the cell AND the front display
base_h = IZ;                            // base wall height (open top)
lip    = 4;                             // lid lip depth

// exterior
EX = IX + 2*wall;  EY = IY + 2*wall;

// carrier origin inside the base (back area, behind the Tracker gap)
cx0 = wall + tol + 2;
cy0 = wall + front_gap;

module screwpost(x,y,h,od=6,id=2.4) translate([x,y,0]) difference(){ cylinder(h=h,d=od); translate([0,0,2]) cylinder(h=h,d=id); }

// ================= BASE =================
module base() {
    difference() {
        union() {
            // outer shell (floor + 4 walls, open top)
            difference() {
                cube([EX, EY, base_h]);
                translate([wall, wall, wall]) cube([IX, IY, base_h]); // hollow
            }
            // carrier mounting bosses
            for (p=holes) translate([cx0+p[0], cy0+p[1], wall]) difference(){ cylinder(h=boss_h,d=6); translate([0,0,-0.1]) cylinder(h=boss_h+0.2,d=2.4); }
            // Tracker support ledges on the front-inner wall (holds it upright behind the window)
            translate([EX/2-tracker.x/2-1, wall, wall]) cube([2, front_gap, base_h-2]);
            translate([EX/2+tracker.x/2-1, wall, wall]) cube([2, front_gap, base_h-2]);
            translate([EX/2-tracker.x/2, wall, wall]) cube([tracker.x, 2, 6]);   // bottom shelf for Tracker
            // lid screw posts (corners)
            for (p=[[wall+4,wall+4],[EX-wall-4,wall+4],[wall+4,EY-wall-4],[EX-wall-4,EY-wall-4]])
                translate([p[0],p[1],wall]) difference(){ cylinder(h=base_h-wall,d=7); translate([0,0,base_h-wall-8]) cylinder(h=9,d=2.3); }
        }
        // e-ink window in the FRONT wall (y=0)
        translate([EX/2-eink_win[0]/2, -0.1, base_h-6-eink_win[1]]) cube([eink_win[0], wall+0.2, eink_win[1]]);
        // USB-C slot (front wall, low, right of window) - Tracker charging
        translate([EX/2+eink_win[0]/2-14, -0.1, wall+3]) cube([10, wall+0.2, 4]);
        // SEN5x cable slot (right wall)
        translate([EX-wall-0.1, cy0+8, wall+6]) cube([wall+0.2, 10, 6]);
        // I2C/battery cable slot (left wall) to route J1/J2 up to the Tracker
        translate([-0.1, cy0+8, wall+6]) cube([wall+0.2, 10, 8]);
        // side vents (both long walls, over the electronics)
        for (s=[0,1]) for (i=[0:4])
            translate([wall+14+i*14, s?EY-wall-0.1:-0.1, base_h-14]) cube([3, wall+0.2, 8]);
    }
}

// ================= LID =================
module lid() {
    difference() {
        union() {
            translate([0,0,0]) cube([EX, EY, wall]);                  // top plate
            // inner lip that nests into the base opening
            translate([wall+tol, wall+tol, -lip]) difference(){
                cube([IX-2*tol, IY-2*tol, lip]);
                translate([wall, wall, -0.1]) cube([IX-2*tol-2*wall, IY-2*tol-2*wall, lip+0.2]);
            }
        }
        // screw holes matching base posts
        for (p=[[wall+4,wall+4],[EX-wall-4,wall+4],[wall+4,EY-wall-4],[EX-wall-4,EY-wall-4]])
            translate([p[0],p[1],-lip-0.1]) cylinder(h=wall+lip+0.2,d=2.6);
        // top vent grille over the cell/electronics
        for (ix=[0:6]) for (iy=[0:3])
            translate([wall+10+ix*11, wall+front_gap+8+iy*11, -0.1]) cylinder(h=wall+0.2,d=3.5);
    }
}

// ================= placement helpers for preview =================
module ghost_carrier() color("SeaGreen",0.6) translate([cx0, cy0, wall+boss_h]) cube(carrier);
module ghost_cell() color("Silver",0.7) translate([cx0+carrier.x/2, cy0+carrier.y-14, wall+boss_h+carrier.z+11]) rotate([0,90,0]) cylinder(h=70,d=21.5,center=true);
module ghost_tracker() color("RoyalBlue",0.8) translate([EX/2-tracker.x/2, wall+1, base_h-4-tracker.y]) rotate([90,0,0]) translate([0,0,-tracker.z]) cube([tracker.x,tracker.y,tracker.z]);

if (part=="base") base();
else if (part=="lid") lid();
else if (part=="assembled") { base(); ghost_carrier(); ghost_cell(); ghost_tracker(); translate([0,0,base_h+0.2]) lid(); }
else if (part=="exploded") { base(); translate([0,0,base_h+25]) lid(); translate([0,0,-30]) {ghost_carrier(); ghost_cell();} }
