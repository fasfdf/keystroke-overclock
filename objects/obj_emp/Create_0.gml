/// obj_emp: a capacitor socket's EMP. Everything happens at once: machines in range are
/// stunned and take a little damage, enemy projectiles in range are deleted. Then the ring plays out.
t = 0;
var _x = x, _y = y + SHOT_ORIGIN_LIFT;
with (obj_enemy_parent)
{
    if (can_be_hit() && point_distance(x, y, _x, _y) <= EMP_RADIUS)
    {
        combat_damage_enemy(id, EMP_DAMAGE, 0, 0, false);
        stun(EMP_STUN_FRAMES);
    }
}
with (obj_enemy_bullet) if (point_distance(x, y, _x, _y) <= EMP_RADIUS) instance_destroy();
camera_shake(2);
sfx_play(snd_crash, 0.35, 1.6);
