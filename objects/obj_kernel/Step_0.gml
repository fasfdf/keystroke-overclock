if (world_paused()) exit;
event_inherited();
if (state == ENEMY_STATE.DEAD) exit;
moving = false;
rattle = false;
x = xstart;     // bolted to the floor
y = ystart;
if (!active)
{
    if (player_in_arena())
    {
        active = true;
        obj_game.callout = "KERNEL-11";
        obj_game.callout_sub = "THE MAINFRAME IS AWAKE";
        obj_game.callout_timer = CALLOUT_FRAMES;
        camera_shake(4);
    }
    exit;
}
if (phase == 3 && crashed <= 0) kheat = max(0, kheat - KERNEL_HEAT_VENT);
if (crashed > 0) { crashed--; if (crashed <= 0) kheat = 0; }

// Shielded: it waits for its cores (the arena is quiet but the adds keep coming).
var _t = obj_player;
var _hasp = instance_exists(_t);
if (shield)
{
    var _left = 0;
    for (var i = 0; i < array_length(cores); i++) if (instance_exists(cores[i]) && cores[i].state != ENEMY_STATE.DEAD) _left++;
    if (_left == 0) next_phase();
    exit;
}

// Adds: server racks hatch from spawn markers (every phase).
add_t--;
if (add_t <= 0)
{
    add_t = KERNEL_ADD_EVERY * ((phase == 3) ? 0.75 : 1);
    var _n = instance_number(obj_rack_add) + instance_number(obj_spawn_marker);
    if (_n < KERNEL_ADDS_MAX)
    {
        repeat (2)
        {
            var _sx = random_range(arena[0] + 24, arena[2] - 24), _sy = random_range(y + 30, arena[3] - 24);
            if (_hasp && point_distance(_sx, _sy, _t.x, _t.y) < 60) continue;
            if (collision_rectangle(_sx - 6, _sy - 6, _sx + 6, _sy, obj_solid, false, true) != noone) continue;
            instance_create_depth(_sx, _sy, DEPTH_PUDDLE - 1, obj_spawn_marker, { what : "rack", elite : false, encounter : noone, pack_slot : 0 });
        }
    }
}

// Phase 2 and up: Delete zones under you.
if (phase >= 2 && _hasp)
{
    del_t--;
    if (del_t <= 0)
    {
        del_t = (phase == 3) ? 200 : 260;
        var _h = KERNEL_DELETE_SIZE / 2;
        var _zx = clamp(_t.x, arena[0] + _h, arena[2] - _h), _zy = clamp(_t.y - 4, y + 10 + _h, arena[3] - _h);
        instance_create_depth(_zx, _zy, DEPTH_PUDDLE - 2, obj_delete_zone, { size : KERNEL_DELETE_SIZE });
    }
}

switch (state)
{
    case ENEMY_STATE.IDLE:
    case ENEMY_STATE.CHASE:
        gap_t--;
        if (gap_t <= 0 && _hasp)
        {
            var _pool = (phase == 1) ? ["fan", "ring", "fan", "wall"] : ["fan", "ring", "spiral", "wall"];
            attack = _pool[irandom(array_length(_pool) - 1)];
            aim = point_direction(x, y - 24, _t.x, _t.y - 6);
            spin = random(360);
            state = ENEMY_STATE.WINDUP;
            state_timer = (phase == 3) ? round(KERNEL_WINDUP * 0.75) : KERNEL_WINDUP;
        }
        break;
    case ENEMY_STATE.WINDUP:
        rattle = true;
        state_timer--;
        if (state_timer <= 0)
        {
            fire_volley();
            state = ENEMY_STATE.ATTACK;
            state_timer = (attack == "spiral") ? 40 : 6;
        }
        break;
    case ENEMY_STATE.ATTACK:
        if (attack == "spiral" && spiral_left > 0)
        {
            spiral_left--;
            if (spiral_left mod 5 == 0) pattern_spiral(x, y - 24, spin + (40 - spiral_left) * 7, 4, (phase == 3) ? 1.2 : 0.9);
        }
        state_timer--;
        if (state_timer <= 0)
        {
            state = ENEMY_STATE.RECOVER;
            state_timer = 10;
        }
        break;
    case ENEMY_STATE.RECOVER:
        state_timer--;
        if (state_timer <= 0) { state = ENEMY_STATE.CHASE; gap_t = KERNEL_GAP[phase]; }
        break;
    case ENEMY_STATE.STUNNED:
        state_timer--;
        if (state_timer <= 0) { state = ENEMY_STATE.CHASE; gap_t = KERNEL_GAP[phase]; }
        break;
}
