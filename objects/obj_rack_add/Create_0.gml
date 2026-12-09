/// obj_rack_add: a server rack KERNEL-11 sends after you. Shuffles toward you; winds up (dashed lines show the
/// three-way burst), then fires it.
hp_max = RACK_HP;
eye_dy = -22;
eye_gap = 3;
drops = false;
knock_mult = 0.3;
event_inherited();
death_colour = make_colour_rgb(230, 90, 80);
fire_cd = RACK_FIRE_EVERY div 2;
aim = 0;
