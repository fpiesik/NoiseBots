// KickUp A5 – Passprobe. X quer, Y ab Schraubenreihe, Z ab Halteroberfläche.
mode = "assembly"; // [assembly,frame,gauge]
gap = 2.8;      // Schlittenhöhe ab Oberseite der Halterung
mount_th = 3;   // mntTh in act_kickup.scad, passend zur importierten STL
nut_depth = 1.8;
m2_length = 4;
pitch = 2.54;   // bestätigtes Raster der KickUp-Buchse
socket_y = 20/2 - 2.54/2; // Mittelpunkt des Durchlasses in mnt()
socket_x = 0;
socket_z = -mount_th; // Buchse bündig mit dem KickUp unter der Halterung
pin_free = 6;   // ab Isolierkörper
strip = 2.54;
$fn = 48;
front=6;
board_width=30;
board_depth=36;
rail_x=11.5;    // gemeinsame Achse von M3 und M2
rail_width=6.6;
bus_y=front+board_depth-12.88;
bus_x=[7-15,15.85-15];
assert(rail_x+rail_width/2 <= board_width/2);
thickness=1.6;
engagement = pin_free + strip - gap + socket_z;
echo("Einstecktiefe (mm)", engagement);
echo("Reststeg / Abstand Schraubenspitze zum Halter (mm)",gap-nut_depth,gap+thickness-m2_length);
assert(gap >= nut_depth+1 && engagement>0 && engagement<=pin_free);
assert(m2_length < gap+thickness && m2_length > gap+thickness-nut_depth);
assert(gap >= strip || (abs(socket_x)+pitch < 3.9 && strip < 4.04));
assert(socket_y+strip/2 < 11.5 && socket_y-strip/2 > front);

module frame() {
    // M3 am Halter, M2 mit von unten eingelegter Mutter an der Platine.
    difference() {
        union(){
            for(s=[-1,1]) hull(){
                translate([s*rail_x,0,0]) cylinder(d=rail_width,h=gap);
                translate([s*rail_x,20,0]) cylinder(d=rail_width,h=gap);
            }
            translate([-10,11.5,0]) cube([20,3,gap]);
        }
        for(s=[-1,1]){
            translate([s*rail_x,0,-1]) cylinder(d=3.4,h=gap+2);
            translate([s*rail_x,18,-1]) cylinder(d=2.4,h=gap+2);
            translate([s*rail_x,18,-.1]) cylinder(d=4.3/cos(30),h=nut_depth+.1,$fn=6);
        }
    }
}

module pads(drill=false){
    for(x=bus_x,dx=[0,2.5]){
        for(dy=[0,2.5]) translate([x+dx,bus_y+dy]) circle(d=drill ? 1.2 : 1.7);
        translate([x+dx,bus_y+9.68]) circle(d=1.7);
    }
    for(s=[-1,1]){
        translate([socket_x+s*pitch/2,socket_y]) circle(d=drill ? 1 : 1.8);
        translate([s*1.75,18]) circle(d=drill ? .9 : 1.8);
    }
}
module gauge(){
    linear_extrude(thickness) difference(){
        translate([-board_width/2,front]) square([board_width,board_depth]);
        pads(true);
        for(s=[-1,1]) translate([s*rail_x,18]) circle(d=2.4);
    }
}
module label(txt,x,y,h) {
    translate([x,y,0]) linear_extrude(0.04)
        text(txt, size=h, font="Liberation Sans:style=Bold", halign="center", valign="center");
}

// Vereinfachter Bauraum, keine Herstellergeometrie
module nano(x){
    translate([x,bus_y,0]){
        color("#292933") difference(){
            translate([-1.72,4.42,0]) cube([5.94,8.46,6.28]);
            for(dx=[0,2.5],dz=[1.89,4.39])
                translate([dx-1,6.4,dz-1]) cube([2,7,2]);
        }
        color("#393943"){
            translate([.2,6.86,6.28]) cube([2.1,7.48,1.3]);
            translate([.2,7.45,7.58]) cube([2.1,2.5,1.56]);
            for(dx=[0,2.5]) translate([dx,9.68,-1.4]) cylinder(d=1.6,h=1.4);
        }
        color("#cecbc1") for(dx=[0,2.5],dy=[0,2.5]) let(z=4.39-dy){
            translate([dx-.32,dy-.32,-3.2]) cube([.64,.64,z+3.2]);
            translate([dx-.32,dy-.32,z-.32]) cube([.64,11-dy,.64]);
        }
    }
}

module screw(x,y,z,d){
    color("#b8c2c6") translate([x,y,z]) difference(){
        cylinder(d=d,h=d*.37);
        translate([0,0,d*.2]) cylinder(d=d*.5,h=3,$fn=6);
    }
}
module assembly(){
    color("#c03542") multmatrix([[0,1,0,0],[-1,0,0,0],[0,0,-1,-mount_th],[0,0,0,1]])
        import("../../../hardware/mechanics/actuators/act_kickup_mnt.stl",convexity=10);
    color("#f2a94b") frame();
    for(s=[-1,1]){
        screw(s*rail_x,0,gap,5.6);
        screw(s*rail_x,18,gap+thickness,4);
    }
    translate([socket_x,socket_y,0]){
        color("#202530") difference(){
            translate([-3.15,-1.27,socket_z-6]) cube([6.3,2.54,6]);
            for(s=[-1,1]) translate([s*pitch/2-.45,-.45,socket_z-6.1]) cube([.9,.9,6.2]);
        }
        color("#393b45") translate([-pitch,-strip/2,gap-strip]) cube([2*pitch,strip,strip]);
        for(s=[-1,1]) color("#ffc257") translate([s*pitch/2-.32,-.32,gap-strip-pin_free])
            cube([.64,.64,pin_free+strip+thickness+.7]);
    }
    color("#10484c") translate([0,0,gap]) gauge();
    translate([0,0,gap+thickness]){
        color("#ffc257") linear_extrude(.03) difference(){ pads(); pads(true); }
        color("#18334b") translate([0,18,0]) cylinder(d=8,h=11.4);
        color("#c3cdd2") translate([0,18,11.4]) cylinder(d=7.6,h=.1);
        color("#303f51") translate([0,18,11.52]) label("100u",0,0,1.3);
        color("#ffffff"){
            label("IN",-12,37,1.2);
            label("OUT",8,37,1.2);
            label("KickUp A5",0,12,1.35);
            label("J3",-4.1,socket_y,1);
            label("+",-5,18,1.2);
        }
        for(x=bus_x) nano(x);

    }
}
if(mode=="frame") frame();
else if(mode=="gauge") translate([0,-6,0]) gauge();
else assembly();
