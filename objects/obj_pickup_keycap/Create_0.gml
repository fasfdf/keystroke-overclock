/// obj_pickup_keycap: a keycap on the floor. Bobs, glows in its tier colour, gets pulled in when you are close,
// and is collected by walking over it. Set on creation: key (keycap id), tier (1 to 4).
if (!variable_instance_exists(id, "tier")) tier = 1;
keycap = keycap_get(key);
bob = random(100);
pulled = false;          // chain-lightning Return yanked it toward you
depth = -y;
