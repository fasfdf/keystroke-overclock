/// obj_ticket: one IT ticket of a swarm. Small, fast and fragile; flocks of them weave in
/// sine waves toward you. Close in, a ticket flashes (the tell) and darts straight; only the dart hurts.
/// Elite: it also fires one aimed bullet as it darts. Set on creation: phase (its place in the flock's wave).
hp_max = TICKET_HP;
drops = false;      // fodder: only elites drop keycaps
eye_dy = -4;
eye_gap = 1;
eye_shift = 0;
event_inherited();
death_colour = make_colour_rgb(240, 240, 230);
if (!variable_instance_exists(id, "phase")) phase = random(360);
t = irandom(100);
dart_dir = 0;
