if (world_paused()) exit;
bob++;
x += vx; y += vy;
vx *= 0.85; vy *= 0.85;
if (!instance_exists(obj_player)) exit;
var _p = obj_player;
var _d = point_distance(x, y, _p.x, _p.y - 4);
var _r = board_has_tag("MAGNET") ? MAGNET_RADIUS : SCRAP_MAGNET_RADIUS;
if (_d < _r)
{
    var _a = point_direction(x, y, _p.x, _p.y - 4);
    var _sp = 1 + 3 * (1 - _d / _r);
    x += lengthdir_x(min(_sp, _d), _a);
    y += lengthdir_y(min(_sp, _d), _a);
}
if (_d < 8)
{
    obj_game.run.scrap++;
    sfx_play(snd_key_5, 0.25, 1.8);
    instance_destroy();
}
depth = -y;
