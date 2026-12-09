/// obj_player: the intern. 8-way movement (always available; W, A, S, D keycaps add speed), Heat, Overclock,
/// the Shift and Tab dashes. Faces the aim direction while aiming, otherwise the way it moves.
hsp    = 0;     // current velocity, pixels per frame
vsp    = 0;
facing = 270;   // degrees
dir4   = 3;     // 0 right, 1 up, 2 left, 3 down (LimeZu sheet order)

// Sprites indexed by dir4. Origin is at the feet; every sprite shares the 10 x 6 feet box.
spr_idle = [spr_player_idle_right, spr_player_idle_up, spr_player_idle_left, spr_player_idle_down];
spr_run  = [spr_player_run_right,  spr_player_run_up,  spr_player_run_left,  spr_player_run_down];
mask_index = spr_player_idle_down;  // collision never changes with the animation
sprite_index = spr_player_idle_down;
was_moving = false;
depth = -y;

// Heat
heat = 0;
overclocked = false;
invuln = 0;             // frames of invulnerability left
recent_hits = [];       // the last three enemies hit (chain-lightning Return)

// Dashes
dash_timer = 0;
dash_dx = 0;
dash_dy = 0;
dash_cd = 0;            // Shift dash cooldown (recharges one charge)
dash_charges = 1;       // dashes ready; owning both Shifts gives a second charge (DASH_SECOND_CHARGE)
orbitals = {};          // number-key socket -> its obj_orbital
dash_dodges = 0;        // bullets passed through mid-dash (the tutorial's dash room counts them)

/// Dash charges: 1, or 2 with DASH_SECOND_CHARGE on the board and two keycaps that dash (both Shifts).
dash_max = function()
{
    return (board_has_tag("DASH_SECOND_CHARGE") && board_count_tag("DASH") >= 2) ? 2 : 1;
};

dash_cooldown = function()
{
    return round(DASH_COOLDOWN * (board_has_tag("AGILITY") ? MINUS_DASH_COOLDOWN_MULT : 1));
};

/// The number orbitals share ONE ring: same radius, same turn, evenly spaced at 360 / count, ordered by number.
/// The ring turns here (ring_angle); each orbital eases its own offset toward slot * 360 / count, so when a number
/// is gained or lost the others slide to the new spacing. They never drift apart: only the offsets move.
ring_angle = 0;
ring_speed = function()
{
    return ORBITAL_SPEED * ring_bonus();
};
/// Consecutive numbers: for each extra number in the longest run of consecutive number keys on the board
/// (3, 4, 5 is a run of three: two extra), the whole ring gets +CONSEC_BONUS speed and contact damage.
/// 0 is not part of a run (it has no orbital; it doubles the key below).
consec_extra = function()
{
    var _sockets = board_find_all_tag("ORBITAL");
    // Keyboard order: 1 2 3 4 5 6 7 8 9 0, so 0 follows 9 (slot 10 below).
    var _have = array_create(11, false);
    for (var i = 0; i < array_length(_sockets); i++)
    {
        var _n = real(board_keycap(_sockets[i]).label);
        if (_n >= 1 && _n <= 9) _have[_n] = true;
    }
    if (board_owns("KEY_0")) _have[10] = true;     // Zero is not an orbital, but it sits after 9 on the row
    var _best = 0, _run = 0;
    for (var n = 1; n <= 10; n++)
    {
        _run = _have[n] ? _run + 1 : 0;
        _best = max(_best, _run);
    }
    return max(0, _best - 1);
};
ring_bonus = function()
{
    return 1 + CONSEC_BONUS * consec_extra();
};

/// One obj_orbital per ORBITAL keycap on the board, slotted in number order. Called every Step.
orbital_sync = function()
{
    var _sockets = board_find_all_tag("ORBITAL");
    array_sort(_sockets, function(_a, _b) { return real(board_keycap(_a).label) - real(board_keycap(_b).label); });
    var _n = array_length(_sockets);
    var _keep = {};
    for (var i = 0; i < _n; i++)
    {
        var _k = string(_sockets[i]);
        var _o = orbitals[$ _k];
        var _target = i * 360 / _n;
        if (_o == undefined || !instance_exists(_o))
        {
            _o = instance_create_depth(x, y, depth, obj_orbital, { owner : id, socket : _sockets[i], offset : _target });
        }
        _o.target_offset = _target;
        _keep[$ _k] = _o;
    }
    orbitals = _keep;   // orbitals whose key left the board destroy themselves
};
tab_cd = 0;             // Tab lateral dash cooldown
dash_trail = false;     // this dash leaves the N-Key Rollover trail
trail_timer = 0;

/// Add (or, with a negative amount, vent) Heat. Crossing 100 turns Overclock on; venting below 100 ends it.
/// Caps Lock mode makes Heat build up faster.
heat_add = function(_amount)
{
    if (_amount > 0 && caps_mode) _amount *= CAPS_HEAT_MULT;
    heat = clamp(heat + _amount, 0, HEAT_CAP);
    overclocked = (heat >= HEAT_OVERCLOCK);
};

/// Hit radius around the feet (Minus tightens it).
hurt_radius = function()
{
    return PLAYER_HURT_RADIUS * (board_has_tag("SMALL_HITBOX") ? MINUS_HURT_MULT : 1);
};

/// True while N-Key Rollover phasing applies: moving at full speed passes through enemy bodies.
phasing = function()
{
    if (!shortcut_active("SC_NKEY_ROLLOVER") || dash_timer > 0) return false;
    var _sp = sqrt(hsp * hsp + vsp * vsp);
    return _sp >= top_speed * 0.95 && top_speed > 0;
};
top_speed = 0;          // the speed being held this frame (for phasing)
slow_timer = 0;         // > 0 while standing in Jamming Printer ink

/// An enemy attack connected. _contact: it was a body hit (N-Key Rollover phasing can ignore it).
/// Below 100 Heat a hit costs Heat; while Overclocked it is a crash.
take_hit = function(_contact)
{
    if (dash_timer > 0) { dash_dodges++; return false; }   // dashed through it (the tutorial counts these)
    if (invuln > 0) return false;
    if (_contact && phasing()) return false;
    if (overclocked)
    {
        // A crash, unless Esc's Emergency Abort (first) or Ctrl+Z's Undo (second) saves you.
        if (emergency_abort()) return true;
        if (shortcut_on_lethal(id)) return true;
        if (!instance_exists(obj_crash)) instance_create_depth(0, 0, -9000, obj_crash);
        return true;
    }
    var _heat = floor_diff(DIFF_HEAT_PER_HIT) * (caps_mode ? CAPS_HIT_HEAT_MULT : 1);   // Caps Lock: incoming risk
    // Ctrl+S: the first time a hit would tip you into Overclock this floor, Heat loads back to the save.
    if (shortcut_on_tip(id, heat + _heat))
    {
        invuln = HIT_INVULN_FRAMES;
        camera_shake(2);
        return true;
    }
    heat = clamp(heat + _heat, 0, HEAT_CAP);    // the risk multiplier above is the whole cost (not heat_add's)
    overclocked = (heat >= HEAT_OVERCLOCK);
    invuln = HIT_INVULN_FRAMES;
    camera_shake(3);
    sfx_play(snd_hurt, 0.8);
    instance_create_depth(x, y - 20, DEPTH_FX, obj_fx, { kind : "number", text : "+" + string(_heat) + " HEAT", colour : make_colour_rgb(255, 150, 60) });
    return true;
};

// ------------------------------------------------------------------ abilities
caps_mode = false;      // Caps Lock (OVERCLOCK_TOGGLE): output, speed and fire rate up; Heat build-up and hit Heat up
caffeine_timer = 0;     // Ctrl+X caffeine pickup: a short fire-rate boost
space_cd = 0;           // Space slam cooldown
push_x = 0;             // Kickback's recoil shove (decays)
push_y = 0;
tab_target = noone;     // Tab target-swap: the highlighted machine
mark_target = noone;    // Ctrl+F: the marked machine

/// Esc (passive): a hit would crash you. Once per floor: time freezes, all Heat vents in a nova, brief
/// invulnerability. Returns true if it fired.
emergency_abort = function()
{
    if (!board_has_tag("ABORT_NOVA") || !instance_exists(obj_game)) return false;
    if (floor_uses("ABORT_NOVA") >= 1) return false;
    floor_use("ABORT_NOVA");
    var _vent = heat;
    heat = 0;
    overclocked = false;
    invuln = ABORT_INVULN_FRAMES;
    obj_game.world_freeze = ABORT_FREEZE_FRAMES;     // time stands still (obj_game Begin Step), then the nova
    with (obj_enemy_bullet) instance_destroy();
    instance_create_depth(x, y - SHOT_ORIGIN_LIFT * 0.5, DEPTH_FX, obj_shockwave, { follow : id, radius_max : ABORT_NOVA_RADIUS, damage : ABORT_NOVA_DAMAGE });
    instance_create_depth(x, y - 20, DEPTH_FX, obj_fx, { kind : "number", text : "EMERGENCY ABORT -" + string(floor(_vent)) + " HEAT", colour : make_colour_rgb(140, 235, 255) });
    camera_shake(4);
    world_callout("ABORT", "effect");
    var _sock = board_find_tag("ABORT_NOVA");
    capacitor_activate(_sock, true);     // Esc's home is a capacitor corner: an auto-trigger counts as an activation
    return true;
};

/// Caps Lock or Q: toggle Caps Lock mode (needs the keycap on the board).
caps_toggle = function()
{
    if (!board_has_tag("OVERCLOCK_TOGGLE")) return false;
    caps_mode = !caps_mode;
    world_callout(caps_mode ? "CAPS LOCK ON" : "CAPS LOCK OFF", "caps");
    sfx_play(snd_dash, 0.4, caps_mode ? 1.6 : 0.8);
    return true;
};

/// Space (rail): slam a room-wide shockwave that clears enemy projectiles (cooldown).
space_slam = function()
{
    if (space_cd > 0 || !board_has_tag("SHOCKWAVE_ACTIVE")) return false;
    space_cd = SPACE_COOLDOWN;
    var _n = instance_number(obj_enemy_bullet);
    with (obj_enemy_bullet) { instance_create_depth(x, y, DEPTH_FX, obj_fx, { kind : "ring", radius : 4, colour : c_white }); instance_destroy(); }
    var _px = x, _py = y;
    with (obj_enemy_parent)
    {
        if (!can_be_hit() || !on_screen(x, y)) continue;
        var _a = point_direction(_px, _py, x, y);
        combat_damage_enemy(id, SPACE_SLAM_DAMAGE, lengthdir_x(SPACE_SLAM_KNOCK, _a), lengthdir_y(SPACE_SLAM_KNOCK, _a), false);
    }
    instance_create_depth(x, y - SHOT_ORIGIN_LIFT * 0.5, DEPTH_FX, obj_shockwave, { follow : id, radius_max : 220, damage : 0 });
    camera_shake(3);
    world_callout("SPACE: CLEARED " + string(_n), "effect");
    capacitor_activate(board_find_tag("SHOCKWAVE_ACTIVE"), true);
    return true;
};

/// Tab target-swap: the marker moves to the next machine on screen, nearest first.
target_swap = function()
{
    var _list = [];
    var _px = x, _py = y;
    with (obj_enemy_parent) if (can_be_hit() && on_screen(x, y) && point_distance(_px, _py, x, y) <= TAB_TARGET_RANGE) array_push(_list, id);
    if (array_length(_list) == 0) { tab_target = noone; return noone; }
    array_sort(_list, function(_a, _b) { return point_distance(obj_player.x, obj_player.y, _a.x, _a.y) - point_distance(obj_player.x, obj_player.y, _b.x, _b.y); });
    var _at = array_get_index(_list, tab_target);
    tab_target = _list[(_at + 1) mod array_length(_list)];
    return tab_target;
};

/// Tab (DASH_LATERAL): a sideways dash relative to the aim, toward the side you are moving (left by default),
/// and a target-swap. _ix, _iy: the movement input. Returns true if it dashed.
tab_dash = function(_ix, _iy)
{
    if (dash_timer > 0 || tab_cd > 0 || !board_has_tag("DASH_LATERAL")) return false;
    var _side = 90;
    if (_ix != 0 || _iy != 0)
    {
        var _rel = angle_difference(point_direction(0, 0, _ix, _iy), facing);
        if (_rel < 0) _side = -90;
    }
    var _ldir = facing + _side;
    dash_dx = lengthdir_x(TAB_DASH_SPEED, _ldir);
    dash_dy = lengthdir_y(TAB_DASH_SPEED, _ldir);
    dash_timer = TAB_DASH_FRAMES;
    dash_trail = shortcut_active("SC_NKEY_ROLLOVER");
    tab_cd = TAB_DASH_COOLDOWN;
    invuln = max(invuln, TAB_DASH_FRAMES);
    sfx_play(snd_dash, 0.5, 1.3);
    if (board_has_tag("TARGET_SWAP")) target_swap();
    return true;
};

// The typing carriage belongs to the player, and obj_keystroke shows what it types.
carriage = instance_create_depth(x, y, 0, obj_carriage, { owner : id });
if (!instance_exists(obj_keystroke)) instance_create_depth(0, 0, -7000, obj_keystroke);
