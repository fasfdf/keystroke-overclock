if (world_paused()) exit;
event_inherited();
if (state != ENEMY_STATE.DEAD && (status_halted() || status_has("fear"))) exit;

var _t = chase_target();
var _tx = (_t != noone) ? _t.x : x;
var _ty = (_t != noone) ? _t.y : y;
var _dist = point_distance(x, y, _tx, _ty);
var _to = point_direction(x, y, _tx, _ty);
var _sees = (_t != noone) && can_see(_tx, _ty);
moving = false;
rattle = false;
if (state != ENEMY_STATE.ATTACK && state != ENEMY_STATE.DEAD && state != ENEMY_STATE.STUNNED)
    front_dir += clamp(angle_difference(_to, front_dir), -JUGG_TURN, JUGG_TURN);
face_dir(front_dir);
if (cone_cd > 0) cone_cd--;

switch (state)
{
    case ENEMY_STATE.IDLE:
        if (_sees && _dist < JUGG_AGGRO) state = ENEMY_STATE.CHASE;
        break;

    case ENEMY_STATE.CHASE:
        var _sp = JUGG_SPEED * speed_mult();
        if (_dist > 24) enemy_move(lengthdir_x(_sp, front_dir), lengthdir_y(_sp, front_dir));
        moving = true;
        if (can_attack() && _dist < JUGG_SLAM_RANGE)
        {
            attack = "slam";
            state = ENEMY_STATE.WINDUP;
            state_timer = JUGG_SLAM_WINDUP;
        }
        else if (can_attack() && cone_cd <= 0 && _sees && _dist < JUGG_CONE_RANGE + 30)
        {
            attack = "cone";
            cone_dir = _to;
            state = ENEMY_STATE.WINDUP;
            state_timer = JUGG_CONE_WINDUP;
        }
        if (_dist > JUGG_AGGRO * 1.6) state = ENEMY_STATE.IDLE;
        break;

    case ENEMY_STATE.WINDUP:
        rattle = true;
        state_timer--;
        if (state_timer <= 0)
        {
            state = ENEMY_STATE.ATTACK;
            if (attack == "slam")
            {
                instance_create_depth(x, y - 4, DEPTH_FX, obj_enemy_ring, { radius_max : JUGG_SLAM_RADIUS, frames : JUGG_SLAM_FRAMES });
                camera_shake(3);
                if (elite) pattern_radial(x, y - 12, 8 + bullet_extra(), random(45));
                state_timer = 10;
            }
            else state_timer = JUGG_CONE_FRAMES;
        }
        break;

    case ENEMY_STATE.ATTACK:
        state_timer--;
        if (attack == "cone" && in_cone() && instance_exists(obj_player)) obj_player.take_hit(false);
        if (state_timer <= 0)
        {
            if (attack == "cone") cone_cd = rate(JUGG_CONE_EVERY);
            state = ENEMY_STATE.RECOVER;
            state_timer = rate(JUGG_RECOVER);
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
