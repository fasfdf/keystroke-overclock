/// obj_enemy_ring: a machine's shockwave ring (the Juggernaut's slam). Grows from the centre to radius_max over
/// frames; the expanding edge costs you a hit if it passes you (dash through it). Set: radius_max, frames, colour.
t = 0;
radius = 0;
hit = false;
if (!variable_instance_exists(id, "colour")) colour = make_colour_rgb(255, 90, 60);
