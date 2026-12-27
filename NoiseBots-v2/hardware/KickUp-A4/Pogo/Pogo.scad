// NoiseBots v2 • KickUp A4 • Handprüfplatz
// Draufsicht mit Bus oben, J3 unten. Maße in mm.
part = "assembly"; // [assembly,guide,base,section,check]
pitch = 2.54;
shaft_bore = 1.15;
locator_d = 2.10;
pilot_d = 1.65; // M2 in Kunststoff, für Gewindebohrer ggf. anpassen
tray_gap = 0.30; // je Seite
perf_t = 1.60;
tail = 1.00; // Überstand unter Lochraster
pin_free = 16.50;
travel = 1.00;
plate = 7.5;
seat = pin_free - perf_t - tail - travel;
tip = seat + travel;
field_y = 10.41;
deck = [40,36];
ledge = 12;
eps = 0.02;
$fn = 48;
assert(seat>plate+3 && travel>0 && travel<2);
assert(locator_d<2.4 && shaft_bore>1 && shaft_bore<1.6);
assert(field_y+4*pitch < 21);
function pinxy(i,j) = [15+i*pitch,field_y+j*pitch/2];
module at(x,y,z=0) { translate([x,26-y,z]) children(); }
module matrix() {
  for (j=[-1,1],i=[-1:1]) let(p=pinxy(i,j)) at(p.x,p.y) children();
}
module screws() {
  for(x=[15-4*pitch,15+4*pitch],y=[field_y-2.5*pitch,field_y+2.5*pitch]) at(x,y) children();
}
module slab(w,d,h,r=2) {
  hull() for(x=[-1,1],y=[-1,1])
    translate([x*(w/2-r),y*(d/2-r),0]) cylinder(r=r,h=h);
}
module post(x,y,d) {
  at(x,y,plate-eps) cylinder(d=d,h=seat-plate+eps);
}
module guide() {
  difference() {
    union() {
      at(15,13) slab(deck.x,deck.y,plate);
      for(x=[3.5,26.5]) {
        post(x,14,5.8);
        at(x,14,seat-eps) {
          cylinder(d=locator_d,h=2.6+eps);
          translate([0,0,2.6]) cylinder(d1=locator_d,d2=1.25,h=.65);
        }
      }
      for(x=[2.5,27.5],y=[6.8,23.3]) post(x,y,3.8);
      // Bei Drehung um 180° ragt die Platine 2 mm über die Sollkante.
      for(x=[6,24]) at(x,27.85,plate-eps)
        translate([-2.4,-1.5,0]) cube([4.8,3,seat-plate+3.3+eps]);
    }
    // Durchgang für den nach unten zeigenden Spulenstecker
    at(15,24,-eps) slab(9,6,plate+2*eps,1);
    matrix() translate([0,0,-eps]) cylinder(d=shaft_bore,h=plate+2*eps);
    screws() translate([0,0,-eps]) cylinder(d=pilot_d,h=plate-1);
    at(15,-2.5,plate-.55) linear_extrude(.6)
      text("BUS",size=2.5,halign="center",valign="center",font="Liberation Sans:style=Bold");
  }
}
module base() {
  difference() {
    at(15,13) slab(46,42,ledge+3,4);
    at(15,13,ledge) slab(deck.x+2*tray_gap,deck.y+2*tray_gap,3+eps,2);
    at(15,13,2) slab(34,30,ledge+2,2);
    // Offene Kabelausführung zur Busseite
    at(15,-5,2) translate([-6,-5,0]) cube([12,10,ledge+2]);
    for(x=[-7,37]) at(x,13,ledge-1) cylinder(d=8,h=5);
  }
}
module perfboard() {
  difference() {
    at(15,field_y,-perf_t) slab(11*pitch,8*pitch,perf_t,.35);
    for(i=[-5:5],j=[-3.5:3.5]) at(15+i*pitch,field_y+j*pitch,-perf_t-eps)
      cylinder(d=(abs(i)==4 && abs(j)==2.5)?2.4:1.05,h=perf_t+2*eps,$fn=16);
  }
}
module probes(pressed=false) {
  matrix() {
    translate([0,0,-perf_t-tail]) cylinder(d=1,h=plate+perf_t+tail+.25);
    translate([0,0,plate+.25]) cylinder(d=.52,h=(pressed?seat:tip)-plate-1.6);
    translate([0,0,(pressed?seat:tip)-1.35]) cylinder(d1=1.5,d2=.1,h=1.35);
  }
}
module pcb() {
  difference() {
    translate([0,0,seat]) cube([30,26,1.6]);
    for (x=[3.5,26.5]) at(x,14,seat-eps) cylinder(d=2.4,h=1.6+2*eps);
  }
  at(15,23.27,seat-2.54) translate([-2.54,-1.27,0]) cube([5.08,2.54,2.54]);
  for(x=[13.73,16.27]) at(x,23.27,seat-8.54) cylinder(d=.92,h=6);
}
module assembly(show_board=false) {
  color("#274359") translate([0,0,-ledge]) base();
  color("#e89442") guide();
  color("#28544b") perfboard();
  color("#ffd15c") probes(show_board);
  if(show_board) color("#176b63") pcb();
}
if(part=="guide") guide();
else if(part=="base") base();
else if(part=="check") {
  // Sitzflächen der Platine für den Kollisionscheck um 0,02 mm trennen.
  intersection(){guide();translate([0,0,eps]) pcb();}
  intersection(){guide();probes(true);}
  intersection(){translate([0,0,-ledge-eps]) base(); union(){guide();perfboard();probes(true);pcb();}}
  intersection(){perfboard();pcb();}
}
else if(part=="section") intersection(){assembly(true);translate([-10,26-field_y-pitch/2,-15]) cube([50,28,40]);}
else assembly();
