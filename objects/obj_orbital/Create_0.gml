/// obj_orbital: a number key's floating digit (keys 1 to 9). It orbits the player, blocks
/// enemy projectiles and deals contact damage. Set on creation: owner, socket (the number key's socket), offset.
// Every orbital rides the player's one ring (owner.ring_angle). obj_player.orbital_sync sets target_offset
// (slot * 360 / count, in number order); the offset eases toward it, so the ring re-spaces smoothly.
if (!variable_instance_exists(id, "offset")) offset = 0;
target_offset = offset;
angle = 0;
hit_times = {};         // enemy id -> frame it was last hit (per-enemy cooldown)
frame = 0;
label = "";
