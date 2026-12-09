if (world_paused()) exit;
t++;
if (t >= SHRED_FRAMES) { instance_destroy(); exit; }
if (t >= SHRED_ARM_FRAMES && instance_exists(obj_player)
    && point_distance(x, y, obj_player.x, obj_player.y) <= SHRED_RADIUS + obj_player.hurt_radius())
{
    obj_player.take_hit(false);
}
