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
// The shield turns toward you, slowly (not during a sweep): get round it.
if (state != ENEMY_STATE.ATTACK && state != ENEMY_STATE.DEAD && state != ENEMY_STATE.STUNNED)
    shield_dir += clamp(angle_difference(_to, shield_dir), -RIOT_TURN, RIOT_TURN);
face_dir(shield_dir);

switch (state)
{
    case ENEMY_STATE.IDLE:
        if (_sees && _dist < RIOT_AGGRO) { state = ENEMY_STATE.CHASE; state_timer = rate(RIOT_RECOVER_FRAMES) div 2; }
        break;

    case ENEMY_STATE.CHASE:
        var _sp = RIOT_SPEED * speed_mult();
        if (_dist > 40) enemy_move(lengthdir_x(_sp, shield_dir), lengthdir_y(_sp, shield_dir));
        moving = true;
        state_timer--;
        if (state_timer <= 0 && _sees && _dist < RIOT_RANGE && can_attack())
        {
            // Lock the sweep: it starts on one side of you and crosses to the other.
            var _side = choose(-1, 1);
            sweep_from = _to - _side * RIOT_SWEEP_ARC / 2;
            sweep_to = _to + _side * RIOT_SWEEP_ARC / 2;
            laser_dir = sweep_from;
            state = ENEMY_STATE.WINDUP;
            state_timer = RIOT_WINDUP_FRAMES;
        }
        if (_dist > RIOT_AGGRO * 1.5 || !_sees) state = ENEMY_STATE.IDLE;
        break;

    case ENEMY_STATE.WINDUP:
        rattle = true;
        laser_len = laser_reach(laser_dir);
        state_timer--;
        if (state_timer <= 0) { state = ENEMY_STATE.ATTACK; state_timer = RIOT_SWEEP_FRAMES; }
        break;

    case ENEMY_STATE.ATTACK:
        // The sweep: the beam crosses the locked arc; anything it touches is hit.
        state_timer--;
        var _k = 1 - state_timer / RIOT_SWEEP_FRAMES;
        laser_dir = sweep_from + angle_difference(sweep_to, sweep_from) * _k;
        laser_len = laser_reach(laser_dir);
        if (instance_exists(obj_player))
        {
            var _p = obj_player;
            var _ex = x + lengthdir_x(laser_len, laser_dir), _ey = y - 12 + lengthdir_y(laser_len, laser_dir);
            // distance from the player's chest to the beam segment
            var _vx = _ex - x, _vy = _ey - (y - 12);
            var _wx = _p.x - x, _wy = (_p.y - 6) - (y - 12);
            var _l2 = max(1, _vx * _vx + _vy * _vy);
            var _u = clamp((_wx * _vx + _wy * _vy) / _l2, 0, 1);
            var _d = point_distance(_p.x, _p.y - 6, x + _vx * _u, y - 12 + _vy * _u);
            if (_d <= RIOT_LASER_WIDTH + _p.hurt_radius()) _p.take_hit(false);
        }
        if (state_timer <= 0)
        {
            if (elite) pattern_fan(x, y - 12, _to, 3 + bullet_extra(), 30);
            state = ENEMY_STATE.RECOVER;
            state_timer = rate(RIOT_RECOVER_FRAMES);
        }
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
