// =====================================================
//  Тримач (кліть) камери з шестернею для нахилу
//  Всі розміри в міліметрах. Змінюй числа нижче,
//  F5 = перегляд, F6 = рендер, F7 = експорт STL.
// =====================================================

// ---------- Рамка (кліть) ----------
cam_size = 19;    // розмір камери (micro 19 мм)
clear    = 0.4;   // зазор, щоб камера влізла
cam_w   = cam_size + clear;  // внутрішня ширина
cam_h   = cam_size + clear;  // внутрішня висота
depth   = 16;    // довжина рамки вздовж осі камери
wall    = 1.6;   // товщина стінок
chamf   = 3;     // фаска на верхніх ребрах (0 = без фаски)

// ---------- Осі (цапфи) з боків ----------
axle_d     = 5;    // діаметр осі
axle_len   = 3;    // довжина осі від стінки (з боку без шестерні)
tip_d      = 3.5;  // діаметр кінчика осі
tip_len    = 2;    // довжина кінчика
screw_d    = 2.2;  // наскрізний отвір під гвинт M2 (кріплення камери)

// ---------- Шестерня (з одного боку) ----------
teeth      = 20;   // кількість зубців
gear_od    = 16;   // зовнішній діаметр шестерні (по вершинах зубців)
gmod       = gear_od / (teeth + 2);  // модуль зуба рахується сам (≈0.73)
gear_w     = 5;    // ширина (товщина) шестерні
gear_gap   = 0.5;  // відступ шестерні від стінки

$fn = 64;

ow = cam_w + 2*wall;   // зовнішня ширина
oh = cam_h + 2*wall;   // зовнішня висота

// ---- рамка: профіль зі зрізаними верхніми кутами, видавлений по depth ----
module frame() {
    difference() {
        linear_extrude(depth)
            polygon([[-ow/2,-oh/2],[ow/2,-oh/2],[ow/2,oh/2-chamf],
                     [ow/2-chamf,oh/2],[-ow/2+chamf,oh/2],[-ow/2,oh/2-chamf]]);
        translate([-cam_w/2,-cam_h/2,-1]) cube([cam_w,cam_h,depth+2]);
    }
}

// ---- проста прямозуба шестерня ----
module gear2d() {
    pr = teeth*gmod/2;          // ділильний радіус
    ra = pr + gmod;             // радіус вершин
    rf = pr - 1.25*gmod;        // радіус западин
    union() {
        circle(r = rf);
        for (i = [0:teeth-1]) rotate(i*360/teeth)
            polygon([[rf-0.3, -0.9*gmod],[ra, -0.4*gmod],[ra, 0.4*gmod],[rf-0.3, 0.9*gmod]]);
    }
}

// ---- вісь, що виходить з боку рамки (вздовж осі X) ----
module axle(len) {
    cylinder(d = axle_d, h = len);
    translate([0,0,len]) cylinder(d = tip_d, h = tip_len);
}

module side(sign, with_gear) {
    // sign = +1 праворуч, -1 ліворуч
    translate([sign*(ow/2 - 0.01), 0, depth/2])
    rotate([0, sign*90, 0]) {
        if (with_gear) {
            cylinder(d = axle_d, h = gear_gap + 0.01);
            translate([0,0,gear_gap]) linear_extrude(gear_w) gear2d();
            translate([0,0,gear_gap + gear_w]) axle(axle_len - 1);
        } else {
            axle(axle_len);
        }
    }
}

difference() {
    union() {
        frame();
        side(+1, true);   // шестерня праворуч
        side(-1, false);  // проста вісь ліворуч
    }
    // наскрізний отвір під гвинт M2 через обидві осі
    translate([0, 0, depth/2]) rotate([0,90,0])
        cylinder(d = screw_d, h = ow + 40, center = true);
}
