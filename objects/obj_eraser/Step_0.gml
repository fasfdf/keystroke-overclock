if (world_paused()) exit;
t++;
if (instance_exists(follow)) { x = follow.x; y = follow.y - SHOT_ORIGIN_LIFT; }
var _sweep = dir - ERASER_ARC * 0.5 + ERASER_ARC * (t / ERASER_FRAMES);   // the edge sweeps across the arc
var _e = id;
with (obj_enemy_bullet)
{
    var _d = point_distance(_e.x, _e.y, x, y);
    if (_d <= ERASER_RANGE && abs(angle_difference(point_direction(_e.x, _e.y, x, y), _e.dir)) <= ERASER_ARC * 0.5)
    {
        instance_create_depth(x, y, DEPTH_FX, obj_fx, { kind : "ring", radius : 5, colour : make_colour_rgb(255, 170, 200) });
        instance_destroy();
    }
}
sweep_angle = _sweep;
if (t >= ERASER_FRAMES) instance_destroy();
