/// obj_filing_cabinet: a training target. A filing cabinet KERNEL-11 woke up: it stares, shows its health,
/// never attacks and never moves. Knocked out at 0, back after a moment.
hp_max = variable_instance_exists(id, "hp_override") ? hp_override : CABINET_HP;
drops = false;      // a training target, not an enemy
knock_mult = 0;     // stands still
scales = false;     // never scaled by the floor
eye_dy = -13;       // on the top drawer
eye_gap = 3;
eye_shift = 0;
event_inherited();
death_colour = make_colour_rgb(170, 170, 180);
