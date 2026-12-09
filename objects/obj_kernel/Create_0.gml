/// obj_kernel: KERNEL-11, the mainframe on the top floor. Three phases, one health segment
/// each (the bar at the top of the screen):
///   1  bullet volleys (fan, ring, spiral, wall) and server-rack adds;
///   2  the same plus Delete zones: a square is marked, then erased; it hurts anything on it and stays gone a while;
///   3  CAPS LOCK: it Overclocks (faster volleys) and runs its own Heat gauge. Damage you deal fills it; at 100 it
///      crashes and is stunned (and takes extra damage).
/// Between phases: the segment empties, a shield goes up and KERNEL_CORES cores rise; break
/// them all to drop the shield and start the next phase. Task Manager removes one phase. Every attack has a tell.
/// Set on creation (scr_floorgen): arena = [x1, y1, x2, y2] in room pixels.
hp_max = KERNEL_HP;
boss = true;
scales = false;
drops = false;
scrap_drop = false;
respawns = false;
knock_mult = 0;
eye_dy = -40;
eye_gap = 6;
eye_shift = 0;
event_inherited();
death_colour = make_colour_rgb(120, 220, 160);
phase = 1;
active = false;         // wakes when you step into the arena
shield = false;
cores = [];
attack = "";            // fan, ring, spiral, wall
aim = 270;
spin = 0;
gap_t = 60;
add_t = KERNEL_ADD_EVERY div 2;
del_t = 120;
kheat = 0;              // phase 3: its own Heat gauge
crashed = 0;            // phase 3: stun frames left after its Heat tops out
won = false;

seg = function(_phase) { return hp_max * (3 - _phase) / 3; };     // health at which _phase ends
player_in_arena = function()
{
    if (!instance_exists(obj_player)) return false;
    var _p = obj_player;
    return _p.x >= arena[0] && _p.x <= arena[2] && _p.y >= arena[1] && _p.y <= arena[3];
};

/// Shield up, cores rise around the arena.
raise_cores = function()
{
    shield = true;
    state = ENEMY_STATE.RECOVER;
    state_timer = 30;
    with (obj_enemy_bullet) instance_destroy();
    cores = [];
    var _cx = (arena[0] + arena[2]) / 2, _cy = (arena[1] + arena[3]) / 2 + 24;
    for (var i = 0; i < KERNEL_CORES; i++)
    {
        var _a = 90 + 360 * i / KERNEL_CORES + 60;
        var _c = instance_create_depth(_cx + lengthdir_x(90, _a), _cy + lengthdir_y(44, _a), 0, obj_kernel_core, { kernel : id });
        array_push(cores, _c);
    }
    obj_game.callout = "SHIELD UP";
    obj_game.callout_sub = "BREAK THE " + string(KERNEL_CORES) + " CORES";
    obj_game.callout_timer = CALLOUT_FRAMES;
    camera_shake(4);
};

/// Next phase: shield down, cores gone, adds cleared.
next_phase = function()
{
    shield = false;
    for (var i = 0; i < array_length(cores); i++) if (instance_exists(cores[i])) instance_destroy(cores[i]);
    cores = [];
    phase = min(3, phase + 1);
    hp = min(hp, seg(phase - 1));
    with (obj_enemy_bullet) instance_destroy();
    with (obj_delete_zone) if (state == "warn") instance_destroy();
    state = ENEMY_STATE.RECOVER;
    state_timer = 60;
    kheat = 0;
    obj_game.callout = (phase == 2) ? "PHASE 2: DELETE" : "PHASE 3: CAPS LOCK";
    obj_game.callout_sub = (phase == 2) ? "IT ERASES THE FLOOR. WATCH THE MARKS." : "IT OVERCLOCKS. OVERHEAT IT.";
    obj_game.callout_timer = CALLOUT_FRAMES;
    camera_shake(5);
};

/// Task Manager: the boss loses one phase. Mid-shield, the cores break; in phase 3 it is a clean kill.
lose_phase = function()
{
    if (state == ENEMY_STATE.DEAD) return;
    if (phase >= 3) { hp = 0; die(); return; }
    hp = seg(phase);
    next_phase();
};

// Damage: none through the shield; it never skips past a segment (the cores come first); phase 3 heats it up.
base_take_damage = take_damage;
take_damage = function(_amount, _kx = 0, _ky = 0, _crit = false)
{
    if (!active || state == ENEMY_STATE.DEAD) return;
    if (shield)
    {
        if (random(1) < 0.25) instance_create_depth(x + irandom_range(-20, 20), y - irandom_range(10, 50), DEPTH_FX, obj_fx,
            { kind : "number", text : "SHIELD", colour : make_colour_rgb(140, 235, 255) });
        return;
    }
    if (crashed > 0) _amount *= 1 + KERNEL_STUN_BONUS;
    if (phase == 3 && crashed <= 0)
    {
        kheat += _amount * KERNEL_HEAT_PER_DMG;
        if (kheat >= 100)
        {
            kheat = 100;
            crashed = KERNEL_STUN_FRAMES;
            stun(KERNEL_STUN_FRAMES);
            with (obj_enemy_bullet) instance_destroy();
            world_callout("KERNEL CRASHED", "boost");
            camera_shake(5);
        }
    }
    var _floor = (phase < 3) ? seg(phase) : 0;
    if (phase < 3) _amount = min(_amount, (hp - _floor) / max(0.01, damage_taken_mult()));    // never past the segment
    base_take_damage(_amount, 0, 0, _crit);
    if (phase < 3 && hp <= _floor && !shield) { hp = _floor; raise_cores(); }
};

// Death: the win screen comes up (even if Shift+Delete erases it).
base_die = die;
die = function()
{
    base_die();
    if (!won)
    {
        won = true;
        for (var i = 0; i < array_length(cores); i++) if (instance_exists(cores[i])) instance_destroy(cores[i]);
        with (obj_rack_add) { hp = 0; die(); }
        with (obj_delete_zone) instance_destroy();
        with (obj_enemy_bullet) instance_destroy();
        repeat (6) instance_create_depth(x + irandom_range(-28, 28), y - irandom_range(10, 50), DEPTH_FX, obj_fx, { kind : "burst", colour : death_colour });
        camera_shake(8);
        instance_create_depth(0, 0, -7900, obj_win);
    }
};

/// The volley it is winding up: the directions shown by the tell, then fired.
volley_dirs = function()
{
    var _n = 0;
    switch (attack)
    {
        case "fan":    return pattern_fan_dirs(aim, 5 + bullet_extra() + (phase == 3 ? 2 : 0), 70);
        case "ring":
            var _o = [];
            _n = 12 + bullet_extra() * 2 + (phase == 3 ? 4 : 0);
            for (var i = 0; i < _n; i++) array_push(_o, spin + i * 360 / _n);
            return _o;
        case "spiral": return [spin, spin + 90, spin + 180, spin + 270];
        case "wall":   return [aim];
    }
    return [];
};
fire_volley = function()
{
    var _sx = x, _sy = y - 24;
    var _sp = (phase == 3) ? 1.3 : 1;
    switch (attack)
    {
        case "fan":    pattern_fan(_sx, _sy, aim, 5 + bullet_extra() + (phase == 3 ? 2 : 0), 70, _sp); break;
        case "ring":   pattern_radial(_sx, _sy, 12 + bullet_extra() * 2 + (phase == 3 ? 4 : 0), spin, _sp); break;
        case "spiral": spiral_left = 40; break;     // fired over the ATTACK state
        case "wall":   pattern_wall(_sx, _sy, aim, 13, 12, irandom_range(2, 8), 3, 0.8 * _sp); break;
    }
};
spiral_left = 0;
