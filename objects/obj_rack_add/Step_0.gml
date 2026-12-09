if (world_paused()) exit;
event_inherited();
if (state != ENEMY_STATE.DEAD && (status_halted() || status_has("fear"))) exit;
var _t = chase_target();
var _tx = (_t != noone) ? _t.x : x, _ty = (_t != noone) ? _t.y : y;
var _d = point_distance(x, y, _tx, _ty), _to = point_direction(x, y, _tx, _ty);
moving = false;
rattle = false;
if (fire_cd > 0) fire_cd--;
switch (state)
{
    case ENEMY_STATE.IDLE:
        if (_t != noone) state = ENEMY_STATE.CHASE;
        break;
    case ENEMY_STATE.CHASE:
        face_dir(_to);
        if (_d > 50) { var _sp = RACK_SPEED * speed_mult(); enemy_move(lengthdir_x(_sp, _to), lengthdir_y(_sp, _to)); moving = true; }
        if (fire_cd <= 0 && can_attack() && can_see(_tx, _ty)) { aim = _to; state = ENEMY_STATE.WINDUP; state_timer = RACK_WINDUP; }
        break;
    case ENEMY_STATE.WINDUP:
        rattle = true;
        state_timer--;
        if (state_timer <= 0) { pattern_fan(x, y - 14, aim, 3 + bullet_extra(), 30); fire_cd = rate(RACK_FIRE_EVERY); state = ENEMY_STATE.RECOVER; state_timer = 20; }
        break;
    case ENEMY_STATE.RECOVER:
    case ENEMY_STATE.STUNNED:
        state_timer--;
        if (state_timer <= 0) state = ENEMY_STATE.CHASE;
        break;
    case ENEMY_STATE.DEAD:
        respawn_tick();
        break;
}
