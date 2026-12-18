// =====================================================
//  Тримач камери (параметрична модель OpenSCAD)
//  Всі розміри в міліметрах. Змінюй числа нижче,
//  натисни F6 (Render), потім F7 (Export STL).
// =====================================================

// ---------- Корпус ----------
W      = 21;    // ширина (передня грань, по ширині)
D      = 15;    // товщина / глибина корпусу
H      = 27;    // висота
wall   = 1.6;   // товщина стінок
chamf  = 4;     // зріз верхніх кутів

// ---------- Шестерня на передній грані ----------
gear_d      = 19;   // зовнішній діаметр шестерні
gear_teeth  = 22;   // кількість зубців
gear_tooth  = 1.0;  // висота зубця
gear_h      = 1.2;  // наскільки шестерня виступає з грані
gear_z      = 11;   // висота центру шестерні від низу
hole_d      = 2.2;  // отвір під гвинт M2
nut_d       = 4.4;  // шестигранник під гайку M2 (між кутами)
nut_h       = 1.6;  // глибина гнізда гайки

// ---------- Квадратні штирі зверху ----------
peg       = 3;      // розмір квадрата штиря
peg_h     = 8;      // висота штиря
peg_gap   = 8;      // відстань між центрами штирів

$fn = 64;

// Контур передньої грані (прямокутник зі зрізаними верхніми кутами)
module face2d() {
    polygon([[0,0],[W,0],[W,H-chamf],[W-chamf,H],[chamf,H],[0,H-chamf]]);
}

module body() {
    // видавлюємо контур по глибині D (вісь Y)
    rotate([90,0,0]) translate([0,0,-D]) linear_extrude(D) face2d();
}

module cavity() {
    // наскрізне вікно в бокових стінках (вздовж осі X)
    translate([-1, wall, wall])
        cube([W+2, D-2*wall, H-2*wall-chamf]);
}

module gear2d() {
    r = gear_d/2;
    union() {
        circle(r = r - gear_tooth);
        for (i = [0:gear_teeth-1])
            rotate(i*360/gear_teeth)
                translate([r - gear_tooth - 0.2, -0.6])
                    square([gear_tooth + 0.2, 1.2]);
    }
}

module gear() {
    // шестерня на передній грані (площина y = 0, виступає назовні)
    translate([W/2, 0, gear_z]) rotate([90,0,0])
        linear_extrude(gear_h) gear2d();
}

module pegs() {
    for (s = [-1, 1])
        translate([W/2 + s*peg_gap/2 - peg/2, D/2 - peg/2, H - 0.01])
            cube([peg, peg, peg_h]);
}

difference() {
    union() {
        difference() { body(); cavity(); }
        gear();
        pegs();
    }
    // отвір під гвинт через передню стінку
    translate([W/2, 1, gear_z]) rotate([90,0,0])
        cylinder(d = hole_d, h = gear_h + 5);
    // гніздо під гайку зсередини
    translate([W/2, wall + 0.01, gear_z]) rotate([90,0,0])
        cylinder(d = nut_d, h = nut_h, $fn = 6);
}
