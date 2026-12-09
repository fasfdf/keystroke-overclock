if (world_paused()) exit;
t++;
var _k = t / RETURN_EXPAND_FRAMES;
radius = radius_max * (1 - power(1 - min(_k, 1), 3));   // fast out, eases at the edge
if (instance_exists(follow)) { x = follow.x; y = follow.y - SHOT_ORIGIN_LIFT * 0.5; }

var _r = radius;
var _wave = id;
with (obj_enemy_parent)
{
    if (!can_be_hit() || array_contains(_wave.hit_list, id)) continue;
    if (point_distance(_wave.x, _wave.y, x, y - SHOT_ORIGIN_LIFT) <= _r + 4)
    {
        array_push(_wave.hit_list, id);
        var _a = point_direction(_wave.x, _wave.y, x, y);
        combat_damage_enemy(id, _wave.damage, lengthdir_x(SHOT_KNOCKBACK * 1.5, _a), lengthdir_y(SHOT_KNOCKBACK * 1.5, _a));
    }
}
// Rolling chairs caught by the ring are flung outward (and break glass or machines they hit).
with (obj_prop_chair)
{
    if (array_contains(_wave.hit_list, id)) continue;
    if (point_distance(_wave.x, _wave.y, x, y) <= _r + 4)
    {
        array_push(_wave.hit_list, id);
        prop_shove(id, point_direction(_wave.x, _wave.y, x, y), CHAIR_SHOVE * 1.5);
    }
}
if (t >= RETURN_EXPAND_FRAMES + 6) instance_destroy();
