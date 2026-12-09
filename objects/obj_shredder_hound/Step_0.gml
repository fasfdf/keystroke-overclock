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
        state_timer--;
        if (state_timer <= 0 && _sees && _dist < HOUND_AGGRO) state = ENEMY_STATE.CHASE;
        break;

    case ENEMY_STATE.CHASE:
        // Zigzag in: swing either side of the target, with a little jitter so it looks erratic. Far away, pack
        // members also swing out to their own side, so a pack closes in from several angles.
        zig_phase += 1;
        if (zig_phase mod zig_frames == 0) zig_frames = HOUND_ZIGZAG_FRAMES + irandom_range(-6, 6);
        var _swing = HOUND_ZIGZAG * sin(zig_phase / zig_frames * pi) + random_range(-10, 10);
        var _flank = (_dist > HOUND_LUNGE_RANGE * 1.6) ? pack_offset : 0;
        var _dir = _to + _swing + _flank;
        var _sp = HOUND_SPEED * speed_mult();
        enemy_move(lengthdir_x(_sp, _dir), lengthdir_y(_sp, _dir));
        moving = true;
        face_dir(_dir);
        if (_dist < HOUND_LUNGE_RANGE && can_attack())
        {
            // Stop and rev. The lunge direction is locked now, so the telegraph shows exactly where it goes.
            state = ENEMY_STATE.WINDUP;
            state_timer = HOUND_WINDUP_FRAMES;
            lunge_dir = _to;
            face_dir(lunge_dir);
        }
        if (_dist > HOUND_AGGRO * 1.5 || !_sees) { state = ENEMY_STATE.IDLE; state_timer = HOUND_IDLE_FRAMES; }   // lost you
        break;

    case ENEMY_STATE.WINDUP:
        rattle = true;
        state_timer--;
        if (state_timer <= 0)
        {
            state = ENEMY_STATE.ATTACK;
            state_timer = HOUND_LUNGE_FRAMES;
        }
        break;

    case ENEMY_STATE.ATTACK:
        // Lunge straight. Contact damage only now, and a trail of shreds behind it. A wall or prop stops it dead.
        state_timer--;
        moving = true;
        var _ls = HOUND_LUNGE_SPEED * speed_mult();
        var _blocked = enemy_move(lengthdir_x(_ls, lunge_dir), lengthdir_y(_ls, lunge_dir));
        if (state_timer mod SHRED_EVERY == 0) instance_create_depth(x + irandom_range(-2, 2), y - 1, DEPTH_PUDDLE - 2, obj_shred);
        if (instance_exists(obj_player) && point_distance(x, y, obj_player.x, obj_player.y) <= HOUND_HIT_RADIUS + obj_player.hurt_radius())
        {
            if (obj_player.take_hit(true)) { state = ENEMY_STATE.RECOVER; state_timer = rate(HOUND_RECOVER_FRAMES); }
        }
        if (_blocked || state_timer <= 0)
        {
            if (elite) pattern_radial(x, y - 6, 8 + bullet_extra(), lunge_dir);   // elite: a burst of shreds as it stops
            if (_blocked) { state = ENEMY_STATE.STUNNED; state_timer = ENEMY_STUN_FRAMES; camera_shake(1); }
            else { state = ENEMY_STATE.RECOVER; state_timer = rate(HOUND_RECOVER_FRAMES); }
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
