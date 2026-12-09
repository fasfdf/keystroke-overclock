if (world_paused()) exit;
life--;
var _p = id;
if (team == "enemy" || team == "all")
{
    with (obj_player)
    {
        if (point_distance(x, y, _p.x, _p.y) <= _p.radius) slow_timer = 2;   // refreshed every frame you stand in it
    }
}
if (team != "enemy")
{
    with (obj_enemy_parent)
    {
        if (point_distance(x, y, _p.x, _p.y) <= _p.radius) slow_timer = 2;   // refreshed every frame it stands here
    }
}
if (life <= 0) instance_destroy();
