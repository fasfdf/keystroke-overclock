if (world_paused()) exit;
t++;
x += lengthdir_x(spd, dir);
y += lengthdir_y(spd, dir);
depth = DEPTH_SHOTS + 1;
if (t > EBULLET_LIFE || position_meeting(x, y, obj_wall) || position_meeting(x, y, obj_glass))
{
    instance_create_depth(x, y, DEPTH_FX, obj_fx, { kind : "ring", radius : 3, colour : make_colour_rgb(255, 60, 150) });
    instance_destroy();
    exit;
}
if (instance_exists(obj_player))
{
    var _p = obj_player;
    if (point_distance(x, y, _p.x, _p.y - 6) <= EBULLET_HIT_RADIUS + _p.hurt_radius() + 2)
    {
        if (_p.take_hit(false)) instance_destroy();
    }
}
