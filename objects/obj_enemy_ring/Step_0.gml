if (world_paused()) exit;
t++;
var _prev = radius;
radius = radius_max * min(1, t / frames);
if (!hit && instance_exists(obj_player))
{
    var _d = point_distance(x, y, obj_player.x, obj_player.y - 4);
    // the edge swept past you this frame (with a little thickness)
    if (_d >= _prev - 4 - obj_player.hurt_radius() && _d <= radius + 3 + obj_player.hurt_radius())
    {
        if (obj_player.take_hit(false)) hit = true;
    }
}
if (t >= frames + 6) instance_destroy();
