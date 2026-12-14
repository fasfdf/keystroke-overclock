// scr_shortcuts: key combinations. A shortcut is active when all its keys are on the board.
// This is the only place key-pair special cases live. One row per shortcut: keys, name, trigger and description.
// In "keys", an inner array means any one of those keycaps: either Ctrl, either Alt (AltGr included), either Shift.

enum SHORTCUT_STATUS
{
    NOT_BUILT,
    PARTIAL,    // some of the plan's effect works; the rest is waiting on a design answer or a later item
    BUILT,
}

function shortcut_list()
{
    // trigger: how it is set off, for the board menu and the card. "passive" = always on while active.
    static list = [
        { id : "SC_UNDO", combo : "Ctrl + Z", name : "Undo Mistake", keys : [["KEY_LCTRL", "KEY_RCTRL"], "KEY_Z"], status : SHORTCUT_STATUS.BUILT,
          trigger : "AUTO: ON A LETHAL HIT, ONCE PER FLOOR (TWICE WITH BOTH CTRLS)",
          desc : "Rewinds your position, Heat and cooldowns by about three to four seconds. Auto-triggers on a lethal hit once per floor." },
        { id : "SC_COPY_PASTE", combo : "Ctrl + C, Ctrl + V", name : "Copy / Paste Burst", keys : [["KEY_LCTRL", "KEY_RCTRL"], "KEY_C", "KEY_V"], status : SHORTCUT_STATUS.BUILT,
          trigger : "AUTO: EVERY 10TH SHOT (5TH WITH BOTH CTRLS)",
          desc : "Copies every tenth shot and pastes a five-projectile cluster on the next attack." },
        { id : "SC_CUT", combo : "Ctrl + X", name : "Cut and Salvage", keys : [["KEY_LCTRL", "KEY_RCTRL"], "KEY_X"], status : SHORTCUT_STATUS.BUILT,
          trigger : "PASSIVE: CLOSE HITS AND X-ACTO",
          desc : "Close-range or cutting hits slice chunks off enemy health and drop temporary health or caffeine pickups." },
        { id : "SC_FIND_REPLACE", combo : "Ctrl + F", name : "Find and Replace", keys : [["KEY_LCTRL", "KEY_RCTRL"], "KEY_F"], status : SHORTCUT_STATUS.BUILT,
          trigger : "PASSIVE: EVERY HIT MARKS",
          desc : "Marks an enemy on hit; later shots curve sharply toward the marked target." },
        { id : "SC_SELECT_ALL", combo : "Ctrl + A", name : "Select All", keys : [["KEY_LCTRL", "KEY_RCTRL"], "KEY_A"], status : SHORTCUT_STATUS.BUILT,
          trigger : "PASSIVE: EVERY SHOT",
          desc : "Multiplies projectile size and area radius by 2.5." },
        { id : "SC_SAVE", combo : "Ctrl + S", name : "Save", keys : [["KEY_LCTRL", "KEY_RCTRL"], "KEY_S"], status : SHORTCUT_STATUS.BUILT,
          trigger : "AUTO: SAVES ON EVERY RETURN, LOADS ONCE PER FLOOR (TWICE WITH BOTH CTRLS)",
          desc : "Each Carriage Return saves your Heat level. Once per floor, the first time you would tip into Overclock by being hit, Heat snaps back to the saved level instead." },
        { id : "SC_PRINT", combo : "Ctrl + P", name : "Print", keys : [["KEY_LCTRL", "KEY_RCTRL"], "KEY_P"], status : SHORTCUT_STATUS.BUILT,
          trigger : "AUTO: EVERY RETURN (TWICE WITH BOTH CTRLS)",
          desc : "Each Carriage Return prints paper copies of the last shot fired." },
        { id : "SC_ALT_TAB", combo : "Alt + Tab", name : "Window Switch", keys : [["KEY_LALT", "KEY_RALT"], "KEY_TAB"], status : SHORTCUT_STATUS.BUILT,
          trigger : "AUTO: CHANGE AIM OR STOP FIRING",
          desc : "Speeds up cooldowns and Heat venting while you switch actions or pause fire." },
        { id : "SC_FORCE_QUIT", combo : "Alt + F4", name : "Force Quit", keys : [["KEY_LALT", "KEY_RALT"], "KEY_FN", "KEY_4"], status : SHORTCUT_STATUS.BUILT,
          trigger : "PRESS: HOLD THE 4 KEY FOR HALF A SECOND (ONCE PER FLOOR)",
          desc : "Deletes non-boss enemies in the room at a heavy Heat recoil cost (\"Unsaved Progress\"). Once per floor. F4 is reached through Fn + 4. To trigger it, hold the 4 key for half a second." },
        { id : "SC_PERMANENT_ERASURE", combo : "Shift + Delete", name : "Permanent Erasure", keys : [["KEY_LSHIFT", "KEY_RSHIFT"], "KEY_FN", "KEY_BACKSPACE"], status : SHORTCUT_STATUS.BUILT,
          trigger : "PASSIVE: EVERY KILL",
          desc : "Slain enemies skip their death hazards and grant a small permanent damage boost for the run. Delete is reached through Fn + Backspace." },
        { id : "SC_STEERING", combo : "Arrow keys (Fn + W, A, S, D)", name : "Steering", keys : ["KEY_FN", ["KEY_W", "KEY_A", "KEY_S", "KEY_D"]], status : SHORTCUT_STATUS.BUILT,
          trigger : "PASSIVE: SHOTS BEND",
          desc : "With Fn on the rail, each of W, A, S and D you own also counts as its arrow key: shots steer toward enemies in that arrow's screen quadrant, and all four give 360 degree homing. This is passive. Aiming is always done with the physical arrow keys." },
        { id : "SC_MOBA_ULT", combo : "Q + W + E + R", name : "MOBA Ult", keys : ["KEY_Q", "KEY_W", "KEY_E", "KEY_R"], status : SHORTCUT_STATUS.BUILT,
          trigger : "AUTO: EVERY 8 SECONDS",
          desc : "Collecting the top-left cluster grants a periodic heavy orbital strike." },
        { id : "SC_NKEY_ROLLOVER", combo : "W + A + S + D", name : "N-Key Rollover", keys : ["KEY_W", "KEY_A", "KEY_S", "KEY_D"], status : SHORTCUT_STATUS.BUILT,
          trigger : "PASSIVE: MOVEMENT",
          desc : "Owning all four unlocks it. Zero-friction movement: instant acceleration and no slowdown when changing direction (not ice; you still stop when you let go). Phasing: you pass through enemy bodies without taking contact damage while moving at full speed (bullets and walls still stop you). Dash traits: the Shift dash goes further and leaves the trail. A damaging slipstream trail follows you." },
        { id : "SC_X_FACTOR", combo : "\\ + /", name : "X-Factor", keys : ["KEY_BACKSLASH", "KEY_SLASH"], status : SHORTCUT_STATUS.BUILT,
          trigger : "AUTO: TYPING \\ OR /",
          desc : "Both lasers fire together as a cross." },
        { id : "SC_TASK_MANAGER", combo : "Ctrl + Alt + Delete", name : "Task Manager", keys : [["KEY_LCTRL", "KEY_RCTRL"], ["KEY_LALT", "KEY_RALT"], "KEY_FN", "KEY_BACKSPACE"], status : SHORTCUT_STATUS.BUILT,
          trigger : "PRESS: HOLD BACKSPACE FOR ONE SECOND (ONCE PER RUN)",
          desc : "Once per run: end every process. Clears the screen, and the boss loses a phase. Delete is reached through Fn + Backspace. To trigger it, hold Backspace for one second." },
    ];
    return list;
}

function shortcut_get(_id)
{
    var _list = shortcut_list();
    for (var i = 0; i < array_length(_list); i++) if (_list[i].id == _id) return _list[i];
    return undefined;
}

/// The keys of a shortcut that are missing from the board, as labels ("CTRL", "Z", "W/A/S/D"). An inner array
/// counts as one key (any of them will do).
function shortcut_missing(_id)
{
    var _keys = shortcut_get(_id).keys;
    var _out = [];
    for (var i = 0; i < array_length(_keys); i++)
    {
        var _k = _keys[i];
        if (is_array(_k))
        {
            var _any = false;
            var _lab = "";
            for (var j = 0; j < array_length(_k); j++)
            {
                if (board_owns(_k[j])) { _any = true; break; }
                var _l = keycap_get(_k[j]).label;
                if (string_pos(_l, _lab) == 0) _lab += ((_lab == "") ? "" : "/") + _l;
            }
            if (!_any) array_push(_out, _lab);
        }
        else if (!board_owns(_k)) array_push(_out, keycap_get(_k).label);
    }
    return _out;
}

/// True when every key of the shortcut is on the board.
function shortcut_active(_id)
{
    return array_length(shortcut_missing(_id)) == 0;
}

/// Owning both Ctrl keys makes Ctrl shortcuts trigger twice as often.
function shortcut_ctrl_double()
{
    return board_owns("KEY_LCTRL") && board_owns("KEY_RCTRL");
}

/// The board sockets that form a shortcut (only the keys that are on the board), for the board menu's links.
function shortcut_sockets(_id)
{
    var _keys = shortcut_get(_id).keys;
    var _out = [];
    for (var i = 0; i < array_length(_keys); i++)
    {
        var _k = is_array(_keys[i]) ? _keys[i] : [_keys[i]];
        for (var j = 0; j < array_length(_k); j++)
        {
            var _s = board_find_key(_k[j]);
            if (_s >= 0) array_push(_out, _s);
        }
    }
    return _out;
}

// ------------------------------------------------------------------ run state
// Everything the shortcuts remember lives in obj_game.run.sc (made by shortcut_state), so a new run starts clean.

function shortcut_state()
{
    if (!instance_exists(obj_game) || room == rm_menu) return undefined;
    var _r = obj_game.run;
    if (!variable_struct_exists(_r, "sc") || !is_struct(_r.sc))
    {
        _r.sc = {
            seen        : {},      // shortcut id -> true once its card has been shown this run
            announce_t  : {},      // shortcut id -> frames until it may call out again
            floor_uses  : {},      // shortcut id -> uses this floor (Undo, Save, and Esc's abort shares the table)
            run_uses    : {},      // Task Manager
            shot_count  : 0,       // Ctrl+C
            copied      : undefined,
            erasure     : 0,       // Shift+Delete's permanent damage bonus
            saved_heat  : -1,      // Ctrl+S
            history     : [],      // Ctrl+Z: [{ x, y, heat, dash_cd, dash_charges, tab_cd, space_cd }] newest last
            alt_tab_t   : 0,       // Alt+Tab: frames of the speed-up left
            last_aim    : -1,
            was_aiming  : false,
            moba_t      : MOBA_PERIOD,
        };
    }
    else
    {
        if (!variable_struct_exists(_r.sc, "seen") || !is_struct(_r.sc.seen)) _r.sc.seen = {};
        if (!variable_struct_exists(_r.sc, "announce_t") || !is_struct(_r.sc.announce_t)) _r.sc.announce_t = {};
        if (!variable_struct_exists(_r.sc, "floor_uses") || !is_struct(_r.sc.floor_uses)) _r.sc.floor_uses = {};
        if (!variable_struct_exists(_r.sc, "run_uses") || !is_struct(_r.sc.run_uses)) _r.sc.run_uses = {};
        if (!variable_struct_exists(_r.sc, "shot_count")) _r.sc.shot_count = 0;
        if (!variable_struct_exists(_r.sc, "copied")) _r.sc.copied = undefined;
        if (!variable_struct_exists(_r.sc, "erasure")) _r.sc.erasure = 0;
        if (!variable_struct_exists(_r.sc, "saved_heat")) _r.sc.saved_heat = -1;
        if (!variable_struct_exists(_r.sc, "history") || !is_array(_r.sc.history)) _r.sc.history = [];
        if (!variable_struct_exists(_r.sc, "alt_tab_t")) _r.sc.alt_tab_t = 0;
        if (!variable_struct_exists(_r.sc, "last_aim")) _r.sc.last_aim = -1;
        if (!variable_struct_exists(_r.sc, "was_aiming")) _r.sc.was_aiming = false;
        if (!variable_struct_exists(_r.sc, "moba_t")) _r.sc.moba_t = MOBA_PERIOD;
    }
    return _r.sc;
}

/// Uses this floor of a limited ability. Esc's Emergency Abort keeps its count here too.
function floor_uses(_id)
{
    var _st = shortcut_state();
    return _st.floor_uses[$ _id] ?? 0;
}
function floor_use(_id)
{
    var _st = shortcut_state();
    _st.floor_uses[$ _id] = floor_uses(_id) + 1;
}

/// Once-per-floor Ctrl shortcuts become twice per floor with both Ctrls.
function shortcut_floor_limit()
{
    return shortcut_ctrl_double() ? 2 : 1;
}

/// Shortcut in-play callout: a word beside the player, at most once per second per shortcut.
function shortcut_announce(_id, _word = "")
{
    var _st = shortcut_state();
    if (_st == undefined) return;
    if ((_st.announce_t[$ _id] ?? 0) > 0) return;
    _st.announce_t[$ _id] = 60;
    var _sc = shortcut_get(_id);
    if (_word == "") _word = string_upper(_sc.name);
    world_callout(_word, "shortcut");
    // A shortcut whose modifier sits in a capacitor socket charges it (capacitors count activations).
    var _mods = _sc.keys[0];
    if (is_array(_mods)) for (var i = 0; i < array_length(_mods); i++)
    {
        var _sock = board_find_key(_mods[i]);
        if (_sock >= 0) { capacitor_activate(_sock, true); break; }
    }
    _st.last_trigger = _id;
}

/// A word beside the player (obj_keystroke shows it).
function world_callout(_word, _cat)
{
    if (!instance_exists(obj_keystroke) || !instance_exists(obj_player)) return;
    var _dir = obj_player.carriage.aim_dir;
    with (obj_keystroke) add_callout(_word, _cat, _dir);
}

// ------------------------------------------------------------------ hooks (the rest of the game calls these)

/// Tags the active shortcuts add to every player shot (pipeline_fire).
function shortcut_shot_tags(_tags)
{
    var _out = [];
    if (!instance_exists(obj_game)) return _out;
    if (shortcut_active("SC_SELECT_ALL")) array_push(_out, "SELECT_ALL");
    if (shortcut_active("SC_FIND_REPLACE")) { array_push(_out, "MARK_ON_HIT"); array_push(_out, "CURVE_TO_MARK"); }
    if (shortcut_active("SC_STEERING")) array_push(_out, "STEER");
    if (shortcut_active("SC_CUT")) array_push(_out, "CUT_SALVAGE");
    if (array_contains(_tags, "BEAM_DIAGONAL") && shortcut_active("SC_X_FACTOR")) array_push(_out, "X_FACTOR");
    return _out;
}

/// Damage multiplier on every player shot: Shift+Delete's permanent bonus.
function shortcut_damage_mult()
{
    var _st = shortcut_state();
    return (_st == undefined) ? 1 : 1 + _st.erasure;
}

/// After the player fires (pipeline_fire): Ctrl+C counts shots and copies; Ctrl+V pastes on the next attack.
function shortcut_after_fire(_shot, _owner, _mods)
{
    if (!instance_exists(obj_player) || _owner != obj_player.id) return;
    if (_mods[$ "no_copy"] == true) return;
    if (!shortcut_active("SC_COPY_PASTE")) return;
    var _st = shortcut_state();
    if (_st.copied != undefined)
    {
        // Ctrl+V: a five-projectile cluster of the copied shot, on this attack.
        var _c = _st.copied;
        _st.copied = undefined;
        for (var i = 0; i < PASTE_COUNT; i++)
        {
            var _a = _shot.aim + (i - (PASTE_COUNT - 1) / 2) * PASTE_SPREAD / (PASTE_COUNT - 1) * 2;
            pipeline_fire(keycap_get(_c.key), _c.mult, _shot.x, _shot.y, _a, _owner, { no_copy : true });
        }
        shortcut_announce("SC_COPY_PASTE", "CTRL+V: PASTE");
        return;
    }
    _st.shot_count++;
    var _every = COPY_EVERY / (shortcut_ctrl_double() ? 2 : 1);
    if (_st.shot_count >= _every)
    {
        _st.shot_count = 0;
        _st.copied = { key : _shot.key, mult : _shot.damage / SHOT_DAMAGE / max(0.01, keycap_get(_shot.key).stats.damage) };
        _st.announce_t[$ "SC_COPY_PASTE"] = 0;
        shortcut_announce("SC_COPY_PASTE", "CTRL+C: COPIED");
        _st.announce_t[$ "SC_COPY_PASTE"] = 0;
    }
}

/// Ctrl+F: this enemy is now the marked target (one mark at a time).
function shortcut_mark(_target)
{
    if (!instance_exists(obj_player)) return;
    var _old = obj_player.mark_target;
    if (_old != _target)
    {
        if (_old != noone && instance_exists(_old)) variable_struct_remove(_old.status, "mark");
        obj_player.mark_target = _target;
        shortcut_announce("SC_FIND_REPLACE", "CTRL+F: MARKED");
    }
    _target.status_add("mark", MARK_FRAMES);
}

/// Steering: the arrow directions W, A, S and D stand for (Fn on the rail), as screen angles.
function shortcut_steer_dirs()
{
    var _out = [];
    if (!shortcut_active("SC_STEERING")) return _out;
    if (board_owns("KEY_D")) array_push(_out, 0);
    if (board_owns("KEY_W")) array_push(_out, 90);
    if (board_owns("KEY_A")) array_push(_out, 180);
    if (board_owns("KEY_S")) array_push(_out, 270);
    return _out;
}

/// Ctrl+X: slice a chunk off and maybe drop a coolant or caffeine pickup.
function shortcut_cut(_target)
{
    if (!instance_exists(_target) || !_target.can_be_hit()) return;
    var _tx = _target.x, _ty = _target.y;
    combat_damage_enemy(_target, _target.hp_max * CUT_CHUNK, 0, 0, false);
    instance_create_depth(_tx, _ty - 10, DEPTH_FX, obj_fx, { kind : "number", text : "CUT", colour : make_colour_rgb(255, 200, 120) });
    if (random(1) < CUT_DROP_CHANCE) instance_create_depth(_tx, _ty, -_ty, obj_pickup_buff, { kind : choose("coolant", "caffeine") });
    shortcut_announce("SC_CUT", "CTRL+X: CUT");
}

/// An enemy was destroyed. Shift+Delete: no death hazard (returns true: skip its on_die) and a permanent bonus.
function shortcut_on_kill(_enemy)
{
    if (!instance_exists(obj_game) || !shortcut_active("SC_PERMANENT_ERASURE")) return false;
    var _st = shortcut_state();
    _st.erasure = min(ERASURE_MAX, _st.erasure + ERASURE_BONUS);
    shortcut_announce("SC_PERMANENT_ERASURE", "SHIFT+DEL: ERASED");
    return true;
}

/// A Carriage Return fired (obj_carriage). Held shots release; Ctrl+S saves Heat; Ctrl+P prints.
function shortcut_on_return(_carriage)
{
    var _pl = _carriage.owner;
    pipeline_on_return(_pl);
    if (!instance_exists(obj_game)) return;
    var _st = shortcut_state();
    if (shortcut_active("SC_SAVE"))
    {
        _st.saved_heat = _pl.heat;
        shortcut_announce("SC_SAVE", "CTRL+S: SAVED " + string(floor(_pl.heat)));
    }
    if (shortcut_active("SC_PRINT") && instance_exists(_carriage.last_shot) && _carriage.last_shot.shot != undefined)
    {
        var _ls = _carriage.last_shot.shot;
        var _times = PRINT_COPIES * (shortcut_ctrl_double() ? 2 : 1);
        var _o = _carriage.shot_origin();
        for (var i = 0; i < _times; i++)
        {
            var _a = _carriage.aim_dir + (i - (_times - 1) / 2) * PRINT_SPREAD;
            var _k = keycap_get(_ls.key);
            if (_k != undefined) pipeline_fire(_k, _ls.damage / SHOT_DAMAGE / max(0.01, _k.stats.damage), _o[0], _o[1], _a, _pl, { no_copy : true, halo : c_white });
        }
        shortcut_announce("SC_PRINT", "CTRL+P: PRINTED");
    }
}

/// A hit would crash you (Overclocked). Esc's Emergency Abort goes first (obj_player), then Ctrl+Z here.
/// Returns true if the crash was undone.
function shortcut_on_lethal(_pl)
{
    if (!instance_exists(obj_game) || !shortcut_active("SC_UNDO")) return false;
    if (floor_uses("SC_UNDO") >= shortcut_floor_limit()) return false;
    var _st = shortcut_state();
    if (array_length(_st.history) == 0) return false;
    floor_use("SC_UNDO");
    var _h = _st.history[0];      // the oldest snapshot: about UNDO_FRAMES ago
    with (_pl)
    {
        instance_create_depth(x, y, depth + 1, obj_decoy, { sprite_index : sprite_index, image_index : image_index });
        x = _h.x; y = _h.y;
        heat = _h.heat; heat_add(0);
        dash_cd = _h.dash_cd; dash_charges = _h.dash_charges; tab_cd = _h.tab_cd; space_cd = _h.space_cd;
        invuln = UNDO_INVULN_FRAMES;
        hsp = 0; vsp = 0; dash_timer = 0;
    }
    _st.history = [];
    instance_create_depth(_pl.x, _pl.y - 10, DEPTH_FX, obj_fx, { kind : "ring", radius : 24, colour : make_colour_rgb(140, 235, 255) });
    _st.announce_t[$ "SC_UNDO"] = 0;
    shortcut_announce("SC_UNDO", "CTRL+Z: UNDO");
    return true;
}

/// A hit is about to add Heat. Ctrl+S: the first time it would tip you into Overclock this floor, Heat snaps
/// back to the saved level instead. Returns true if it did.
function shortcut_on_tip(_pl, _new_heat)
{
    if (!instance_exists(obj_game) || !shortcut_active("SC_SAVE")) return false;
    if (_pl.heat >= HEAT_OVERCLOCK || _new_heat < HEAT_OVERCLOCK) return false;
    var _st = shortcut_state();
    if (_st.saved_heat < 0 || floor_uses("SC_SAVE") >= shortcut_floor_limit()) return false;
    floor_use("SC_SAVE");
    _pl.heat = _st.saved_heat;
    _pl.heat_add(0);
    _st.announce_t[$ "SC_SAVE"] = 0;
    shortcut_announce("SC_SAVE", "CTRL+S: LOADED " + string(floor(_st.saved_heat)));
    return true;
}

/// Every frame the player is live (obj_player Step): Undo's history, Alt+Tab, the MOBA strike, the pressed
/// shortcuts (Alt+4, Ctrl+Alt+Backspace). _input: keys may be read this frame.
function shortcut_step(_pl, _input)
{
    var _st = shortcut_state();
    if (_st == undefined) return;
    if (!variable_struct_exists(_st, "announce_t") || !is_struct(_st.announce_t)) _st.announce_t = {};
    var _names = variable_struct_get_names(_st.announce_t);
    for (var i = 0; i < array_length(_names); i++) if (_st.announce_t[$ _names[i]] > 0) _st.announce_t[$ _names[i]]--;

    // Ctrl+Z: remember where you were (one snapshot every 6 frames, about UNDO_FRAMES of them).
    if (shortcut_active("SC_UNDO"))
    {
        _st.undo_tick = (_st[$ "undo_tick"] ?? 0) + 1;
        if (_st.undo_tick mod 6 == 0)
        {
            array_push(_st.history, { x : _pl.x, y : _pl.y, heat : _pl.heat, dash_cd : _pl.dash_cd, dash_charges : _pl.dash_charges,
                                      tab_cd : _pl.tab_cd, space_cd : _pl.space_cd });
            if (array_length(_st.history) > UNDO_FRAMES / 6) array_delete(_st.history, 0, 1);
        }
    }
    else _st.history = [];

    // Alt+Tab: changing aim, or letting go of fire, opens a short window of faster cooldowns and venting.
    var _c = _pl.carriage;
    if (shortcut_active("SC_ALT_TAB"))
    {
        var _switched = (_c.aiming && _st.last_aim >= 0 && _c.aim_dir != _st.last_aim) || (_st.was_aiming && !_c.aiming);
        if (_switched) { _st.alt_tab_t = ALT_TAB_WINDOW; shortcut_announce("SC_ALT_TAB", "ALT+TAB"); }
        if (_st.alt_tab_t > 0)
        {
            _st.alt_tab_t--;
            repeat (ALT_TAB_MULT - 1)
            {
                if (_pl.dash_cd > 0) _pl.dash_cd--;
                if (_pl.tab_cd > 0) _pl.tab_cd--;
                if (_pl.space_cd > 0) _pl.space_cd--;
            }
            if (!_c.aiming) _pl.heat_add(-floor_diff(DIFF_PASSIVE_VENT) * (ALT_TAB_MULT - 1));
        }
    }
    _st.last_aim = _c.aiming ? _c.aim_dir : _st.last_aim;
    _st.was_aiming = _c.aiming;

    // Q + W + E + R: a telegraphed heavy strike on the nearest machine every MOBA_PERIOD frames.
    if (shortcut_active("SC_MOBA_ULT"))
    {
        _st.moba_t--;
        if (_st.moba_t <= 0)
        {
            var _t = instance_nearest(_pl.x, _pl.y, obj_enemy_parent);
            if (_t != noone && _t.can_be_hit() && on_screen(_t.x, _t.y))
            {
                _st.moba_t = MOBA_PERIOD;
                instance_create_depth(_t.x, _t.y, DEPTH_FX, obj_orbital_strike, { target : _t });
                shortcut_announce("SC_MOBA_ULT", "ULT READY");
            }
            else _st.moba_t = 30;
        }
    }

    // Held triggers (never a real modifier combination). Hold the 4 key for half a second:
    // Force Quit. Hold Backspace for one second: Task Manager. A ring fills around you while you hold.
    var _fq_ok = shortcut_active("SC_FORCE_QUIT") && floor_uses("SC_FORCE_QUIT") < 1;
    var _tm_ok = shortcut_active("SC_TASK_MANAGER") && (_st.run_uses[$ "SC_TASK_MANAGER"] ?? 0) < 1;
    shortcut_hold_step(_st, "hold_fq", _input && _fq_ok && input_check(ord("4")), FORCE_QUIT_HOLD, function(_p) { shortcut_force_quit(_p); }, _pl);
    shortcut_hold_step(_st, "hold_tm", _input && _tm_ok && input_check(vk_backspace), TASK_MANAGER_HOLD, function(_p) { shortcut_task_manager(_p); }, _pl);
}

/// One held trigger: _st[$ _name] counts frames held (it fires once at _need, then waits for the key to be let go).
function shortcut_hold_step(_st, _name, _held, _need, _fire, _pl)
{
    var _t = _st[$ _name] ?? 0;
    if (!_held) { _st[$ _name] = 0; return; }
    if (_t < 0) return;                     // fired: wait for release
    _t++;
    if (_t >= _need) { _fire(_pl); _t = -1; }
    _st[$ _name] = _t;
}

/// The held triggers' rings, drawn around the player (obj_player Draw). Fill 0..1 and a label.
function shortcut_hold_draw(_pl)
{
    var _st = shortcut_state();
    if (_st == undefined) return;
    var _list = [[_st[$ "hold_fq"] ?? 0, FORCE_QUIT_HOLD, "ALT+F4", make_colour_rgb(255, 120, 80)],
                 [_st[$ "hold_tm"] ?? 0, TASK_MANAGER_HOLD, "TASK MANAGER", make_colour_rgb(140, 235, 255)]];
    for (var i = 0; i < 2; i++)
    {
        var _t = _list[i][0];
        if (_t <= 0) continue;
        var _k = _t / _list[i][1];
        var _cx = _pl.x, _cy = _pl.y - 10, _r = 16;
        ui_draw_ring(_cx, _cy, _r, 1, c_black, 0.5);
        // the filled part: a thick arc from the top, clockwise
        draw_primitive_begin(pr_trianglestrip);
        var _steps = max(2, round(32 * _k));
        for (var s = 0; s <= _steps; s++)
        {
            var _a = 90 - 360 * _k * s / _steps;
            draw_vertex_colour(_cx + lengthdir_x(_r, _a), _cy + lengthdir_y(_r, _a), _list[i][3], 0.95);
            draw_vertex_colour(_cx + lengthdir_x(_r - 3, _a), _cy + lengthdir_y(_r - 3, _a), _list[i][3], 0.95);
        }
        draw_primitive_end();
        ui_text_draw_outlined(_cx - ui_text_width(_list[i][2]) / 2, _cy - _r - 9, _list[i][2], _list[i][3], c_black);
    }
}

/// Alt+F4: every non-boss machine in the room is deleted; you take the "Unsaved Progress" Heat.
function shortcut_force_quit(_pl)
{
    if (floor_uses("SC_FORCE_QUIT") >= 1) return 0;     // once per floor
    floor_use("SC_FORCE_QUIT");
    var _n = 0;
    with (obj_enemy_parent)
    {
        if (boss || !can_be_hit()) continue;
        instance_create_depth(x, y - 10, DEPTH_FX, obj_fx, { kind : "burst", colour : c_white });
        hp = 0; drops = false;
        die();
        _n++;
    }
    with (obj_enemy_bullet) instance_destroy();
    _pl.heat_add(FORCE_QUIT_HEAT);
    instance_create_depth(_pl.x, _pl.y - 20, DEPTH_FX, obj_fx, { kind : "number", text : "UNSAVED PROGRESS +" + string(FORCE_QUIT_HEAT) + " HEAT", colour : make_colour_rgb(255, 120, 80) });
    camera_shake(4);
    var _st = shortcut_state();
    _st.announce_t[$ "SC_FORCE_QUIT"] = 0;
    shortcut_announce("SC_FORCE_QUIT", "ALT+F4: FORCE QUIT");
    return _n;
}

/// Task Manager: once per run, end every process. Clears the screen; bosses lose a phase (lose_phase(), when
/// a boss exists).
function shortcut_task_manager(_pl)
{
    var _st = shortcut_state();
    if ((_st.run_uses[$ "SC_TASK_MANAGER"] ?? 0) >= 1) { world_callout("TASK MANAGER: USED", "warn"); return false; }
    _st.run_uses[$ "SC_TASK_MANAGER"] = 1;
    with (obj_enemy_parent)
    {
        if (!can_be_hit()) continue;
        if (boss) { if (variable_instance_exists(id, "lose_phase")) lose_phase(); continue; }
        if (!on_screen(x, y)) continue;
        instance_create_depth(x, y - 10, DEPTH_FX, obj_fx, { kind : "burst", colour : make_colour_rgb(140, 235, 255) });
        hp = 0;
        die();
    }
    with (obj_enemy_bullet) instance_destroy();
    instance_create_depth(_pl.x, _pl.y - 10, DEPTH_FX, obj_shockwave, { follow : _pl, radius_max : 200, damage : 0 });
    camera_shake(5);
    _st.announce_t[$ "SC_TASK_MANAGER"] = 0;
    shortcut_announce("SC_TASK_MANAGER", "END TASK");
    return true;
}

/// First activation in a run: a pickup-style card (obj_game Step calls this every frame).
function shortcut_check_new()
{
    var _st = shortcut_state();
    if (_st == undefined) return;
    var _list = shortcut_list();
    for (var i = 0; i < array_length(_list); i++)
    {
        var _id = _list[i].id;
        if (_st.seen[$ _id] == true || !shortcut_active(_id)) continue;
        _st.seen[$ _id] = true;
        hud_card_push({ shortcut : _id });
    }
}
