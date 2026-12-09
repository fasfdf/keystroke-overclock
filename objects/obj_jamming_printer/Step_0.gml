if (world_paused()) exit;
event_inherited();
// Asleep, frozen or frightened (statuses on obj_enemy_parent): its own behaviour waits.
if (state != ENEMY_STATE.DEAD && (status_halted() || status_has("fear"))) exit;

var _t = chase_target();
var _tx = (_t != noone) ? _t.x : x;
var _ty = (_t != noone) ? _t.y : y;
var _dist = point_distance(x, y, _tx, _ty);
var _to = point_direction(x, y, _tx, _ty);
var _sees = (_t != noone) && can_see(_tx, _ty);
moving = false;
rattle = false;

switch (state)
{
    case ENEMY_STATE.IDLE:
        if (_sees && _dist < PRINTER_AGGRO) { state = ENEMY_STATE.CHASE; state_timer = rate(PRINTER_RECOVER_FRAMES) div 2; }
        break;

    case ENEMY_STATE.CHASE:
        // Keep its distance: back off when you are close, creep in when you are far, sidestep in between.
        var _dir = _to + 90 * strafe;
        if (_dist < PRINTER_RANGE_MIN) _dir = _to + 180;
        else if (_dist > PRINTER_RANGE_MAX) _dir = _to;
        var _sp = PRINTER_SPEED * speed_mult();
        if (enemy_move(lengthdir_x(_sp, _dir), lengthdir_y(_sp, _dir))) strafe = -strafe;
        moving = true;
        face_dir(_to);
        state_timer--;
        if (state_timer <= 0 && _sees && _dist <= PRINTER_RANGE_MAX + 30 && can_attack())
        {
            // Lock the target now, so the telegraph shows exactly where the attack goes.
            state = ENEMY_STATE.WINDUP;
            state_timer = PRINTER_WINDUP_FRAMES;
            aim_x = _tx;
            aim_y = _ty;
            aim_dir = point_direction(x, y - 8, _tx, _ty - 6);
        }
        if (_dist > PRINTER_AGGRO * 1.5 || !_sees) state = ENEMY_STATE.IDLE;
        break;

    case ENEMY_STATE.WINDUP:
        rattle = true;
        state_timer--;
        if (state_timer <= 0) state = ENEMY_STATE.ATTACK;
        break;

    case ENEMY_STATE.ATTACK:
        if (next_fan) pattern_fan(x, y - 8, aim_dir, floor_diff(DIFF_PRINTER_FAN), PRINTER_FAN_SPREAD, PRINTER_FAN_SPEED);
        else instance_create_depth(x, y - 12, DEPTH_SHOTS, obj_ink_blob, { sx : x, sy : y, ex : aim_x, ey : aim_y, burst : elite });
        next_fan = !next_fan;
        kx -= lengthdir_x(1.2, _to);   // a little kick back
        ky -= lengthdir_y(1.2, _to);
        state = ENEMY_STATE.RECOVER;
        state_timer = rate(PRINTER_RECOVER_FRAMES);
        break;

    case ENEMY_STATE.RECOVER:
    case ENEMY_STATE.STUNNED:
        state_timer--;
        if (state_timer <= 0) { state = ENEMY_STATE.CHASE; state_timer = 0; if (irandom(2) == 0) strafe = -strafe; }
        break;

    case ENEMY_STATE.DEAD:
        respawn_tick();
        break;
}
