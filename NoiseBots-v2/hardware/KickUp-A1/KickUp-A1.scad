// KickUp A1 | Bauraumstudie in mm. +Y weist von der Schraubenreihe weg.
mode = "assembly"; // [assembly,gauge]
width = 26;
depth = 24;
thickness = 1.6;
gap = 3;              // noch zu prüfender Isolierabstand
front = 6;            // ab Mitte der Achse
slot_width = 9;
slot_depth = 7;
radius = 1;           // Innenradien des offenen Ausschnitts
$fn = 48;
rear = front + depth;
bus_y = rear - 3;
coil_y = front + 3.5;
// Lokale Achsen gegenüber act_kickup.scad / mnt(): X = y, Y = -x.
// Rechteck im Halter (conMntY+conWt, conMntX+conWt), nicht das kleinere Steckergehäuse.
slotXY = 20;
conMntX = 2.54;
conMntY = 6.3;
conWt = 1.5;
opening = [conMntY + conWt, conMntX + conWt];
exit_y = slotXY/2 - conMntX/2;
side_clearance = (slot_width - opening.x)/2;
rear_clearance = front + slot_depth - exit_y - opening.y/2;
assert(side_clearance > 0 && rear_clearance >= radius, "Durchlass oder Innenradius kollidiert");
assert(front <= exit_y - opening.y/2 && front > 5, "Lage zur Schraubenreihe prüfen");
echo("Seitliches Spiel je Seite / hinten (mm)",side_clearance,rear_clearance);
wire_colors = ["#db4232","#292635","#f8b634","#208bcb"];

module outline() {
    difference() {
        translate([-width/2,front]) square([width,depth]);
        hull() for(x=[-1,1], y=[front-1,front+slot_depth-radius])
            translate([x*(slot_width/2-radius),y]) circle(r=radius);
    }
}

module pads(drill=false) {
    for(s=[-1,1]) {
        for(i=[0:3]) translate([s*(11-i*3),bus_y])
            circle(d=drill ? (i<2 ? 1.4 : 1.1) : (i<2 ? 2.5 : 2.1));
        translate([s*6.5,coil_y]) circle(d=drill ? 1.2 : 2.4);
    }
}

module gauge() {
    linear_extrude(thickness) difference() {
        outline();
        pads(true);
    }
}

module label(txt,x,y,h) {
    translate([x,y,0]) linear_extrude(0.04)
        text(txt, size=h, font="Liberation Sans:style=Bold", halign="center", valign="center");
}

// Kabelbögen zeigen die Richtung. Biegeradius und Befestigung am Muster prüfen.
module lead(x,d) {
    translate([x,bus_y,0]) {
        cylinder(d=d,h=2);
        translate([0,5,2]) rotate([90,0,-90]) rotate_extrude(angle=90,$fn=48)
            translate([5,0]) circle(d=d,$fn=16);
        translate([0,5,7]) rotate([-90,0,0]) cylinder(d=d,h=9);
    }
}

module assembly() {
    // Die vorhandene STL bleibt unverändert. Oberseite liegt nun auf Z=0.
    color("#c03542") multmatrix([[0,1,0,0],[-1,0,0,0],[0,0,-1,-3],[0,0,0,1]])
        import("../../../hardware/mechanics/actuators/act_kickup_mnt.stl",convexity=10);
    // Zwei beispielhafte isolierende Auflagen, keine neuen Bohrungen.
    for(s=[-1,1]) color("#4a4b59")
        translate([s*10-1.5,13,0]) cube([3,10,gap]);
    color("#10484c") translate([0,0,gap]) gauge();
    translate([0,0,gap+thickness]) {
        color("#ffc257") linear_extrude(0.03) difference() { pads(); pads(true); }
        color("#f6f3de") {
            label("IN",-6.5,bus_y-3,1.3);
            label("OUT",6.5,bus_y-3,1.3);
            label("KickUp",0,19.5,2.4);
            label(str("A1   /   ",width," x ",depth),0,16.3,1.05);
            label("+",-9.5,coil_y,1.7);
            label("SW",9.8,coil_y,1.1);
        }
        for(s=[-1,1],i=[0:3]) color(wire_colors[i])
            lead(s*(11-3*i),i<2 ? 1.55 : 1.25);
    }
    // Freiraum für die Spulenleitungen am alten Halter.
    color("#272432") translate([-conMntY/2,exit_y-conMntX/2,0]) cube([conMntY,conMntX,7]);
    for(s=[-1,1]) color(s<0 ? "#ffc34e" : "#fc6732")
        translate([s*1.27,exit_y,7]) cylinder(d=1.2,h=5);
}

if(mode=="gauge") translate([0,-front,0]) gauge();
else assembly();
