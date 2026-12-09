/// obj_enemy_parent: shared flow for everything that can be shot. Every enemy is a machine (pillar 6).
// Children set hp_max (and drops) before event_inherited(), then run their own state machine: a switch on
// `state` in their Step, using the ENEMY_STATE values below and the helpers here.
enum ENEMY_STATE
{
    IDLE,
    CHASE,
    WINDUP,     // the telegraph: every attack has one
    ATTACK,
    RECOVER,
    STUNNED,
    DEAD,
}

if (!variable_instance_exists(id, "hp_max")) hp_max = 1;
if (!variable_instance_exists(id, "drops")) drops = true;   // rolls for a keycap drop on death
if (!variable_instance_exists(id, "knock_mult")) knock_mult = 1;   // 0 = cannot be pushed
// Placeholder machine look (polish backlog has the real sprites): eye pixels relative to the origin, facing right.
if (!variable_instance_exists(id, "eye_dy")) eye_dy = -8;       // eye height above the feet
if (!variable_instance_exists(id, "eye_gap")) eye_gap = 2;      // half the distance between the eyes
if (!variable_instance_exists(id, "eye_shift")) eye_shift = 1;  // eyes slide this far toward the facing side
if (!variable_instance_exists(id, "respawns")) respawns = true;  // test room: reboots at its start after a while
if (!variable_instance_exists(id, "elite")) elite = false;       // "Overclocked" machine: faster, tougher, an extra pattern
if (!variable_instance_exists(id, "scales")) scales = true;      // false: never scaled by the floor (training targets)
if (!variable_instance_exists(id, "pack_slot")) pack_slot = 0;   // place in a pack (hounds flank by slot)
if (!variable_instance_exists(id, "scrap_drop")) scrap_drop = true;   // drops scrap (paperclips) when destroyed
if (!variable_instance_exists(id, "boss")) boss = false;             // Alt+F4 spares bosses; Task Manager takes a phase
base_hp = hp_max;
hp = hp_max;
state = ENEMY_STATE.IDLE;
state_timer = 0;
home_x = x;         // where it respawns
home_y = y;
flash = 0;          // hit flash frames
slow_timer = 0;     // > 0 while standing in a slowing puddle
move_mult = 1;      // movement multiplier (slows apply here)
slip_cd = 0;        // N-Key Rollover trail cooldown
kx = 0;             // knockback velocity
ky = 0;
depth = -y;
facing = 1;         // 1 right, -1 left (flips the sprite and slides the eyes)
tilt = 0;           // current lean, degrees
moving = false;     // children set this each Step: leaning and wobbling while true
rattle = false;     // children set this during a wind-up: shakes and the eyes flash red

// ------------------------------------------------------------------ statuses (one shared system)
// status[$ name] = { t : frames left (-1 = until death), n : stacks }. Names:
//   sleep  : does nothing, takes SLEEP_BONUS more damage        root   : cannot move (it can still attack)
//   freeze : does nothing                                       burn, poison, corrode : damage over time
//   charm  : fights other machines, never you                   fear   : runs from you, does not attack
//   flag   : takes FLAG_BONUS more damage                       mark   : Ctrl+F's target (shots curve to it)
//   sticky : sticky notes, STICKY_BONUS more damage per stack, they stay until it is destroyed
status = {};
charm_cd = 0;
status_add = function(_name, _frames, _stacks = 0)
{
    if (state == ENEMY_STATE.DEAD) return;
    var _st = status[$ _name];
    if (_st == undefined) { _st = { t : _frames, n : 0 }; status[$ _name] = _st; }
    else if (_frames < 0 || _st.t >= 0) _st.t = (_frames < 0) ? -1 : max(_st.t, _frames);
    _st.n += _stacks;
    if (_name == "sleep" || _name == "freeze") rattle = false;
};
status_has = function(_name)
{
    return status[$ _name] != undefined;
};
status_stacks = function(_name)
{
    var _st = status[$ _name];
    return (_st == undefined) ? 0 : _st.n;
};
/// Asleep or frozen: children skip their whole state machine while this is true (the parent still moves
/// knockback and ticks statuses).
status_halted = function()
{
    return status_has("sleep") || status_has("freeze");
};
/// Damage taken multiplier from flags, sleep and sticky notes.
damage_taken_mult = function()
{
    var _m = 1;
    if (status_has("flag")) _m += FLAG_BONUS;
    if (status_has("sleep")) _m += SLEEP_BONUS;
    _m += STICKY_BONUS * min(STICKY_MAX, status_stacks("sticky"));
    return _m;
};
/// Damage over time and timers. Called by the parent Step.
status_tick = function()
{
    var _names = variable_struct_get_names(status);
    status_frame++;
    var _tick = (status_frame mod STATUS_TICK == 0);
    for (var i = 0; i < array_length(_names); i++)
    {
        var _nm = _names[i];
        var _st = status[$ _nm];
        if (_st == undefined) continue;     // a damage tick destroyed it this frame (its statuses were cleared)
        if (_tick && state != ENEMY_STATE.DEAD)
        {
            var _dps = 0;
            if (_nm == "burn") _dps = BURN_DPS;
            if (_nm == "poison") _dps = POISON_DPS;
            if (_nm == "corrode") _dps = CORRODE_DPS;
            if (_dps > 0) { status_ticking = true; combat_damage_enemy(id, _dps * STATUS_TICK / 60, 0, 0, false); status_ticking = false; }
        }
        if (_st.t > 0) { _st.t--; if (_st.t == 0 && status[$ _nm] == _st) variable_struct_remove(status, _nm); }
    }
};
status_frame = 0;
status_ticking = false;     // true while a damage-over-time tick lands (those do not wake a sleeper)
/// Small marks over the machine for each status, so you can read what it has.
status_draw = function()
{
    var _x = x, _y = bbox_top - 6;
    var _col = undefined;
    if (status_has("freeze")) { draw_set_alpha(0.45); draw_set_colour(make_colour_rgb(140, 210, 255)); draw_rectangle(bbox_left, bbox_top, bbox_right, bbox_bottom, false); draw_set_alpha(1); }
    if (status_has("sleep")) ui_text_draw_outlined(_x + 4, _y - 4 - (current_time div 300) mod 3, "Z", make_colour_rgb(170, 190, 255), c_black);
    if (status_has("root")) { draw_set_colour(make_colour_rgb(200, 170, 90)); draw_ellipse(x - 7, y - 2, x + 7, y + 2, true); }
    if (status_has("burn") && (current_time div 80) mod 2 == 0) { draw_set_colour(make_colour_rgb(255, 140, 40)); draw_triangle(_x - 3, y - 2, _x + 3, y - 2, _x, y - 9, false); }
    if (status_has("poison")) { draw_set_colour(make_colour_rgb(120, 230, 90)); draw_circle(_x - 4, _y + 2, 1.5, false); }
    if (status_has("corrode")) { draw_set_colour(make_colour_rgb(150, 110, 60)); draw_circle(_x + 4, _y + 2, 1.5, false); }
    if (status_has("charm")) ui_text_draw_outlined(_x - 2, _y - 6, "<3", make_colour_rgb(255, 130, 200), c_black);
    if (status_has("fear")) ui_text_draw_outlined(_x - 6, _y - 6, "!!", make_colour_rgb(255, 255, 140), c_black);
    if (status_has("flag")) { draw_set_colour(c_red); draw_line(bbox_right, bbox_top, bbox_right, bbox_top - 7); draw_rectangle(bbox_right + 1, bbox_top - 7, bbox_right + 4, bbox_top - 5, false); }
    if (status_has("mark")) ui_draw_ring(x, y - 8, 9 + sin(current_time / 120), 1, make_colour_rgb(255, 80, 80), 0.9);
    var _n = status_stacks("sticky");
    for (var i = 0; i < min(_n, 5); i++) { draw_set_colour(make_colour_rgb(255, 240, 110)); draw_rectangle(bbox_left + i * 3, bbox_top + 2, bbox_left + i * 3 + 2, bbox_top + 4, false); }
    if (instance_exists(obj_player) && obj_player.tab_target == id) ui_draw_ring(x, y - 8, 12, 1, make_colour_rgb(140, 235, 255), 0.8);
    draw_set_colour(c_white);
};

/// Shots, splashes, shockwaves and trails call this through combat_damage_enemy.
take_damage = function(_amount, _kx = 0, _ky = 0, _crit = false)
{
    if (!can_be_hit()) return;
    _amount *= damage_taken_mult();
    // Zzz: the first hit on a sleeping machine deals the bonus and wakes it.
    if (!status_ticking && status_has("sleep")) variable_struct_remove(status, "sleep");
    hp = max(0, hp - _amount);
    flash = HIT_FLASH_FRAMES;
    kx += _kx * knock_mult;
    ky += _ky * knock_mult;
    instance_create_depth(x + irandom_range(-3, 3), bbox_top - 4, DEPTH_FX, obj_fx,
        { kind : "number", text : string(round(_amount * 10) / 10) + (_crit ? "!" : ""),
          colour : _crit ? make_colour_rgb(255, 110, 40) : make_colour_rgb(255, 230, 120) });
    if (hp <= 0) die();
};

/// Death: burst, maybe drop a keycap (elites always drop a better one), then the child decides (respawn, stay
/// down ...) in its DEAD state.
die = function()
{
    state = ENEMY_STATE.DEAD;
    state_timer = 0;
    if (scales && instance_exists(obj_game)) obj_game.run.kills++;     // machines destroyed (the results screen)
    kx = 0;
    ky = 0;
    instance_create_depth(x, y - 12, DEPTH_FX, obj_fx, { kind : "burst", colour : death_colour });
    if (elite) drop_keycap(x, y, (random(1) < ELITE_DROP_TIER2) ? 2 : 3);
    else if (drops && random(1) < DROP_CHANCE) drop_keycap(x, y);
    if (scrap_drop) drop_scrap(x, y, irandom_range(SCRAP_MIN, SCRAP_MAX) + (elite ? SCRAP_ELITE_BONUS : 0));
    status = {};
    // Shift+Delete (scr_shortcuts) may erase it cleanly: no death hazard.
    if (!shortcut_on_kill(id)) on_die();
    if (!respawns) alarm_gone = true;
};
alarm_gone = false;     // a machine that does not respawn is removed once its death is done (see Step)

/// The floor's difficulty (scr_tuning DIFF_ tables) and elite status: health now, speed and attack rate live.
apply_difficulty = function()
{
    if (!scales) return;
    var _frac = (hp_max > 0) ? hp / hp_max : 1;
    hp_max = base_hp * floor_diff(DIFF_ENEMY_HP) * (elite ? ELITE_HP_MULT : 1);
    if (state != ENEMY_STATE.DEAD) hp = max(1, hp_max * _frac);
};

/// Movement multiplier: the floor, elite status and slowing puddles.
speed_mult = function()
{
    if (!scales) return move_mult;
    return floor_diff(DIFF_MOVE_SPEED) * (elite ? ELITE_SPEED_MULT : 1) * move_mult;
};

/// An attack cooldown in frames, shortened by the floor's attack rate (and for elites). Wind-ups never shrink.
rate = function(_frames)
{
    if (!scales) return _frames;
    return max(10, round(_frames / (floor_diff(DIFF_ATTACK_RATE) * (elite ? 1.2 : 1))));
};

/// Does something in front of it stop a player shot travelling in direction _dir? (Riot Bot's shield.)
blocks_shot = function(_dir)
{
    return false;
};

/// May it start an attack now? Only on screen, so nothing fires at you from off screen without warning.
can_attack = function()
{
    if (status_has("charm") || status_has("fear") || status_halted()) return false;
    return on_screen(x, y - 8);
};
on_die = function() {};    // children replace this for their own death effect (after event_inherited)
death_colour = c_white;

/// Stunned (Full Stop, Paper Jam, the capacitor EMP): drops whatever it was doing, including a wind-up.
stun = function(_frames)
{
    if (state == ENEMY_STATE.DEAD) return;
    state_timer = (state == ENEMY_STATE.STUNNED) ? max(state_timer, _frames) : _frames;
    state = ENEMY_STATE.STUNNED;
    rattle = false;
};

can_be_hit = function()
{
    return state != ENEMY_STATE.DEAD && hp > 0;
};

/// Move by (dx, dy) with the feet box against walls and props, one axis at a time. Returns true if blocked.
enemy_move = function(_dx, _dy, _forced = false)
{
    if (!_forced && (status_has("root") || status_halted())) return true;   // Glue: stuck where it is
    var _blocked = false;
    if (_dx != 0)
    {
        if (collision_rectangle(x - 5 + _dx, y - 4, x + 5 + _dx, y, obj_solid, false, true) == noone) x += _dx;
        else _blocked = true;
    }
    if (_dy != 0)
    {
        if (collision_rectangle(x - 5, y - 4 + _dy, x + 5, y + _dy, obj_solid, false, true) == noone) y += _dy;
        else _blocked = true;
    }
    return _blocked;
};

/// Can it see (_tx, _ty)? Walls block sight; props do not.
can_see = function(_tx, _ty)
{
    return collision_line(x, y - ENEMY_SIGHT_LIFT, _tx, _ty - ENEMY_SIGHT_LIFT, obj_wall, false, true) == noone;
};

/// Face toward a horizontal direction (ignores near-vertical movement so it does not flicker).
face_dir = function(_dir)
{
    var _hx = lengthdir_x(1, _dir);
    if (abs(_hx) > 0.2) facing = sign(_hx);
};

/// DEAD state for machines that reboot (test room). Call each Step while DEAD.
respawn_tick = function()
{
    if (!respawns) return;
    state_timer++;
    if (state_timer >= ENEMY_RESPAWN_FRAMES)
    {
        x = home_x;
        y = home_y;
        hp = hp_max;
        state = ENEMY_STATE.IDLE;
        tilt = 0;
    }
};

/// Placeholder machine drawing: the prop sprite leaning into its movement, rattling during a wind-up,
/// with two glowing eye pixels (amber, or flashing red during a wind-up).
machine_draw = function()
{
    var _col = c_white;
    if (slow_timer > 0) _col = make_colour_rgb(255, 170, 215);
    if (flash > 0) _col = c_red;
    var _sx = rattle ? irandom_range(-1, 1) : 0;
    var _sy = rattle ? irandom_range(-1, 0) : 0;
    if (elite)
    {
        // Overclocked: a hot glow pulsing around the body
        var _p = 0.5 + 0.5 * sin(current_time / 90);
        gpu_set_blendmode(bm_add);
        for (var i = 0; i < 4; i++)
        {
            draw_sprite_ext(sprite_index, 0, x + _sx + lengthdir_x(1, i * 90), y + _sy + lengthdir_y(1, i * 90), facing, 1, tilt,
                make_colour_rgb(255, 60, 40), 0.35 + 0.35 * _p);
        }
        gpu_set_blendmode(bm_normal);
    }
    draw_sprite_ext(sprite_index, 0, x + _sx, y + _sy, facing, 1, tilt, _col, 1);
    if (rattle && (current_time div 60) mod 2 == 0)
    {
        gpu_set_blendmode(bm_add);
        draw_sprite_ext(sprite_index, 0, x + _sx, y + _sy, facing, 1, tilt, c_white, 0.5);
        gpu_set_blendmode(bm_normal);
    }
    // Eyes follow the lean: rotate their offset around the feet by the tilt.
    var _eye = rattle ? (((current_time div 60) mod 2 == 0) ? c_white : c_red) : (elite ? make_colour_rgb(255, 70, 60) : make_colour_rgb(255, 190, 60));
    for (var i = -1; i <= 1; i += 2)
    {
        var _ox = i * eye_gap + facing * eye_shift;
        var _ex = x + _sx + _ox * dcos(tilt) + eye_dy * dsin(tilt);
        var _ey = y + _sy - _ox * dsin(tilt) + eye_dy * dcos(tilt);
        draw_set_alpha(0.35);
        draw_set_colour(_eye);
        draw_rectangle(_ex - 1, _ey - 1, _ex + 1, _ey + 1, false);   // glow
        draw_set_alpha(1);
        draw_point(_ex, _ey);
    }
    draw_set_colour(c_white);
};

/// What to chase: the player, or a dash decoy if one is closer.
chase_target = function()
{
    if (status_has("charm"))
    {
        // Charmed: it goes after the nearest other machine instead.
        var _me = id, _best_t = noone, _bd = infinity;
        with (obj_enemy_parent)
        {
            if (id == _me || !can_be_hit() || status_has("charm")) continue;
            var _dd = point_distance(x, y, _me.x, _me.y);
            if (_dd < _bd) { _bd = _dd; _best_t = id; }
        }
        return _best_t;
    }
    var _t = instance_exists(obj_player) ? obj_player.id : noone;
    var _best = (_t != noone) ? point_distance(x, y, _t.x, _t.y) : infinity;
    with (obj_decoy)
    {
        var _d = point_distance(x, y, other.x, other.y);
        if (_d < _best) { _best = _d; _t = id; }
    }
    return _t;
};

apply_difficulty();

/// "?" potted-plant transmutation: a non-boss machine becomes a harmless potted plant.
transmute = function()
{
    if (boss || state == ENEMY_STATE.DEAD) return;
    instance_create_depth(x, y, -y, obj_potted_plant);
    instance_create_depth(x, y - 8, DEPTH_FX, obj_fx, { kind : "ring", radius : 14, colour : make_colour_rgb(110, 220, 110) });
    var _drops = drops;
    drops = false;
    scrap_drop = false;
    hp = 0;
    die();
    drops = _drops;
};
