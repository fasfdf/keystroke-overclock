if (world_paused()) exit;
t++;
if (instance_exists(obj_player))
{
    var _p = obj_player;
    if (_p.x >= x && _p.x <= x + w && _p.y >= y && _p.y <= y + h) _p.heat_add(TUT_HEAT_PAD_RATE);
}
