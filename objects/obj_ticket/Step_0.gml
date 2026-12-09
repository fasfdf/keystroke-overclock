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
t++;

switch (state)
{
    case ENEMY_STATE.IDLE:
        if (_sees && _dist < HOUND_AGGRO * 1.3) state = ENEMY_STATE.CHASE;
        break;

    case ENEMY_STATE.CHASE:
        // Toward you, weaving: forward speed plus a sideways sine wave (the flock shares the wave, offset by phase).
        var _w = 2 * pi / TICKET_WAVE_FRAMES;
        var _side = cos(t * _w + degtorad(phase)) * TICKET_WAVE_AMP * _w;
        var _sp = TICKET_SPEED * speed_mult();
        enemy_move(lengthdir_x(_sp, _to) + lengthdir_x(_side, _to + 90), lengthdir_y(_sp, _to) + lengthdir_y(_side, _to + 90));
        moving = true;
        face_dir(_to);
        if (_dist < TICKET_DART_RANGE && can_attack()) { state = ENEMY_STATE.WINDUP; state_timer = TICKET_WINDUP_FRAMES; dart_dir = _to; }
        if (!_sees) state = ENEMY_STATE.IDLE;
        break;

    case ENEMY_STATE.WINDUP:
        rattle = true;
        state_timer--;
        if (state_timer <= 0)
        {
            state = ENEMY_STATE.ATTACK;
            state_timer = TICKET_DART_FRAMES;
            if (elite) pattern_aimed(x, y - 4, _tx, _ty - 6);
        }
        break;

    case ENEMY_STATE.ATTACK:
        state_timer--;
        moving = true;
        var _ds = TICKET_DART_SPEED * speed_mult();
        var _blocked = enemy_move(lengthdir_x(_ds, dart_dir), lengthdir_y(_ds, dart_dir));
        if (instance_exists(obj_player) && point_distance(x, y, obj_player.x, obj_player.y) <= TICKET_HIT_RADIUS + obj_player.hurt_radius())
        {
            if (obj_player.take_hit(true)) { state = ENEMY_STATE.RECOVER; state_timer = rate(TICKET_RECOVER_FRAMES); }
        }
        if (_blocked || state_timer <= 0) { state = ENEMY_STATE.RECOVER; state_timer = rate(TICKET_RECOVER_FRAMES); }
        break;

    case ENEMY_STATE.RECOVER:
    case ENEMY_STATE.STUNNED:
        // Drift back out while recovering
        state_timer--;
        if (state == ENEMY_STATE.RECOVER) enemy_move(lengthdir_x(-0.6, _to), lengthdir_y(-0.6, _to));
        if (state_timer <= 0) state = ENEMY_STATE.CHASE;
        break;

    case ENEMY_STATE.DEAD:
        respawn_tick();
        break;
}
