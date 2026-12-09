if (world_paused()) exit;
bob++;
life--;
if (life <= 0) { instance_destroy(); exit; }
if (!instance_exists(obj_player)) exit;
var _p = obj_player;
var _d = point_distance(x, y, _p.x, _p.y);
if (board_has_tag("MAGNET") && _d < MAGNET_RADIUS)
{
    var _a = point_direction(x, y, _p.x, _p.y);
    x += lengthdir_x(min(2, _d), _a); y += lengthdir_y(min(2, _d), _a);
}
if (_d < PICKUP_RADIUS)
{
    if (kind == "coolant") { _p.heat_add(-COOLANT_VENT); world_callout("COOLANT -" + string(COOLANT_VENT), "effect"); }
    else { _p.caffeine_timer = CAFFEINE_FRAMES; world_callout("CAFFEINE", "effect"); }
    sfx_play(snd_key_5, 0.5, 1.5);
    instance_destroy();
}
