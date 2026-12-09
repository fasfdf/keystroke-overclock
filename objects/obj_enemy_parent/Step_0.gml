/// Shared timers and knockback. Children check world_paused() themselves, then call event_inherited().
// A machine that does not respawn (wave spawns) is gone once its death burst has played.
if (alarm_gone) { instance_destroy(); exit; }
if (flash > 0) flash--;
if (slow_timer > 0) slow_timer--;
if (slip_cd > 0) slip_cd--;
move_mult = (slow_timer > 0) ? PUDDLE_SLOW_MULT : 1;
status_tick();
if (charm_cd > 0) charm_cd--;
if (state != ENEMY_STATE.DEAD)
{
    // Frightened: it backs away from you. Charmed: it rams the machine it touches.
    if (status_has("fear") && instance_exists(obj_player))
    {
        var _fa = point_direction(obj_player.x, obj_player.y, x, y);
        enemy_move(lengthdir_x(0.8, _fa), lengthdir_y(0.8, _fa));
    }
    if (status_has("charm") && charm_cd <= 0)
    {
        var _me = id;
        var _hit = noone;
        with (obj_enemy_parent) if (id != _me && can_be_hit() && point_distance(x, y, _me.x, _me.y) < 14) { _hit = id; break; }
        if (_hit != noone) { combat_damage_enemy(_hit, CHARM_TOUCH_DAMAGE, 0, 0, false); charm_cd = CHARM_TOUCH_COOLDOWN; }
        else
        {
            var _ct = chase_target();
            if (_ct != noone) { var _ca = point_direction(x, y, _ct.x, _ct.y); enemy_move(lengthdir_x(0.7, _ca), lengthdir_y(0.7, _ca)); }
        }
    }
}
if (abs(kx) > 0.05 || abs(ky) > 0.05)
{
    enemy_move(kx, ky, true);
    kx *= KNOCKBACK_FRICTION;
    ky *= KNOCKBACK_FRICTION;
}
else { kx = 0; ky = 0; }
depth = -y;
// Lean into movement with a little wobble; settle upright when still.
var _want = moving ? (-facing * MACHINE_TILT + 3 * sin(current_time / 70)) : 0;
tilt = lerp(tilt, _want, MACHINE_TILT_LERP);
