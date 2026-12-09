if (world_paused()) exit;

var _busy = obj_game.debug_typing;    // typing a debug give does not walk or dash

/// Timers
if (invuln > 0) invuln--;
if (space_cd > 0) space_cd--;
if (caffeine_timer > 0) caffeine_timer--;
if (tab_target != noone && (!instance_exists(tab_target) || !tab_target.can_be_hit())) tab_target = noone;
if (mark_target != noone && (!instance_exists(mark_target) || !mark_target.can_be_hit())) mark_target = noone;
if (caps_mode && !board_has_tag("OVERCLOCK_TOGGLE")) caps_mode = false;    // the keycap left the board

/// Shortcuts that run every frame (scr_shortcuts): Undo's history, Alt+Tab, the MOBA strike, and the held triggers
/// (hold 4: Force Quit, hold Backspace: Task Manager).
shortcut_step(id, !_busy);

/// Caps Lock (or Q) toggles Caps Lock mode; Space slams the shockwave. Both need their keycaps.
if (!_busy && (input_pressed(CAPS_KEYCODE) || input_pressed(ord("Q")))) caps_toggle();
if (!_busy && input_pressed(vk_space)) space_slam();
if (dash_cd > 0) dash_cd--;
if (tab_cd > 0) tab_cd--;
if (slow_timer > 0) slow_timer--;

/// Dash charges refill one at a time.
var _dmax = dash_max();
if (dash_charges > _dmax) dash_charges = _dmax;
if (dash_charges < _dmax && dash_cd <= 0)
{
    dash_charges++;
    if (dash_charges < _dmax) dash_cd = dash_cooldown();
}

ring_angle = (ring_angle + ring_speed()) mod 360;
orbital_sync();

/// Heat vents slowly while not typing.
/// Left Alt (IDLE_VENT) makes it faster.
if (carriage.idle_frames > HEAT_IDLE_DELAY) heat_add(-floor_diff(DIFF_PASSIVE_VENT) * (board_has_tag("IDLE_VENT") ? ALT_IDLE_VENT_MULT : 1));

/// Input -> target velocity. Moving always works; each W, A, S, D keycap boosts its own direction.
var _ix = 0, _iy = 0;
if (!_busy)
{
    _ix = input_check(ord("D")) - input_check(ord("A"));
    _iy = input_check(ord("S")) - input_check(ord("W"));
}
var _nkro = shortcut_active("SC_NKEY_ROLLOVER");
var _tx = 0;
var _ty = 0;
if (_ix != 0 || _iy != 0)
{
    var _len = sqrt(_ix * _ix + _iy * _iy);     // normalise diagonals
    var _boost_x = (_ix > 0) ? board_move_boost("KEY_D") : board_move_boost("KEY_A");
    var _boost_y = (_iy > 0) ? board_move_boost("KEY_S") : board_move_boost("KEY_W");
    var _mult = (_nkro ? NKRO_SPEED_MULT : 1) * (overclocked ? OVERCLOCK_SPEED_MULT : 1) * ((slow_timer > 0) ? INK_SLOW_MULT : 1)
              * (caps_mode ? CAPS_SPEED_MULT : 1);
    _tx = _ix / _len * PLAYER_SPEED * _boost_x * _mult;
    _ty = _iy / _len * PLAYER_SPEED * _boost_y * _mult;
}
top_speed = sqrt(_tx * _tx + _ty * _ty);

/// Shift dash (needs a keycap with DASH on the board): brief invulnerability and an afterimage decoy.
/// N-Key Rollover makes it go further and leave the slipstream trail.
if (!_busy && dash_timer <= 0 && dash_charges > 0 && input_pressed(vk_shift) && board_has_tag("DASH"))
{
    var _ddir = (_ix != 0 || _iy != 0) ? point_direction(0, 0, _ix, _iy) : facing;
    dash_dx = lengthdir_x(DASH_SPEED, _ddir);
    dash_dy = lengthdir_y(DASH_SPEED, _ddir);
    dash_timer = round(DASH_FRAMES * (_nkro ? NKRO_DASH_MULT : 1));
    dash_trail = _nkro;
    dash_charges--;
    if (dash_cd <= 0) dash_cd = dash_cooldown();
    invuln = max(invuln, DASH_INVULN_FRAMES);
    instance_create_depth(x, y, depth + 1, obj_decoy, { sprite_index : sprite_index, image_index : image_index });
    sfx_play(snd_dash, 0.5, 1.1);
}

/// Tab lateral dash (needs a keycap with DASH_LATERAL): sideways to the aim, and a target-swap (TARGET_SWAP).
if (!_busy && input_pressed(vk_tab)) tab_dash(_ix, _iy);

if (dash_timer > 0)
{
    dash_timer--;
    hsp = dash_dx;
    vsp = dash_dy;
    if (dash_timer <= 0) { hsp = _tx; vsp = _ty; }
}
else if (_nkro && (_ix != 0 || _iy != 0))
{
    // N-Key Rollover: zero friction. Instant acceleration and no slowdown when changing direction.
    hsp = _tx;
    vsp = _ty;
}
else
{
    /// Accelerate the velocity vector toward the target (friction when there is no input). Minus: faster.
    var _agile = board_has_tag("AGILITY") ? MINUS_ACCEL_MULT : 1;
    var _rate = ((_ix != 0 || _iy != 0) ? PLAYER_ACCEL : PLAYER_FRICTION) * _agile;
    var _dx = _tx - hsp;
    var _dy = _ty - vsp;
    var _gap = sqrt(_dx * _dx + _dy * _dy);
    if (_gap <= _rate)
    {
        hsp = _tx;
        vsp = _ty;
    }
    else
    {
        hsp += _dx / _gap * _rate;
        vsp += _dy / _gap * _rate;
    }
}

/// Kickback's recoil shove rides on top of the movement and decays.
if (abs(push_x) > 0.05 || abs(push_y) > 0.05)
{
    hsp += push_x;
    vsp += push_y;
    push_x *= RECOIL_FRICTION;
    push_y *= RECOIL_FRICTION;
}
else { push_x = 0; push_y = 0; }

/// Dashing: glass in the way shatters, a rolling chair in the way is sent flying.
if (dash_timer > 0)
{
    var _g = instance_place(x + hsp, y + vsp, obj_glass);
    if (_g != noone) prop_smash(_g);
    var _ch = instance_place(x + hsp * 2, y + vsp * 2, obj_prop_chair);
    if (_ch != noone) prop_shove(_ch, point_direction(0, 0, hsp, vsp), CHAIR_DASH_SHOVE);
}

/// Collide on x, then y, so the player slides along walls
if (hsp != 0)
{
    if (place_meeting(x + hsp, y, obj_solid))
    {
        var _sx = sign(hsp);
        while (!place_meeting(x + _sx, y, obj_solid)) x += _sx;               // whole pixels
        repeat (8) if (!place_meeting(x + _sx * 0.125, y, obj_solid)) x += _sx * 0.125;  // close the sub-pixel gap
        hsp = 0;
    }
    else x += hsp;
}

if (vsp != 0)
{
    if (place_meeting(x, y + vsp, obj_solid))
    {
        var _sy = sign(vsp);
        while (!place_meeting(x, y + _sy, obj_solid)) y += _sy;
        repeat (8) if (!place_meeting(x, y + _sy * 0.125, obj_solid)) y += _sy * 0.125;
        vsp = 0;
    }
    else y += vsp;
}

var _moving = (hsp * hsp + vsp * vsp) > PLAYER_RUN_THRESHOLD * PLAYER_RUN_THRESHOLD;

/// N-Key Rollover: a damaging slipstream trail while moving (and behind its dashes).
if (_nkro && _moving && (dash_timer <= 0 || dash_trail))
{
    trail_timer--;
    if (trail_timer <= 0)
    {
        trail_timer = (dash_timer > 0) ? 1 : NKRO_TRAIL_INTERVAL;
        instance_create_depth(x, y - 2, DEPTH_PUDDLE - 1, obj_slipstream);
    }
}

/// Facing: the aim direction while aiming, otherwise the way you move. Four sprite directions.
if (carriage.aiming) facing = carriage.aim_dir;
else if (_moving && dash_timer <= 0) facing = point_direction(0, 0, hsp, vsp);
dir4 = round(facing / 90) mod 4;

/// Animation: run while moving, idle otherwise. Keep the frame when only the direction changes.
var _spr = _moving ? spr_run[dir4] : spr_idle[dir4];
if (_moving != was_moving) image_index = 0;
was_moving   = _moving;
sprite_index = _spr;
image_speed  = _moving ? PLAYER_ANIM_RUN : PLAYER_ANIM_IDLE;

/// Draw order: sort by the feet so furniture overlaps correctly
depth = -y;
