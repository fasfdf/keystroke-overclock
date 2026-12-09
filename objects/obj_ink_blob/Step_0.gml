if (world_paused()) exit;
t++;
var _k = min(1, t / INK_FLIGHT_FRAMES);
x = lerp(sx, ex, _k);
y = lerp(sy, ey, _k);
z = sin(_k * pi) * INK_ARC_HEIGHT;
depth = DEPTH_SHOTS;
if (_k >= 1)
{
    if (instance_exists(obj_player) && point_distance(x, y, obj_player.x, obj_player.y) <= INK_HIT_RADIUS + obj_player.hurt_radius())
    {
        obj_player.take_hit(false);
    }
    instance_create_depth(x, y, DEPTH_PUDDLE, obj_puddle, { radius : INK_PUDDLE_RADIUS, frames : INK_PUDDLE_FRAMES, team : "enemy" });
    instance_create_depth(x, y, DEPTH_FX, obj_fx, { kind : "ring", radius : INK_HIT_RADIUS, colour : make_colour_rgb(70, 60, 160) });
    if (burst) pattern_radial(x, y - 4, 6 + bullet_extra(), irandom(59));   // elite: the landing marker was the tell
    instance_destroy();
}
