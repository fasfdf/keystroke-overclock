if (world_paused()) exit;
t++;
if (hit_cd > 0) hit_cd--;
if (state == "warn")
{
    if (t >= KERNEL_DELETE_WARN)
    {
        state = "gone";
        t = 0;
        camera_shake(2);
        // props on it are deleted outright (the collision map changes now)
        var _l = x - h, _tp = y - h, _r = x + h, _b = y + h;
        with (obj_prop_parent) if (bbox_right > _l && bbox_left < _r && bbox_bottom > _tp && bbox_bottom < _b) instance_destroy();
    }
    exit;
}
// Erased: anything standing on it is hurt.
if (instance_exists(obj_player) && hit_cd <= 0)
{
    var _p = obj_player;
    if (abs(_p.x - x) < h && abs(_p.y - y) < h) { if (_p.take_hit(false)) hit_cd = 30; }
}
if (t mod 20 == 0)
{
    with (obj_enemy_parent) if (!boss && can_be_hit() && abs(x - other.x) < other.h && abs(y - other.y) < other.h)
        combat_damage_enemy(id, KERNEL_DELETE_DAMAGE * 0.2, 0, 0, false);
}
if (t >= KERNEL_DELETE_FRAMES) instance_destroy();
