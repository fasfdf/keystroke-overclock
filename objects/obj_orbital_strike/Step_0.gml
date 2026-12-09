if (world_paused()) exit;
t++;
if (t <= MOBA_WARN_FRAMES && instance_exists(target)) { x = target.x; y = target.y; }
if (t == MOBA_WARN_FRAMES)
{
    struck = true;
    var _hits = [];
    with (obj_enemy_parent) if (can_be_hit() && point_distance(x, y, other.x, other.y) <= MOBA_RADIUS) array_push(_hits, id);
    for (var i = 0; i < array_length(_hits); i++) combat_damage_enemy(_hits[i], MOBA_DAMAGE, 0, 0, false, true);
    camera_shake(3);
}
if (t > MOBA_WARN_FRAMES + 14) instance_destroy();
