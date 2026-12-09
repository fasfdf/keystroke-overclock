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
rattle = false;
moving = false;
t++;
if (state == ENEMY_STATE.DEAD) { respawn_tick(); exit; }

// The head sways around the way you are; the blades spin faster during a wind-up.
base_dir += clamp(angle_difference(_to, base_dir), -0.5, 0.5);
head_dir = base_dir + sin(t * 2 * pi / FAN_SWAY_FRAMES) * FAN_SWAY;
face_dir(head_dir);
blade += (state == ENEMY_STATE.WINDUP || state == ENEMY_STATE.ATTACK) ? 40 : 14;

// Airflow: your shots inside the cone are turned toward the wind's heading.
if (state != ENEMY_STATE.STUNNED)
{
    var _fx = x, _fy = y - 9, _hd = head_dir;
    with (obj_shot)
    {
        if (shot == undefined || shot.dead || shot.custom_motion) continue;
        if (point_distance(_fx, _fy, x, y) > FAN_WIND_RANGE) continue;
        if (abs(angle_difference(point_direction(_fx, _fy, x, y), _hd)) > FAN_WIND_ARC / 2) continue;
        shot.dir += angle_difference(_hd, shot.dir) * FAN_WIND_PUSH;
    }
}

switch (state)
{
    case ENEMY_STATE.IDLE:
        if (_sees && _dist < FAN_AGGRO) { state = ENEMY_STATE.CHASE; state_timer = rate(FAN_RECOVER_FRAMES) div 2; }
        break;

    case ENEMY_STATE.CHASE:     // waiting for its next volley
        state_timer--;
        if (state_timer <= 0 && _sees && _dist < FAN_AGGRO && can_attack()) { state = ENEMY_STATE.WINDUP; state_timer = FAN_WINDUP_FRAMES; }
        if (!_sees || _dist > FAN_AGGRO * 1.5) state = ENEMY_STATE.IDLE;
        break;

    case ENEMY_STATE.WINDUP:
        rattle = true;
        state_timer--;
        if (state_timer <= 0) { state = ENEMY_STATE.ATTACK; bursts_left = FAN_BURSTS; state_timer = 0; }
        break;

    case ENEMY_STATE.ATTACK:
        // Radial bursts on a rhythm, each turned half a step so the gaps move.
        state_timer--;
        if (state_timer <= 0)
        {
            var _n = FAN_BURST_COUNT + bullet_extra();
            pattern_radial(x, y - 9, _n, (FAN_BURSTS - bursts_left) * 180 / _n);
            bursts_left--;
            state_timer = FAN_BURST_GAP;
            if (bursts_left <= 0)
            {
                state = ENEMY_STATE.RECOVER;
                state_timer = rate(FAN_RECOVER_FRAMES);
                if (elite) { spiral_left = 40; spiral_angle = head_dir; }
            }
        }
        break;

    case ENEMY_STATE.RECOVER:
    case ENEMY_STATE.STUNNED:
        state_timer--;
        if (spiral_left > 0)
        {
            spiral_left--;
            if (spiral_left mod 5 == 0) { pattern_spiral(x, y - 9, spiral_angle, 3); spiral_angle += 17; }
        }
        if (state_timer <= 0) state = ENEMY_STATE.CHASE;
        break;
}
