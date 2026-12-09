/// obj_desk_fan: a desk fan turret (smaller machines). Stationary. Its head sways and its
/// airflow pushes your shots off course inside a cone (streaks show the cone). On a rhythm it winds up
/// (blades spin up, it rattles, dashed rays show the burst) and fires radial bursts, each one turned half a step.
/// Elite: a short spiral after each volley.
hp_max = FAN_HP;
knock_mult = 0;
eye_dy = -9;        // on the monitor-head
eye_gap = 2;
eye_shift = 0;
event_inherited();
death_colour = make_colour_rgb(180, 200, 230);
t = irandom(FAN_SWAY_FRAMES);
base_dir = 270;
head_dir = 270;
blade = 0;
bursts_left = 0;
spiral_left = 0;
spiral_angle = 0;
