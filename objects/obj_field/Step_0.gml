if (world_paused()) exit;
t++;
life--;
if (life <= 0) { instance_destroy(); exit; }
var _r = radius, _fx = x, _fy = y, _k = kind;
with (obj_enemy_parent)
{
    if (!can_be_hit()) continue;
    var _d = point_distance(_fx, _fy, x, y);
    if (_d > _r + 4) continue;
    switch (_k)
    {
        case "burn":    status_add("burn", STATUS_TICK * 2); break;        // standing in it keeps it burning
        case "corrode": status_add("corrode", STATUS_TICK * 2); break;
        case "vacuum":
            if (_d > 3)
            {
                var _a = point_direction(x, y, _fx, _fy);
                enemy_move(lengthdir_x(VACUUM_PULL * knock_mult, _a), lengthdir_y(VACUUM_PULL * knock_mult, _a), true);
            }
            break;
    }
}
