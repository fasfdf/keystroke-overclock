/// obj_jamming_printer: a printer with a grudge. Keeps its distance and alternates two
/// attacks, each with a wind-up: an ink blob lobbed in an arc (the landing spot is marked; it leaves a slowing
/// puddle) and a fan of bullets (dashed lines show the fan; three bullets, five on later floors).
/// Bursts into an ink splash when destroyed. Elite: its ink blob also bursts into bullets where it lands.
hp_max = PRINTER_HP;
eye_dy = -8;        // on the front panel
eye_gap = 2;
eye_shift = 1;
event_inherited();
death_colour = make_colour_rgb(40, 40, 70);
aim_x = x;          // where the next blob lands (locked when the wind-up starts)
aim_y = y;
aim_dir = 0;        // the fan's direction (locked when the wind-up starts)
next_fan = false;   // alternates: ink blob, fan, ink blob ...
strafe = choose(-1, 1);   // circles sideways while keeping its distance

on_die = function()
{
    // The ink splash: a wide puddle where it stood.
    instance_create_depth(x, y, DEPTH_PUDDLE, obj_puddle, { radius : INK_DEATH_PUDDLE_RADIUS, frames : INK_PUDDLE_FRAMES, team : "enemy" });
    instance_create_depth(x, y - 8, DEPTH_FX, obj_fx, { kind : "burst", colour : make_colour_rgb(30, 30, 60) });
};
