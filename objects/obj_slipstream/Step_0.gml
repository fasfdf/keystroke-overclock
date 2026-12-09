if (world_paused()) exit;
life--;
var _s = id;
with (obj_enemy_parent)
{
    if (slip_cd > 0 || !can_be_hit()) continue;
    if (point_distance(x, y, _s.x, _s.y) <= NKRO_TRAIL_RADIUS + 5)
    {
        slip_cd = NKRO_TRAIL_COOLDOWN;
        combat_damage_enemy(id, NKRO_TRAIL_DAMAGE);
    }
}
if (life <= 0) instance_destroy();
