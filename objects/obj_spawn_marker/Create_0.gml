/// obj_spawn_marker: the warning before a machine appears. A pulsing red ring with the machine's outline for
/// SPAWN_WARN_FRAMES, then the machine (a ticket flock for "ticket"). If you are standing on it, it waits.
/// Set on creation: what (machine name), elite, encounter, pack_slot.
t = 0;
obj = enemy_object(what);
spr = object_get_sprite(obj);
state = ENEMY_STATE.IDLE;     // read by obj_encounter like a machine's state
