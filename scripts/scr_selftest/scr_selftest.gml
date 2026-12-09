// scr_selftest: key self-tests. Each test builds a board in code, steps a dry carriage (obj_carriage with
// dry = true: it fires nothing, it only records what it would do) and checks the record. No playing needed.
// Run them with the debug give word SELFTEST, or start the game with the environment variable
// OVERCLOCK_SELFTEST=1 (desktop only): results go to the output log and to the screen.
// The run's board, stash and capacitor counts and the player's Heat are put back afterwards.

/// Put keycaps on an empty board: pairs of [keycap id, the home key of the socket to put it in].
function st_board(_pairs)
{
    board_clear();
    obj_game.run.stash = [];
    for (var i = 0; i < array_length(_pairs); i++) board_place(board_home_socket(_pairs[i][1]), _pairs[i][0], 1);
}

/// Hold fire (aiming right) on a dry carriage for up to _frames frames, or until it has typed the whole board once.
/// Returns its event log.
function st_sim(_frames = 400, _one_loop = true)
{
    var _pl = instance_find(obj_player, 0);
    _pl.heat = 0;
    _pl.overclocked = false;
    var _c = instance_create_depth(0, 0, 0, obj_carriage, { owner : _pl, dry : true });
    for (var f = 0; f < _frames; f++)
    {
        _c.sim_step(true, 0);
        if (_one_loop && _c.loop_serial > 0) break;
    }
    var _log = _c.log;
    instance_destroy(_c);
    if (!_one_loop) return _log;
    // One loop only: drop what the next loop typed in the step that wrapped round (a board with no Enter wraps
    // and types its first key in the same step).
    var _out = [];
    for (var i = 0; i < array_length(_log); i++) if (_log[i].loop == 0) array_push(_out, _log[i]);
    return _out;
}

/// Events of one type (and keycap id, if given) from a log.
function st_events(_log, _type, _key = "")
{
    var _out = [];
    for (var i = 0; i < array_length(_log); i++)
    {
        var _e = _log[i];
        if (_e.type == _type && (_key == "" || _e[$ "key"] == _key)) array_push(_out, _e);
    }
    return _out;
}

function st_result(_pass, _detail)
{
    return { pass : _pass, detail : _detail };
}

function selftest_list()
{
    static tests = [
        // ------------------------------------------------------------------ brackets
        { name : "BRACKETS: [ P B ] FIRES P AND B ON THE SAME FRAME", run : function()
        {
            st_board([["KEY_LBRACKET", "KEY_Q"], ["KEY_P", "KEY_E"], ["KEY_B", "KEY_R"], ["KEY_RBRACKET", "KEY_T"]]);
            var _log = st_sim();
            var _p = st_events(_log, "shot", "KEY_P"), _b = st_events(_log, "shot", "KEY_B");
            var _v = st_events(_log, "volley");
            if (array_length(_p) == 0 || array_length(_b) == 0) return st_result(false, "P OR B NEVER FIRED");
            return st_result(_p[0].frame == _b[0].frame && array_length(_v) == 1 && array_length(_v[0].members) == 2,
                "P FRAME " + string(_p[0].frame) + ", B FRAME " + string(_b[0].frame) + ", VOLLEYS " + string(array_length(_v)));
        } },
        { name : "BRACKETS: THE VOLLEY TAKES ONE BEAT", run : function()
        {
            st_board([["KEY_LBRACKET", "KEY_Q"], ["KEY_P", "KEY_E"], ["KEY_B", "KEY_R"], ["KEY_RBRACKET", "KEY_T"], ["KEY_Y", "KEY_Y"]]);
            var _log = st_sim();
            var _p = st_events(_log, "shot", "KEY_P"), _y = st_events(_log, "shot", "KEY_Y");
            if (array_length(_p) == 0 || array_length(_y) == 0) return st_result(false, "P OR Y NEVER FIRED");
            var _gap = _y[0].frame - _p[0].frame;
            return st_result(_gap == CARRIAGE_BEAT_FRAMES, "Y FIRED " + string(_gap) + " FRAMES AFTER THE VOLLEY (ONE BEAT = " + string(CARRIAGE_BEAT_FRAMES) + ")");
        } },
        { name : "BRACKETS: KEYS OUTSIDE FIRE ON THEIR OWN BEATS", run : function()
        {
            st_board([["KEY_U", "KEY_Q"], ["KEY_LBRACKET", "KEY_E"], ["KEY_P", "KEY_R"], ["KEY_B", "KEY_T"], ["KEY_RBRACKET", "KEY_Y"], ["KEY_Y", "KEY_U"]]);
            var _log = st_sim();
            var _u = st_events(_log, "shot", "KEY_U"), _p = st_events(_log, "shot", "KEY_P");
            var _b = st_events(_log, "shot", "KEY_B"), _y = st_events(_log, "shot", "KEY_Y");
            if (array_length(_u) * array_length(_p) * array_length(_b) * array_length(_y) == 0) return st_result(false, "A KEY NEVER FIRED");
            var _f0 = _u[0].frame, _bt = CARRIAGE_BEAT_FRAMES;
            var _ok = (_p[0].frame == _f0 + _bt) && (_b[0].frame == _f0 + _bt) && (_y[0].frame == _f0 + 2 * _bt);
            return st_result(_ok, "U " + string(_f0) + ", [P B] " + string(_p[0].frame) + "/" + string(_b[0].frame) + ", Y " + string(_y[0].frame));
        } },
        { name : "BRACKETS: AN UNCLOSED [ GROUPS TO THE END OF THE ROW, NEXT ROW STILL TYPES", run : function()
        {
            st_board([["KEY_LBRACKET", "KEY_Q"], ["KEY_P", "KEY_E"], ["KEY_B", "KEY_R"], ["KEY_Y", "KEY_G"]]);
            var _log = st_sim(200, false);
            var _p = st_events(_log, "shot", "KEY_P"), _b = st_events(_log, "shot", "KEY_B"), _y = st_events(_log, "shot", "KEY_Y");
            if (array_length(_p) < 2 || array_length(_b) == 0 || array_length(_y) == 0) return st_result(false, "ROW STOPPED: P " + string(array_length(_p)) + " TIMES, Y " + string(array_length(_y)));
            return st_result(_p[0].frame == _b[0].frame && _y[0].frame > _p[0].frame,
                "P AND B TOGETHER AT " + string(_p[0].frame) + ", ROW 3'S Y AT " + string(_y[0].frame) + ", P FIRED " + string(array_length(_p)) + " TIMES IN 200 FRAMES");
        } },
        { name : "BRACKETS: A LONE ] IS PASSED WITHOUT A BEAT", run : function()
        {
            st_board([["KEY_P", "KEY_Q"], ["KEY_RBRACKET", "KEY_E"], ["KEY_B", "KEY_R"]]);
            var _log = st_sim();
            var _p = st_events(_log, "shot", "KEY_P"), _b = st_events(_log, "shot", "KEY_B");
            var _close = st_events(_log, "key", "KEY_RBRACKET");
            if (array_length(_p) == 0 || array_length(_b) == 0) return st_result(false, "P OR B NEVER FIRED");
            return st_result(array_length(_close) == 0 && _b[0].frame - _p[0].frame == CARRIAGE_BEAT_FRAMES,
                "] TYPED " + string(array_length(_close)) + " TIMES, B " + string(_b[0].frame - _p[0].frame) + " FRAMES AFTER P");
        } },
        { name : "BRACKETS: NO GROUPING ACROSS A ROW BOUNDARY", run : function()
        {
            st_board([["KEY_LBRACKET", "KEY_O"], ["KEY_P", "KEY_P"], ["KEY_RBRACKET", "KEY_G"], ["KEY_B", "KEY_H"]]);
            var _log = st_sim();
            var _p = st_events(_log, "shot", "KEY_P"), _b = st_events(_log, "shot", "KEY_B");
            var _v = st_events(_log, "volley");
            if (array_length(_p) == 0 || array_length(_b) == 0) return st_result(false, "P OR B NEVER FIRED");
            var _in = (array_length(_v) > 0) ? array_length(_v[0].members) : -1;
            return st_result(_b[0].frame != _p[0].frame && _in == 1 && array_length(st_events(_log, "key", "KEY_RBRACKET")) == 0,
                "VOLLEY OF " + string(_in) + " ON ROW 2, B ON ROW 3 AT ITS OWN FRAME " + string(_b[0].frame));
        } },
        // ------------------------------------------------------------------ Tab
        { name : "TAB: SKIPS THE NEXT TYPED KEY", run : function()
        {
            st_board([["KEY_TAB", "KEY_TAB"], ["KEY_P", "KEY_Q"], ["KEY_B", "KEY_E"], ["KEY_Y", "KEY_R"]]);
            var _log = st_sim();
            var _skip = st_events(_log, "skip", "KEY_P");
            return st_result(array_length(st_events(_log, "shot", "KEY_P")) == 0 && array_length(_skip) == 1,
                "P FIRED " + string(array_length(st_events(_log, "shot", "KEY_P"))) + " TIMES, SKIPPED " + string(array_length(_skip)));
        } },
        { name : "TAB: DOUBLES THE KEY AFTER THE SKIPPED ONE, ONLY THAT ONE", run : function()
        {
            st_board([["KEY_TAB", "KEY_TAB"], ["KEY_P", "KEY_Q"], ["KEY_B", "KEY_E"], ["KEY_Y", "KEY_R"]]);
            var _log = st_sim();
            var _b = st_events(_log, "shot", "KEY_B"), _y = st_events(_log, "shot", "KEY_Y");
            if (array_length(_b) == 0 || array_length(_y) == 0) return st_result(false, "B OR Y NEVER FIRED");
            return st_result(_b[0].mult == INDENT_MULT && _y[0].mult == 1, "B X" + string(_b[0].mult) + ", Y X" + string(_y[0].mult));
        } },
        // ------------------------------------------------------------------ Comma
        { name : "COMMA: SPLITS THE SHOT KEY BEFORE IT (5 WITH FIRE HELD ALL ROW)", run : function()
        {
            st_board([["KEY_P", "KEY_Q"], ["KEY_COMMA", "KEY_E"]]);
            var _log = st_sim();
            var _s = st_events(_log, "split");
            if (array_length(_s) == 0) return st_result(false, "NO SPLIT");
            return st_result(_s[0].socket == board_home_socket("KEY_Q") && !_s[0].own && _s[0].n == COMMA_SPLIT_RHYTHM,
                "SPLIT SOCKET " + string(_s[0].socket) + " INTO " + string(_s[0].n));
        } },
        { name : "COMMA: WITH NO SHOT BEFORE IT, FIRES ITS OWN SHOT THAT SPLITS", run : function()
        {
            st_board([["KEY_COMMA", "KEY_Q"], ["KEY_P", "KEY_E"]]);
            var _log = st_sim();
            var _s = st_events(_log, "split");
            var _own = st_events(_log, "shot", "PLAIN");
            return st_result(array_length(_s) > 0 && _s[0].own && array_length(_own) == 1, "OWN SPLIT " + string(array_length(_s) > 0 && _s[0].own) + ", OWN SHOTS " + string(array_length(_own)));
        } },
        // ------------------------------------------------------------------ Quote
        { name : "QUOTE: REPEATS THE LAST SHOT ON THE ROW AT HALF POWER", run : function()
        {
            st_board([["KEY_P", "KEY_Q"], ["KEY_QUOTE", "KEY_E"]]);
            var _log = st_sim();
            var _p = st_events(_log, "shot", "KEY_P");
            if (array_length(_p) != 2) return st_result(false, "P FIRED " + string(array_length(_p)) + " TIMES");
            return st_result(!_p[0].echo && _p[1].echo && _p[1].mult == QUOTE_MULT * _p[0].mult, "ECHO X" + string(_p[1].mult));
        } },
        { name : "QUOTE: WITH NOTHING BEFORE IT, NOTHING FIRES BUT IT TAKES ITS BEAT", run : function()
        {
            st_board([["KEY_QUOTE", "KEY_Q"], ["KEY_P", "KEY_E"]]);
            var _log = st_sim();
            var _q = st_events(_log, "key", "KEY_QUOTE"), _p = st_events(_log, "shot", "KEY_P");
            if (array_length(_q) == 0 || array_length(_p) == 0) return st_result(false, "QUOTE OR P MISSING");
            var _echoes = 0;
            for (var i = 0; i < array_length(_p); i++) if (_p[i].echo) _echoes++;
            return st_result(_echoes == 0 && _p[0].frame - _q[0].frame == CARRIAGE_BEAT_FRAMES,
                "ECHOES " + string(_echoes) + ", P " + string(_p[0].frame - _q[0].frame) + " FRAMES AFTER '");
        } },
        // ------------------------------------------------------------------ Semicolon
        { name : "SEMICOLON: A PAUSE, THEN THE NEXT KEY IS CHARGED X2", run : function()
        {
            st_board([["KEY_SEMICOLON", "KEY_Q"], ["KEY_P", "KEY_E"], ["KEY_B", "KEY_R"]]);
            var _log = st_sim();
            var _s = st_events(_log, "key", "KEY_SEMICOLON"), _p = st_events(_log, "shot", "KEY_P"), _b = st_events(_log, "shot", "KEY_B");
            if (array_length(_s) * array_length(_p) * array_length(_b) == 0) return st_result(false, "A KEY IS MISSING");
            var _gap = _p[0].frame - _s[0].frame;
            return st_result(_p[0].mult == SEMICOLON_MULT && _b[0].mult == 1 && _gap == CARRIAGE_BEAT_FRAMES + SEMICOLON_PAUSE,
                "P X" + string(_p[0].mult) + " AFTER " + string(_gap) + " FRAMES, B X" + string(_b[0].mult));
        } },
        // ------------------------------------------------------------------ Left Shift
        { name : "LEFT SHIFT: CAPITALISES THE NEXT TYPED KEY ONLY, WITHOUT A BEAT", run : function()
        {
            st_board([["KEY_LSHIFT", "KEY_LSHIFT"], ["KEY_B", "KEY_Z"], ["KEY_Y", "KEY_X"]]);
            var _log = st_sim();
            var _b = st_events(_log, "shot", "KEY_B"), _y = st_events(_log, "shot", "KEY_Y");
            if (array_length(_b) == 0 || array_length(_y) == 0) return st_result(false, "B OR Y NEVER FIRED");
            var _keys = st_events(_log, "key");
            return st_result(_b[0].upper && !_y[0].upper && array_length(st_events(_log, "key", "KEY_LSHIFT")) == 0 && _keys[0].key == "KEY_B",
                "B CAPITAL " + string(_b[0].upper) + ", Y CAPITAL " + string(_y[0].upper) + ", FIRST KEY TYPED " + _keys[0].label);
        } },
        // ------------------------------------------------------------------ a number key above
        { name : "NUMBER KEY: 2 ABOVE A SHOT MAKES IT FIRE TWICE", run : function()
        {
            st_board([["KEY_2", "KEY_1"], ["KEY_P", "KEY_Q"]]);
            var _log = st_sim(60, false);
            var _p = st_events(_log, "shot", "KEY_P");
            return st_result(array_length(_p) >= 2 && _p[1].frame - _p[0].frame == DOUBLE_FIRE_DELAY,
                "P SHOTS " + string(array_length(_p)) + ((array_length(_p) >= 2) ? ", SECOND " + string(_p[1].frame - _p[0].frame) + " FRAMES LATER" : ""));
        } },
    ];
    return tests;
}

// ====================================================================== world tests
// These fire real shots through scr_pipeline at dummy targets and step the instances by hand, frame by frame,
// inside one game frame. The room's own machines are parked (deactivated) while they run; everything a test
// makes is destroyed afterwards and the player is put back.

function st_pl()
{
    return instance_find(obj_player, 0);
}

/// A dummy target (a filing cabinet with lots of health) at an offset from the player's feet.
function st_dummy(_dx, _dy, _hp = 1000)
{
    var _pl = st_pl();
    var _d = instance_create_depth(_pl.x + _dx, _pl.y + _dy, -(_pl.y + _dy), obj_filing_cabinet, { hp_override : _hp });
    _d.hp_max = _hp;
    _d.hp = _hp;
    _d.respawns = false;
    _d.drops = false;
    array_push(obj_game.st_spawned, _d);
    return _d;
}

/// Fire a keycap (or symbol) through the pipeline from the player's chest, along _dir.
function st_fire(_id, _dir = 90, _mods = undefined)
{
    var _pl = st_pl();
    return pipeline_fire(keycap_get(_id), 1, _pl.x, _pl.y - SHOT_ORIGIN_LIFT, _dir, _pl, (_mods == undefined) ? {} : _mods);
}

/// Step shots, fields, strikes, scrap, buff pickups and the test's own machines for _frames frames.
function st_step(_frames)
{
    var _sp = obj_game.st_spawned;
    repeat (_frames)
    {
        with (obj_shot) event_perform(ev_step, ev_step_normal);
        with (obj_field) event_perform(ev_step, ev_step_normal);
        with (obj_orbital_strike) event_perform(ev_step, ev_step_normal);
        with (obj_scrap) event_perform(ev_step, ev_step_normal);
        with (obj_pickup_buff) event_perform(ev_step, ev_step_normal);
        with (obj_enemy_parent) if (array_contains(_sp, id)) event_perform(ev_step, ev_step_normal);
    }
}

function st_lost(_d)
{
    return instance_exists(_d) ? _d.hp_max - _d.hp : 999999;
}

function st_track(_inst)
{
    array_push(obj_game.st_spawned, _inst);
    return _inst;
}

/// The player's state a test may change, and putting it back.
function st_player_save()
{
    var _pl = st_pl();
    var _c = _pl.carriage;
    return { x : _pl.x, y : _pl.y, heat : _pl.heat, caps : _pl.caps_mode, invuln : _pl.invuln, push_x : _pl.push_x, push_y : _pl.push_y,
             space_cd : _pl.space_cd, tab_cd : _pl.tab_cd, dash_cd : _pl.dash_cd, dash_timer : _pl.dash_timer, dash_charges : _pl.dash_charges,
             facing : _pl.facing, hsp : _pl.hsp, vsp : _pl.vsp, caffeine : _pl.caffeine_timer,
             aim : _c.aim_dir, aiming : _c.aiming, idle : _c.idle_frames, last_shot : _c.last_shot };
}
function st_player_load(_v)
{
    var _pl = st_pl();
    var _c = _pl.carriage;
    _pl.x = _v.x; _pl.y = _v.y; _pl.heat = _v.heat; _pl.overclocked = (_v.heat >= HEAT_OVERCLOCK); _pl.caps_mode = _v.caps;
    _pl.invuln = _v.invuln; _pl.push_x = _v.push_x; _pl.push_y = _v.push_y; _pl.space_cd = _v.space_cd; _pl.tab_cd = _v.tab_cd;
    _pl.dash_cd = _v.dash_cd; _pl.dash_timer = _v.dash_timer; _pl.dash_charges = _v.dash_charges; _pl.facing = _v.facing;
    _pl.hsp = _v.hsp; _pl.vsp = _v.vsp; _pl.caffeine_timer = _v.caffeine; _pl.tab_target = noone; _pl.mark_target = noone;
    _c.aim_dir = _v.aim; _c.aiming = _v.aiming; _c.idle_frames = _v.idle; _c.last_shot = _v.last_shot;
}

/// Before each test: a fresh player state and fresh shortcut memory.
function st_world_reset()
{
    var _pl = st_pl();
    _pl.heat = 0; _pl.overclocked = false; _pl.invuln = 0; _pl.dash_timer = 0; _pl.caps_mode = false;
    _pl.push_x = 0; _pl.push_y = 0; _pl.space_cd = 0; _pl.tab_cd = 0; _pl.dash_cd = 0; _pl.facing = 90;
    _pl.carriage.aim_dir = 90; _pl.carriage.aiming = false;
    if (variable_struct_exists(obj_game.run, "sc")) variable_struct_remove(obj_game.run, "sc");
    obj_game.run.scrap = 0;
    obj_game.run.kiosk_rerolls = 0;
}

/// After each test: everything it made goes.
function st_world_clean()
{
    var _sp = obj_game.st_spawned;
    for (var i = 0; i < array_length(_sp); i++) if (instance_exists(_sp[i])) instance_destroy(_sp[i]);
    obj_game.st_spawned = [];
    with (obj_shot) instance_destroy();
    with (obj_field) instance_destroy();
    with (obj_scrap) instance_destroy();
    with (obj_pickup_buff) instance_destroy();
    with (obj_orbital_strike) instance_destroy();
    with (obj_shockwave) instance_destroy();
    with (obj_choice) instance_destroy();
    with (obj_crash) instance_destroy();
    with (obj_potted_plant) instance_destroy();
    with (obj_enemy_bullet) instance_destroy();
    with (obj_shred) instance_destroy();
    with (obj_decoy) instance_destroy();
    with (obj_emp) instance_destroy();
    with (obj_eraser) instance_destroy();
    with (obj_ticket) instance_destroy();
    with (obj_spawn_marker) instance_destroy();
    with (obj_fx) instance_destroy();
    with (obj_puddle) if (team == "enemy" || team == "all") instance_destroy();
    with (obj_kernel_core) instance_destroy();
    with (obj_kernel) instance_destroy();
    with (obj_win) instance_destroy();
    with (obj_delete_zone) instance_destroy();
    with (obj_enemy_ring) instance_destroy();
    obj_game.bot = undefined;
    obj_game.world_freeze = 0;
    obj_game.debug_toast_timer = 0;
}

/// Shots alive right now that came from a keycap id ("" = any).
function st_shots(_id = "")
{
    var _n = 0;
    with (obj_shot) if (shot != undefined && !shot.dead && (_id == "" || shot.key == _id)) _n++;
    return _n;
}

function selftest_list_day4()
{
    static tests = [
        // ================================================================== Part 1
        { name : "PLAIN SHOTS: FOUR MAKE A LINE, THEN A RETURN (ENTER OWNED)", run : function()
        {
            st_board([["KEY_ENTER", "KEY_ENTER"]]);
            var _log = st_sim(600);
            var _plains = 0, _first = -1, _returns = 0;
            for (var i = 0; i < array_length(_log); i++)
            {
                if (_log[i].type == "plain") _plains++;
                if (_log[i].type == "return") { _returns++; if (_first < 0) _first = _plains; }
            }
            return st_result(_first == PLAIN_LINE_LENGTH && _returns == BOARD_TYPED_ROWS, "PLAIN SHOTS BEFORE THE FIRST RETURN " + string(_first) + ", RETURNS IN ONE LOOP " + string(_returns));
        } },
        { name : "PLAIN SHOTS: NO ENTER, NO RETURN (LINES STILL END)", run : function()
        {
            st_board([]);
            var _c = instance_create_depth(0, 0, 0, obj_carriage, { owner : st_pl(), dry : true });
            repeat (200) _c.sim_step(true, 0);
            var _log = _c.log;
            var _lines = _c.line_serial;
            instance_destroy(_c);
            return st_result(array_length(st_events(_log, "return")) == 0 && array_length(st_events(_log, "plain")) > PLAIN_LINE_LENGTH && _lines >= 2,
                "RETURNS " + string(array_length(st_events(_log, "return"))) + ", PLAIN " + string(array_length(st_events(_log, "plain"))) + ", LINES " + string(_lines));
        } },
        { name : "CONSECUTIVE NUMBERS: 3 4 5 GIVE THE RING +40% SPEED AND DAMAGE; 0 FOLLOWS 9", run : function()
        {
            var _pl = st_pl();
            st_board([["KEY_3", "KEY_3"], ["KEY_4", "KEY_4"], ["KEY_5", "KEY_5"]]);
            var _a = _pl.consec_extra(), _sp = _pl.ring_speed();
            st_board([["KEY_3", "KEY_3"], ["KEY_5", "KEY_5"], ["KEY_7", "KEY_7"]]);
            var _b = _pl.consec_extra();
            st_board([["KEY_1", "KEY_1"], ["KEY_2", "KEY_2"], ["KEY_3", "KEY_3"], ["KEY_4", "KEY_4"], ["KEY_5", "KEY_5"], ["KEY_6", "KEY_6"], ["KEY_7", "KEY_7"], ["KEY_8", "KEY_8"], ["KEY_9", "KEY_9"], ["KEY_0", "KEY_0"]]);
            var _c = _pl.consec_extra();
            // Keyboard order, so 0 comes after 9.
            st_board([["KEY_8", "KEY_8"], ["KEY_9", "KEY_9"], ["KEY_0", "KEY_0"]]);
            var _d = _pl.consec_extra();
            return st_result(_a == 2 && abs(_sp - ORBITAL_SPEED * 1.4) < 0.001 && _b == 0 && _c == 9 && _d == 2,
                "3-4-5 EXTRA " + string(_a) + " (SPEED " + string(_sp) + "), 3-5-7 EXTRA " + string(_b) + ", 1-9 + 0 EXTRA " + string(_c) + ", 8-9-0 EXTRA " + string(_d));
        } },
        { name : "ESC KEYCAP: A CRASHING HIT FREEZES TIME, VENTS ALL HEAT, ONCE PER FLOOR", run : function()
        {
            var _pl = st_pl();
            st_board([["KEY_ESC", "KEY_ESC"]]);
            _pl.heat = 100; _pl.overclocked = true;
            _pl.take_hit(false);
            var _ok1 = !instance_exists(obj_crash) && _pl.heat == 0 && _pl.invuln > 0 && obj_game.world_freeze > 0;
            var _fz = obj_game.world_freeze;
            _pl.heat = 100; _pl.overclocked = true; _pl.invuln = 0;
            _pl.take_hit(false);
            var _ok2 = instance_exists(obj_crash);
            return st_result(_ok1 && _ok2, "FIRST HIT: HEAT " + string(_pl.heat) + " FREEZE " + string(_fz) + "; SECOND HIT CRASHED " + string(_ok2));
        } },
        { name : "LETHAL HIT ORDER: ESC'S ABORT FIRST, THEN CTRL+Z UNDO", run : function()
        {
            var _pl = st_pl();
            st_board([["KEY_ESC", "KEY_ESC"], ["KEY_LCTRL", "KEY_LCTRL"], ["KEY_Z", "KEY_Z"]]);
            var _x0 = _pl.x, _y0 = _pl.y;
            repeat (30) shortcut_step(_pl, false);
            _pl.x = _x0 + 24;
            _pl.heat = 100; _pl.overclocked = true;
            _pl.take_hit(false);
            var _first_abort = floor_uses("ABORT_NOVA") == 1 && floor_uses("SC_UNDO") == 0;
            _pl.heat = 100; _pl.overclocked = true; _pl.invuln = 0;
            _pl.take_hit(false);
            var _undo = floor_uses("SC_UNDO") == 1 && _pl.x == _x0 && !instance_exists(obj_crash);
            return st_result(_first_abort && _undo, "ABORT FIRST " + string(_first_abort) + ", THEN UNDO BACK TO START " + string(_undo) + " (X " + string(_pl.x - _x0) + ")");
        } },
        { name : "CAPS LOCK: Q TOGGLES; OUTPUT, SPEED, FIRE RATE, HEAT AND HIT HEAT UP", run : function()
        {
            var _pl = st_pl();
            st_board([]);
            var _no = _pl.caps_toggle();
            st_board([["KEY_CAPS", "KEY_CAPS"]]);
            var _beat0 = _pl.carriage.beat_length();
            var _on = _pl.caps_toggle();
            var _beat1 = _pl.carriage.beat_length();
            var _mult = _pl.carriage.global_mult();
            _pl.heat = 0; _pl.heat_add(10);
            var _h = _pl.heat;
            _pl.heat = 0; _pl.invuln = 0;
            _pl.take_hit(false);
            var _hit = _pl.heat;
            var _off = _pl.caps_toggle() && !_pl.caps_mode;
            return st_result(!_no && _on && _beat1 < _beat0 && _mult == CAPS_OUTPUT_MULT && _h == 10 * CAPS_HEAT_MULT && _hit == floor_diff(DIFF_HEAT_PER_HIT) * CAPS_HIT_HEAT_MULT && _off,
                "NO KEYCAP: " + string(_no) + ", BEAT " + string(_beat0) + " -> " + string(_beat1) + ", OUTPUT X" + string(_mult) + ", 10 HEAT -> " + string(_h) + ", HIT " + string(_hit));
        } },
        { name : "TAB KEY: LATERAL DASH, COOLDOWN, TARGET-SWAP CYCLES NEAREST FIRST", run : function()
        {
            var _pl = st_pl();
            st_board([]);
            var _none = _pl.tab_dash(0, 0);
            st_board([["KEY_TAB", "KEY_TAB"]]);
            var _a = st_dummy(0, -30), _b = st_dummy(0, -60);
            _pl.facing = 90;
            var _ok = _pl.tab_dash(0, 0);
            var _dx = _pl.dash_dx, _dy = _pl.dash_dy;
            var _t1 = _pl.tab_target;
            _pl.dash_timer = 0;
            var _again = _pl.tab_dash(0, 0);
            _pl.tab_cd = 0;
            _pl.tab_dash(0, 0);
            var _t2 = _pl.tab_target;
            return st_result(!_none && _ok && abs(_dx + TAB_DASH_SPEED) < 0.01 && abs(_dy) < 0.01 && !_again && _t1 == _a && _t2 == _b,
                "DASH " + string(_dx) + "," + string(_dy) + " (AIM UP: LEFT), ON COOLDOWN " + string(!_again) + ", TARGETS NEAR THEN FAR " + string(_t1 == _a && _t2 == _b));
        } },
        { name : "TAB TYPED: THE DOUBLED KEY SNAPS ITS SPAWN TO THE TARGET", run : function()
        {
            var _pl = st_pl();
            st_board([["KEY_TAB", "KEY_TAB"]]);
            var _d = st_dummy(0, -80);
            _pl.tab_target = _d;
            var _p = _pl.carriage.snap_point();
            var _dist = (_p == undefined) ? 999 : point_distance(_p[0], _p[1], _d.x, _d.y - SHOT_ORIGIN_LIFT);
            var _shots = st_fire("KEY_P", 90, { origin : _p });
            var _sy = (array_length(_shots) > 0) ? _shots[0].shot.y : 0;
            return st_result(_dist <= TAB_SNAP_GAP + 1 && abs(_sy - _p[1]) < 1, "SPAWN " + string(_dist) + " PX FROM THE TARGET");
        } },
        { name : "IT TICKETS: AN ENCOUNTER SPAWNS A FLOCK THAT WEAVES IN A SINE WAVE", run : function()
        {
            var _pl = st_pl();
            var _e = st_track(instance_create_depth(0, 0, 0, obj_encounter, { zone : [_pl.x - 40, _pl.y - 300, _pl.x + 40, _pl.y + 8], fixed : ["ticket"] }));
            var _f = 0;
            while (_f < 400 && instance_number(obj_ticket) < TICKET_FLOCK)
            {
                with (_e) event_perform(ev_step, ev_step_normal);
                with (obj_spawn_marker) event_perform(ev_step, ev_step_normal);
                _f++;
            }
            var _n = instance_number(obj_ticket);
            if (_n == 0) return st_result(false, "NO TICKETS AFTER " + string(_f) + " FRAMES");
            var _t = instance_find(obj_ticket, 0);
            _t.x = _pl.x; _t.y = _pl.y - 200;
            _t.state = ENEMY_STATE.CHASE;
            var _side = [];
            for (var i = 0; i < TICKET_WAVE_FRAMES * 2; i++)
            {
                var _ox = _t.x;
                with (_t) event_perform(ev_step, ev_step_normal);
                array_push(_side, _t.x - _ox);
            }
            var _flips = 0;
            for (var i = 1; i < array_length(_side); i++) if (sign(_side[i]) != sign(_side[i - 1]) && _side[i] != 0) _flips++;
            var _closer = (_pl.y - _t.y) < 200;
            return st_result(_n == TICKET_FLOCK && _flips >= 2 && _closer,
                string(_n) + " TICKETS AFTER " + string(_f) + " FRAMES; SIDEWAYS DIRECTION FLIPPED " + string(_flips) + " TIMES IN " + string(TICKET_WAVE_FRAMES * 2) + " FRAMES, CLOSED IN " + string(_closer));
        } },
        { name : "SHREDDER HOUND: ITS LUNGE LEAVES SHREDS THAT HURT", run : function()
        {
            var _pl = st_pl();
            var _h = st_track(instance_create_depth(_pl.x, _pl.y - 120, 0, obj_shredder_hound));
            _h.state = ENEMY_STATE.ATTACK;
            _h.state_timer = HOUND_LUNGE_FRAMES;
            _h.lunge_dir = 90;
            repeat (HOUND_LUNGE_FRAMES) with (_h) event_perform(ev_step, ev_step_normal);
            var _n = instance_number(obj_shred);
            if (_n == 0) return st_result(false, "NO SHREDS");
            var _s = instance_find(obj_shred, 0);
            _s.x = _pl.x; _s.y = _pl.y; _s.t = SHRED_ARM_FRAMES;
            _pl.heat = 0; _pl.invuln = 0;
            with (_s) event_perform(ev_step, ev_step_normal);
            return st_result(_pl.heat > 0, string(_n) + " SHREDS FROM ONE LUNGE; STANDING ON ONE: +" + string(_pl.heat) + " HEAT");
        } },

        // ================================================================== Part 2: the keys
        { name : "Q QUEUE: HOLDS ITS SHOT, RELEASES TWO AT THE RETURN", run : function()
        {
            var _pl = st_pl();
            st_board([]);
            var _d = st_dummy(0, -50);
            st_fire("KEY_Q");
            st_step(30);
            var _held = st_shots("KEY_Q"), _lost = st_lost(_d);
            pipeline_on_return(_pl);
            var _out = st_shots("KEY_Q");
            st_step(40);
            return st_result(_held == 1 && _lost == 0 && _out == QUEUE_RELEASE && st_lost(_d) > 0, "HELD " + string(_held) + " (NO DAMAGE " + string(_lost == 0) + "), RELEASED " + string(_out) + ", HIT " + string(st_lost(_d) > 0));
        } },
        { name : "R REPLY ALL: A SLOW PAPER PLANE HOMES IN", run : function()
        {
            st_board([]);
            var _d = st_dummy(0, -70);
            var _s = st_fire("KEY_R", 135);
            var _sp = _s[0].shot.speed;
            st_step(120);
            return st_result(st_lost(_d) > 0 && _sp < SHOT_SPEED, "FIRED 45 DEGREES OFF, HIT " + string(st_lost(_d) > 0) + ", SPEED " + string(_sp));
        } },
        { name : "T TAPE: STICKS, THEN DETONATES AT THE RETURN", run : function()
        {
            var _pl = st_pl();
            st_board([]);
            var _d = st_dummy(0, -40);
            var _s = st_fire("KEY_T");
            var _dmg = _s[0].shot.damage;
            st_step(20);
            var _stuck = st_shots("KEY_T") == 1;
            var _before = st_lost(_d);
            pipeline_on_return(_pl);
            var _boom = st_lost(_d) - _before;
            return st_result(_stuck && _boom >= _dmg * TAPE_DAMAGE_MULT * 0.99 && st_shots("KEY_T") == 0, "STUCK " + string(_stuck) + ", BLAST " + string(_boom) + " (SHOT " + string(_dmg) + ")");
        } },
        { name : "I I-BEAM: AN INSTANT LASER THAT PIERCES", run : function()
        {
            st_board([]);
            var _a = st_dummy(0, -40), _b = st_dummy(0, -90);
            st_fire("KEY_I");
            st_step(1);
            return st_result(st_lost(_a) > 0 && st_lost(_b) > 0, "NEAR HIT " + string(st_lost(_a) > 0) + ", FAR HIT " + string(st_lost(_b) > 0) + " ON FRAME ONE");
        } },
        { name : "O O-RING: A RING AROUND YOU HITS ALL SIDES", run : function()
        {
            st_board([]);
            var _a = st_dummy(30, 0), _b = st_dummy(-30, 0), _c = st_dummy(0, -30);
            st_fire("KEY_O");
            st_step(RING_FRAMES + 1);
            return st_result(st_lost(_a) > 0 && st_lost(_b) > 0 && st_lost(_c) > 0, "RIGHT " + string(st_lost(_a) > 0) + ", LEFT " + string(st_lost(_b) > 0) + ", UP " + string(st_lost(_c) > 0));
        } },
        { name : "F FLAG: FLAGGED MACHINES TAKE BONUS DAMAGE", run : function()
        {
            st_board([]);
            var _d = st_dummy(0, -40);
            st_fire("KEY_F");
            st_step(20);
            return st_result(_d.status_has("flag") && _d.damage_taken_mult() == 1 + FLAG_BONUS, "FLAGGED " + string(_d.status_has("flag")) + ", DAMAGE TAKEN X" + string(_d.damage_taken_mult()));
        } },
        { name : "G GLUE: ROOTS THE TARGET (KNOCKBACK STILL MOVES IT)", run : function()
        {
            st_board([]);
            var _d = st_dummy(0, -40);
            st_fire("KEY_G");
            st_step(20);
            var _x = _d.x;
            var _blocked = _d.enemy_move(2, 0);
            var _x2 = _d.x;
            _d.enemy_move(2, 0, true);
            return st_result(_d.status_has("root") && _blocked && _x2 == _x && _d.x != _x, "ROOTED " + string(_d.status_has("root")) + ", OWN MOVE BLOCKED " + string(_x2 == _x) + ", PUSHED " + string(_d.x != _x));
        } },
        { name : "H HIGHLIGHTER: LEAVES A BURNING LINE", run : function()
        {
            st_board([]);
            st_fire("KEY_H");
            st_step(25);
            var _n = instance_number(obj_field);
            var _f = instance_find(obj_field, 0);
            var _d = st_dummy(0, 0);
            if (_f != noone) { _d.x = _f.x; _d.y = _f.y; }
            st_step(STATUS_TICK + 1);
            return st_result(_n >= 3 && _d.status_has("burn") && st_lost(_d) > 0, string(_n) + " BURN MARKS; A MACHINE ON ONE BURNS " + string(_d.status_has("burn")) + " (-" + string(st_lost(_d)) + ")");
        } },
        { name : "K KICKBACK: HUGE KNOCKBACK AND A RECOIL SHOVE ON YOU", run : function()
        {
            var _pl = st_pl();
            st_board([]);
            var _d = st_dummy(0, -30);
            _d.knock_mult = 1;      // the training cabinet is bolted down; let it move for this test
            st_fire("KEY_K");
            var _push = _pl.push_y;
            var _knock = 0;
            for (var i = 0; i < 12 && _knock == 0; i++) { st_step(1); if (st_lost(_d) > 0) _knock = abs(_d.ky) + abs(_d.kx); }
            return st_result(_push >= RECOIL_PUSH * 0.99 && _knock > SHOT_KNOCKBACK, "SHOVED BACK " + string(_push) + " PX/FRAME, TARGET KNOCK " + string(_knock));
        } },
        { name : "L LASER POINTER: SWEEPS IN TO THE AIM, HITS REPEATEDLY", run : function()
        {
            var _pl = st_pl();
            st_board([]);
            _pl.carriage.aim_dir = 90;
            var _d = st_dummy(0, -60);
            var _s = st_fire("KEY_L");
            var _dir0 = _s[0].shot.dir;
            var _ticks = 0, _last = 0;
            for (var i = 0; i < SWEEP_FRAMES; i++) { st_step(1); if (st_lost(_d) > _last) { _ticks++; _last = st_lost(_d); } }
            return st_result(_dir0 == 90 - SWEEP_START && _ticks >= 3, "STARTED " + string(_dir0) + " DEGREES, SWEPT TO 90, HIT " + string(_ticks) + " TIMES");
        } },
        { name : "Z ZZZ: THE TARGET SLEEPS AND TAKES BONUS DAMAGE", run : function()
        {
            st_board([]);
            var _d = st_dummy(0, -40);
            st_fire("KEY_Z");
            st_step(20);
            return st_result(_d.status_halted() && _d.damage_taken_mult() == 1 + SLEEP_BONUS && !_d.can_attack(), "ASLEEP " + string(_d.status_halted()) + ", DAMAGE TAKEN X" + string(_d.damage_taken_mult()));
        } },
        { name : "X X-ACTO: VERY SHORT RANGE, VERY HIGH DAMAGE", run : function()
        {
            st_board([]);
            var _a = st_dummy(0, -20), _b = st_dummy(0, -70);
            var _s = st_fire("KEY_X");
            var _dmg = _s[0].shot.damage;
            st_step(3);
            return st_result(st_lost(_a) > 0 && st_lost(_b) == 0 && _dmg > SHOT_DAMAGE, "CLOSE HIT " + string(st_lost(_a)) + ", FAR " + string(st_lost(_b)) + ", DAMAGE " + string(_dmg));
        } },
        { name : "C CORROSIVE COFFEE: A PUDDLE THAT EATS MACHINES OVER TIME", run : function()
        {
            st_board([]);
            var _d = st_dummy(0, -40);
            st_fire("KEY_C");
            st_step(15);
            var _hit = st_lost(_d);
            st_step(60);
            var _later = st_lost(_d) - _hit;
            return st_result(instance_number(obj_field) == 1 && _later > 0, "PUDDLE " + string(instance_number(obj_field)) + ", DAMAGE OVER A SECOND " + string(_later));
        } },
        { name : "V VACUUM: PULLS NEARBY MACHINES TO THE IMPACT", run : function()
        {
            st_board([]);
            var _a = st_dummy(0, -40), _b = st_dummy(40, -40);
            _b.knock_mult = 1;      // the training cabinet is bolted down; a loose one for this test
            st_fire("KEY_V");
            st_step(12);
            var _x0 = _b.x;
            st_step(VACUUM_FRAMES);
            return st_result(_b.x < _x0, "THE MACHINE BESIDE IT MOVED " + string(_b.x - _x0) + " PX TOWARD THE IMPACT");
        } },
        { name : "N STICKY NOTE: +10% DAMAGE TAKEN PER NOTE, STACKING", run : function()
        {
            st_board([]);
            var _d = st_dummy(0, -40);
            repeat (3) { st_fire("KEY_N"); st_step(15); }
            return st_result(_d.status_stacks("sticky") == 3 && abs(_d.damage_taken_mult() - (1 + 3 * STICKY_BONUS)) < 0.001, "NOTES " + string(_d.status_stacks("sticky")) + ", DAMAGE TAKEN X" + string(_d.damage_taken_mult()));
        } },
        { name : "M MAGNET: PAPERCLIPS COME FROM FAR AWAY", run : function()
        {
            var _pl = st_pl();
            st_board([]);
            var _s = instance_create_depth(_pl.x, _pl.y - 100, 0, obj_scrap); _s.vx = 0; _s.vy = 0;
            st_step(20);
            var _without = point_distance(_s.x, _s.y, _pl.x, _pl.y);
            st_board([["KEY_M", "KEY_M"]]);
            st_step(20);
            var _with = instance_exists(_s) ? point_distance(_s.x, _s.y, _pl.x, _pl.y) : 0;
            return st_result(_without > 95 && _with < _without - 20, "WITHOUT M: " + string(round(_without)) + " PX AWAY; WITH M: " + string(round(_with)));
        } },
        { name : "\\ AND /: DIAGONAL LASERS 45 DEGREES EITHER SIDE; \\ RICOCHETS", run : function()
        {
            st_board([]);
            var _a = st_fire("KEY_BACKSLASH", 0), _b = st_fire("KEY_SLASH", 0);
            var _da = _a[0].shot.dir, _db = _b[0].shot.dir, _bn = _a[0].shot.beam_bounces;
            return st_result(_da == -DIAG_ANGLE && _db == DIAG_ANGLE && _bn == BEAM_BOUNCES, "AIM RIGHT: \\ AT " + string(_da) + " (DOWN-RIGHT), / AT " + string(_db) + " (UP-RIGHT), \\ BOUNCES " + string(_bn));
        } },
        { name : "X-FACTOR (\\ + /): EITHER FIRES THE CROSS THROUGH YOU", run : function()
        {
            st_board([["KEY_BACKSLASH", "KEY_BACKSLASH"], ["KEY_SLASH", "KEY_SLASH"]]);
            var _a = st_dummy(-30, -30 + SHOT_ORIGIN_LIFT + 6), _b = st_dummy(30, 30 + SHOT_ORIGIN_LIFT - 4);
            var _s = st_fire("KEY_SLASH", 90);
            st_step(1);
            var _arms = (array_length(_s) > 0 && instance_exists(_s[0])) ? array_length(_s[0].shot.beam_pts) : 0;
            return st_result(_arms == 4 && st_lost(_a) > 0 && st_lost(_b) > 0, "ARMS " + string(_arms) + ", HIT UP-LEFT " + string(st_lost(_a) > 0) + " AND DOWN-RIGHT " + string(st_lost(_b) > 0));
        } },
        { name : "! (LEFT SHIFT, THEN 1): TYPED AS AN ALERT SHOCKWAVE", run : function()
        {
            st_board([["KEY_LSHIFT", "KEY_LSHIFT"], ["KEY_1", "KEY_Z"]]);
            var _bang = array_length(st_events(st_sim(), "shot", "SHIFT_BANG"));
            st_board([["KEY_LSHIFT", "KEY_LSHIFT"], ["KEY_1", "KEY_X"]]);
            var _apart = array_length(st_events(st_sim(), "shot", "SHIFT_BANG"));
            var _d = st_dummy(0, -30);
            var _s = st_fire("SHIFT_BANG");
            var _crit = _s[0].shot.crit;
            st_step(2);
            return st_result(_bang == 1 && _apart == 0 && _crit && _d.status_has("fear") && _d.state == ENEMY_STATE.STUNNED,
                "! TYPED " + string(_bang) + " (1 NOT RIGHT AFTER SHIFT: " + string(_apart) + "), CRIT " + string(_crit) + ", STUNNED AND FRIGHTENED " + string(_d.status_has("fear")));
        } },
        { name : "* (LEFT SHIFT, THEN 8): TYPED AS AN EIGHT-WAY STAR", run : function()
        {
            st_board([["KEY_LSHIFT", "KEY_LSHIFT"], ["KEY_8", "KEY_Z"]]);
            var _star = array_length(st_events(st_sim(), "shot", "SHIFT_STAR"));
            var _s = st_fire("SHIFT_STAR");
            return st_result(_star == 1 && array_length(_s) == STAR_COUNT, "* TYPED " + string(_star) + ", SHOTS " + string(array_length(_s)));
        } },
        { name : "? (LEFT SHIFT, THEN /): A WILDCARD ROLL LANDS", run : function()
        {
            st_board([["KEY_LSHIFT", "KEY_LSHIFT"], ["KEY_SLASH", "KEY_Z"]]);
            var _q = array_length(st_events(st_sim(), "shot", "SHIFT_QUESTION"));
            var _d = st_dummy(0, -40);
            var _s = st_fire("SHIFT_QUESTION");
            var _roll = _s[0].shot.wild;
            st_step(20);
            var _landed = (_roll == "plant") ? instance_number(obj_potted_plant) == 1 : (instance_exists(_d) && _d.status_has(_roll));
            return st_result(_q == 1 && _landed, "? TYPED " + string(_q) + ", ROLLED " + string_upper(_roll) + ", LANDED " + string(_landed));
        } },
        { name : "? WILDCARD: CAN MIMIC A STASHED KEY", run : function()
        {
            st_board([]);
            array_push(obj_game.run.stash, { key : "KEY_I", tier : 1 });
            var _mim = false;
            repeat (40)
            {
                with (obj_shot) instance_destroy();
                st_fire("SHIFT_QUESTION");
                if (st_shots("KEY_I") > 0) { _mim = true; break; }
            }
            return st_result(_mim, "MIMICKED I FROM THE STASH " + string(_mim));
        } },
        { name : "STATUSES: BURN AND POISON TICK, FREEZE HALTS, CHARM FIGHTS MACHINES", run : function()
        {
            st_board([]);
            var _a = st_dummy(-40, -40), _b = st_dummy(40, -40), _c = st_dummy(0, -80), _e = st_dummy(0, -92);
            _a.status_add("burn", 120); _b.status_add("poison", 120); _c.status_add("charm", 120);
            st_step(60);
            var _fr = st_dummy(0, -140); _fr.status_add("freeze", 60);
            return st_result(st_lost(_a) > 0 && st_lost(_b) > 0 && st_lost(_e) > 0 && _fr.status_halted() && !_c.can_attack(),
                "BURN -" + string(st_lost(_a)) + ", POISON -" + string(st_lost(_b)) + ", CHARMED ONE HIT ITS NEIGHBOUR -" + string(st_lost(_e)) + ", FROZEN HALTED " + string(_fr.status_halted()));
        } },

        // ================================================================== Part 3: the rail
        { name : "RAIL KEYS FIT ONLY ROW 5 SOCKETS", run : function()
        {
            var _list = keycap_list();
            var _bad = "";
            for (var i = 0; i < array_length(_list); i++)
            {
                if (_list[i].kind != KEY_KIND.RAIL) continue;
                for (var s = 0; s < array_length(board_sockets()); s++) if (board_fits(_list[i].id, s) && board_socket(s).row != BOARD_ROWS - 1) _bad += _list[i].label + " ";
            }
            return st_result(_bad == "", (_bad == "") ? "EVERY RAIL KEY FITS ONLY ROW 5" : "FITS ELSEWHERE: " + _bad);
        } },
        { name : "WIN: A FLOOR STARTS WITH A PICK OF THREE FREE KEYCAPS", run : function()
        {
            st_board([["KEY_WIN", "KEY_WIN"]]);
            var _room = obj_game.run.floor_room;
            obj_game.floor_begin();
            obj_game.run.floor_room = _room;
            var _c = instance_find(obj_choice, 0);
            var _n = (_c != noone) ? array_length(_c.options) : 0;
            var _got = false;
            if (_c != noone) { var _k = _c.options[0]; _c.take(0); _got = run_has_key(_k); }
            return st_result(_n == WIN_CHOICES && _got, "CHOICES " + string(_n) + ", TOOK THE FIRST " + string(_got));
        } },
        { name : "LEFT ALT: HEAT VENTS FASTER WHILE NOT FIRING", run : function()
        {
            var _pl = st_pl();
            st_board([]);
            _pl.heat = 50; _pl.carriage.idle_frames = 999;
            with (_pl) event_perform(ev_step, ev_step_normal);
            var _plain = 50 - _pl.heat;
            st_board([["KEY_LALT", "KEY_LALT"]]);
            _pl.heat = 50; _pl.carriage.idle_frames = 999;
            with (_pl) event_perform(ev_step, ev_step_normal);
            var _alt = 50 - _pl.heat;
            return st_result(_plain > 0 && abs(_alt - _plain * ALT_IDLE_VENT_MULT) < 0.001, "VENT PER FRAME " + string(_plain) + " -> " + string(_alt));
        } },
        { name : "SPACE: KEYS ABOVE IT GET AREA AND KNOCKBACK; PRESS: CLEARS BULLETS", run : function()
        {
            var _pl = st_pl();
            st_board([["KEY_SPACE", "KEY_SPACE"], ["KEY_P", "KEY_C"]]);
            var _ev = st_events(st_sim(), "shot", "KEY_P");
            var _area = array_length(_ev) > 0 && array_contains(_ev[0].extra_tags, "AREA_UP");
            var _s = st_fire("KEY_P", 90, { extra_tags : ["AREA_UP"] });
            var _ar = _s[0].shot.area, _kn = _s[0].shot.knock;
            bullet_fire(_pl.x + 30, _pl.y - 30, 270);
            bullet_fire(_pl.x - 30, _pl.y - 30, 270);
            var _b0 = instance_number(obj_enemy_bullet);
            var _ok = _pl.space_slam();
            var _b1 = instance_number(obj_enemy_bullet);
            var _again = _pl.space_slam();
            return st_result(_area && _ar == SPACE_AREA_MULT && _kn == SPACE_KNOCK_MULT && _b0 >= 2 && _ok && _b1 == 0 && !_again,
                "P ABOVE SPACE: AREA X" + string(_ar) + ", KNOCK X" + string(_kn) + "; SLAM CLEARED " + string(_b0) + " BULLETS, COOLDOWN BLOCKS A SECOND " + string(!_again));
        } },
        { name : "ALTGR: KEYS ABOVE IT ALSO BURN", run : function()
        {
            st_board([["KEY_RALT", "KEY_RALT"], ["KEY_P", "KEY_PERIOD"]]);
            var _ev = st_events(st_sim(), "shot", "KEY_P");
            var _tag = array_length(_ev) > 0 && array_contains(_ev[0].extra_tags, "BURN");
            var _d = st_dummy(0, -40);
            st_fire("KEY_P", 90, { extra_tags : ["BURN"] });
            st_step(20);
            return st_result(_tag && _d.status_has("burn"), "P ABOVE ALTGR GETS BURN " + string(_tag) + ", TARGET BURNS " + string(_d.status_has("burn")));
        } },
        { name : "MENU: A KEYCAP PICKUP OFFERS A CHOICE OF TWO", run : function()
        {
            var _pl = st_pl();
            st_board([["KEY_MENU", "KEY_MENU"]]);
            var _p = instance_create_depth(_pl.x, _pl.y, 0, obj_pickup_keycap, { key : "KEY_J", tier : 1 });
            with (_p) event_perform(ev_step, ev_step_normal);
            var _c = instance_find(obj_choice, 0);
            var _ok = _c != noone && array_length(_c.options) == MENU_CHOICES && _c.options[0] == "KEY_J" && !instance_exists(_p);
            if (instance_exists(_p)) instance_destroy(_p);
            return st_result(_ok, (_c != noone) ? "OFFERED " + string(array_length(_c.options)) + ", FIRST J " + string(_c.options[0] == "KEY_J") : "NO CHOICE OPENED");
        } },
        { name : "CTRL, ALT, FN: SHORTCUTS NEED THEM ON THE BOARD; ONE SHORT NAMES THE KEY", run : function()
        {
            st_board([["KEY_Z", "KEY_Z"]]);
            var _miss = shortcut_missing("SC_UNDO");
            var _off = shortcut_active("SC_UNDO");
            st_board([["KEY_Z", "KEY_Z"], ["KEY_RCTRL", "KEY_RCTRL"]]);
            var _on = shortcut_active("SC_UNDO");
            st_board([["KEY_FN", "KEY_FN"], ["KEY_A", "KEY_A"]]);
            var _steer = shortcut_active("SC_STEERING");
            return st_result(!_off && array_length(_miss) == 1 && _miss[0] == "CTRL" && _on && _steer,
                "Z ALONE: NEEDS " + ((array_length(_miss) > 0) ? _miss[0] : "?") + "; RIGHT CTRL WORKS " + string(_on) + "; FN + A STEERS " + string(_steer));
        } },

        // ================================================================== Part 4: shortcuts
        { name : "SHORTCUT CARD: SHOWN THE FIRST TIME ONE TURNS ON", run : function()
        {
            st_board([["KEY_LCTRL", "KEY_LCTRL"], ["KEY_Z", "KEY_Z"]]);
            var _q = obj_hud.card_queue;
            var _n0 = array_length(_q);
            shortcut_check_new();
            shortcut_check_new();
            var _n1 = array_length(obj_hud.card_queue);
            var _last = (_n1 > 0) ? obj_hud.card_queue[_n1 - 1] : {};
            var _ok = _n1 == _n0 + 1 && (_last[$ "shortcut"] ?? "") == "SC_UNDO";
            if (_n1 > _n0) array_resize(obj_hud.card_queue, _n0);
            return st_result(_ok, "CARDS ADDED " + string(_n1 - _n0) + " (ONCE ONLY)");
        } },
        { name : "CTRL+Z: A LETHAL HIT REWINDS POSITION, HEAT AND COOLDOWNS", run : function()
        {
            var _pl = st_pl();
            st_board([["KEY_LCTRL", "KEY_LCTRL"], ["KEY_Z", "KEY_Z"]]);
            var _x0 = _pl.x;
            _pl.heat = 30; _pl.dash_cd = 0;
            repeat (60) shortcut_step(_pl, false);
            _pl.x += 30; _pl.heat = 100; _pl.overclocked = true; _pl.dash_cd = 50;
            _pl.take_hit(false);
            var _ok = !instance_exists(obj_crash) && _pl.x == _x0 && _pl.heat == 30 && _pl.dash_cd == 0;
            _pl.heat = 100; _pl.overclocked = true; _pl.invuln = 0;
            repeat (10) shortcut_step(_pl, false);
            _pl.take_hit(false);
            return st_result(_ok && instance_exists(obj_crash), "UNDONE " + string(_ok) + " (HEAT " + string(30) + "), SECOND LETHAL HIT THIS FLOOR CRASHES " + string(instance_exists(obj_crash)));
        } },
        { name : "CTRL+C, CTRL+V: EVERY 10TH SHOT COPIED, PASTED AS FIVE", run : function()
        {
            st_board([["KEY_LCTRL", "KEY_LCTRL"], ["KEY_C", "KEY_C"], ["KEY_V", "KEY_V"]]);
            repeat (COPY_EVERY - 1) st_fire("KEY_P");
            var _before = shortcut_state().copied == undefined;
            st_fire("KEY_P");
            var _copied = shortcut_state().copied != undefined;
            var _n0 = st_shots("KEY_P");
            st_fire("KEY_P");
            var _added = st_shots("KEY_P") - _n0;
            return st_result(_before && _copied && _added == 1 + PASTE_COUNT, "COPIED ON SHOT 10 " + string(_copied) + ", SHOT 11 ADDED " + string(_added) + " SHOTS");
        } },
        { name : "BOTH CTRLS: CTRL SHORTCUTS TRIGGER TWICE AS OFTEN", run : function()
        {
            st_board([["KEY_LCTRL", "KEY_LCTRL"], ["KEY_RCTRL", "KEY_RCTRL"], ["KEY_C", "KEY_C"], ["KEY_V", "KEY_V"], ["KEY_Z", "KEY_Z"]]);
            repeat (COPY_EVERY / 2) st_fire("KEY_P");
            return st_result(shortcut_state().copied != undefined && shortcut_floor_limit() == 2, "COPIED AFTER " + string(COPY_EVERY / 2) + " SHOTS, UNDO " + string(shortcut_floor_limit()) + " TIMES PER FLOOR");
        } },
        { name : "CTRL+X: CLOSE OR CUTTING HITS SLICE A CHUNK, DROP PICKUPS", run : function()
        {
            st_board([["KEY_LCTRL", "KEY_LCTRL"], ["KEY_X", "KEY_X"]]);
            var _d = st_dummy(0, -20);
            var _s = st_fire("KEY_X");
            var _dmg = _s[0].shot.damage;
            st_step(2);
            var _chunk = st_lost(_d) - _dmg;
            var _drops = 0;
            repeat (40) { var _e = st_dummy(0, -60); shortcut_cut(_e); }
            _drops = instance_number(obj_pickup_buff);
            var _p = instance_find(obj_pickup_buff, 0);
            var _pl = st_pl(); _pl.heat = 50;
            if (_p != noone) { _p.kind = "coolant"; _p.x = _pl.x; _p.y = _pl.y; with (_p) event_perform(ev_step, ev_step_normal); }
            return st_result(_chunk >= 1000 * CUT_CHUNK - 0.01 && _drops > 0 && _pl.heat == 50 - COOLANT_VENT, "CHUNK " + string(_chunk) + ", PICKUPS FROM 40 CUTS " + string(_drops) + ", COOLANT VENTS TO " + string(_pl.heat));
        } },
        { name : "CTRL+F: MARKS ON HIT, LATER SHOTS CURVE TO THE MARK", run : function()
        {
            var _pl = st_pl();
            st_board([["KEY_LCTRL", "KEY_LCTRL"], ["KEY_F", "KEY_F"]]);
            var _d = st_dummy(0, -60);
            st_fire("KEY_P");
            st_step(20);
            var _lost = st_lost(_d);
            var _marked = _pl.mark_target == _d;
            st_fire("KEY_P", 50);
            st_step(40);
            return st_result(_marked && st_lost(_d) > _lost, "MARKED " + string(_marked) + ", A SHOT FIRED 40 DEGREES OFF STILL HIT " + string(st_lost(_d) > _lost));
        } },
        { name : "CTRL+A: SIZE AND AREA X2.5", run : function()
        {
            st_board([]);
            var _a = st_fire("KEY_P")[0].shot.size;
            st_board([["KEY_LCTRL", "KEY_LCTRL"], ["KEY_A", "KEY_A"]]);
            var _s = st_fire("KEY_P")[0].shot;
            return st_result(abs(_s.size - _a * SELECT_ALL_MULT) < 0.001 && _s.area == SELECT_ALL_MULT, "SIZE " + string(_a) + " -> " + string(_s.size) + ", AREA X" + string(_s.area));
        } },
        { name : "CTRL+S: RETURNS SAVE HEAT; THE FIRST TIP INTO OVERCLOCK LOADS IT", run : function()
        {
            var _pl = st_pl();
            st_board([["KEY_LCTRL", "KEY_LCTRL"], ["KEY_S", "KEY_S"]]);
            _pl.heat = 40;
            shortcut_on_return(_pl.carriage);
            _pl.heat = 90; _pl.invuln = 0;
            _pl.take_hit(false);
            var _load = _pl.heat;
            _pl.heat = 90; _pl.invuln = 0;
            _pl.take_hit(false);
            return st_result(_load == 40 && _pl.heat >= HEAT_OVERCLOCK, "TIPPED AT 90: LOADED " + string(_load) + "; SECOND TIME THIS FLOOR: " + string(_pl.heat));
        } },
        { name : "CTRL+P: EACH RETURN PRINTS COPIES OF THE LAST SHOT", run : function()
        {
            var _pl = st_pl();
            st_board([["KEY_LCTRL", "KEY_LCTRL"], ["KEY_P", "KEY_P"]]);
            var _s = st_fire("KEY_B");
            _pl.carriage.last_shot = _s[0];
            var _n0 = st_shots("KEY_B");
            shortcut_on_return(_pl.carriage);
            return st_result(st_shots("KEY_B") - _n0 == PRINT_COPIES, "PRINTED " + string(st_shots("KEY_B") - _n0) + " COPIES OF B");
        } },
        { name : "ALT+TAB: SWITCHING AIM SPEEDS COOLDOWNS AND VENTING", run : function()
        {
            var _pl = st_pl();
            st_board([["KEY_LALT", "KEY_LALT"], ["KEY_TAB", "KEY_TAB"]]);
            var _c = _pl.carriage;
            _c.aiming = true; _c.aim_dir = 90;
            shortcut_step(_pl, false);
            _c.aim_dir = 0; _pl.dash_cd = 100;
            shortcut_step(_pl, false);
            var _w = shortcut_state().alt_tab_t;
            return st_result(_w > 0 && _pl.dash_cd == 100 - (ALT_TAB_MULT - 1), "WINDOW " + string(_w) + " FRAMES, DASH COOLDOWN 100 -> " + string(_pl.dash_cd) + " IN ONE FRAME");
        } },
        { name : "ALT+F4: DELETES NON-BOSS MACHINES FOR A HEAVY HEAT COST", run : function()
        {
            var _pl = st_pl();
            st_board([["KEY_LALT", "KEY_LALT"], ["KEY_FN", "KEY_FN"], ["KEY_4", "KEY_4"]]);
            var _a = st_dummy(0, -40), _b = st_dummy(30, -60), _boss = st_dummy(-30, -60);
            _boss.boss = true;
            var _n = shortcut_force_quit(_pl);
            return st_result(_n == 2 && _a.state == ENEMY_STATE.DEAD && _b.state == ENEMY_STATE.DEAD && _boss.state != ENEMY_STATE.DEAD && _pl.heat == FORCE_QUIT_HEAT,
                "DELETED " + string(_n) + ", BOSS SPARED " + string(_boss.state != ENEMY_STATE.DEAD) + ", HEAT +" + string(_pl.heat));
        } },
        { name : "SHIFT+DELETE: NO DEATH HAZARDS, A PERMANENT DAMAGE BONUS", run : function()
        {
            var _pl = st_pl();
            st_board([]);
            var _p1 = st_track(instance_create_depth(_pl.x, _pl.y - 60, 0, obj_jamming_printer));
            var _n0 = instance_number(obj_puddle);
            combat_damage_enemy(_p1, 9999);
            var _plain = instance_number(obj_puddle) - _n0;
            st_board([["KEY_LSHIFT", "KEY_LSHIFT"], ["KEY_FN", "KEY_FN"], ["KEY_BACKSPACE", "KEY_BACKSPACE"]]);
            var _p2 = st_track(instance_create_depth(_pl.x + 30, _pl.y - 60, 0, obj_jamming_printer));
            _n0 = instance_number(obj_puddle);
            combat_damage_enemy(_p2, 9999);
            var _erased = instance_number(obj_puddle) - _n0;
            var _bonus = shortcut_state().erasure;
            var _dmg = st_fire("KEY_P")[0].shot.damage;
            var _base = SHOT_DAMAGE * keycap_get("KEY_P").stats.damage;
            return st_result(_plain == 1 && _erased == 0 && _bonus == ERASURE_BONUS && abs(_dmg - _base * (1 + ERASURE_BONUS)) < 0.001,
                "INK PUDDLE WITHOUT " + string(_plain) + ", WITH " + string(_erased) + "; BONUS +" + string(_bonus * 100) + "%");
        } },
        { name : "STEERING (FN + W): SHOTS BEND TOWARD THE UP QUADRANT", run : function()
        {
            st_board([]);
            var _d = st_dummy(0, -90 + SHOT_ORIGIN_LIFT);
            st_fire("KEY_G", 45);
            st_step(60);
            var _without = st_lost(_d);
            with (obj_shot) instance_destroy();
            st_board([["KEY_FN", "KEY_FN"], ["KEY_W", "KEY_W"]]);
            st_fire("KEY_G", 45);
            st_step(80);
            return st_result(_without == 0 && st_lost(_d) > 0, "MACHINE STRAIGHT UP, FIRED G UP-RIGHT: STRAIGHT SHOT HIT " + string(_without > 0) + ", STEERED SHOT HIT " + string(st_lost(_d) > 0));
        } },
        { name : "Q+W+E+R: A TELEGRAPHED ORBITAL STRIKE", run : function()
        {
            var _pl = st_pl();
            st_board([["KEY_Q", "KEY_Q"], ["KEY_W", "KEY_W"], ["KEY_E", "KEY_E"], ["KEY_R", "KEY_R"]]);
            var _d = st_dummy(0, -50);
            shortcut_state().moba_t = 1;
            shortcut_step(_pl, false);
            var _warn = instance_number(obj_orbital_strike) == 1;
            st_step(MOBA_WARN_FRAMES - 1);
            var _early = st_lost(_d);
            st_step(2);
            return st_result(_warn && _early == 0 && st_lost(_d) >= MOBA_DAMAGE, "WARNING RING " + string(_warn) + ", NO DAMAGE DURING THE WARNING " + string(_early == 0) + ", THEN -" + string(st_lost(_d)));
        } },
        { name : "TASK MANAGER: ONCE PER RUN, CLEARS THE SCREEN", run : function()
        {
            var _pl = st_pl();
            st_board([["KEY_LCTRL", "KEY_LCTRL"], ["KEY_LALT", "KEY_LALT"], ["KEY_FN", "KEY_FN"], ["KEY_BACKSPACE", "KEY_BACKSPACE"]]);
            var _a = st_dummy(0, -40), _b = st_dummy(40, -40);
            bullet_fire(_pl.x, _pl.y - 60, 270);
            var _ok = shortcut_task_manager(_pl);
            var _second = shortcut_task_manager(_pl);
            return st_result(_ok && !_second && _a.state == ENEMY_STATE.DEAD && _b.state == ENEMY_STATE.DEAD && instance_number(obj_enemy_bullet) == 0,
                "CLEARED " + string(_ok) + ", SECOND USE REFUSED " + string(!_second));
        } },

        // ================================================================== Part 5: scrap, kiosk, copier
        { name : "SCRAP: MACHINES AND SMALL PROPS DROP IT; DESKS DO NOT BREAK", run : function()
        {
            var _pl = st_pl();
            st_board([]);
            var _d = st_dummy(0, -40, 1);
            combat_damage_enemy(_d, 5);
            var _m = instance_number(obj_scrap);
            var _chair = st_track(instance_create_depth(_pl.x + 30, _pl.y - 40, 0, obj_prop_chair));
            var _desk = st_track(instance_create_depth(_pl.x - 30, _pl.y - 40, 0, obj_prop_desk));
            prop_hit(_chair, PROP_HP / 2);
            var _alive = instance_exists(_chair);
            prop_hit(_chair, PROP_HP);
            var _p = instance_number(obj_scrap) - _m;
            prop_hit(_desk, 999);
            var _scr = instance_find(obj_scrap, 0);
            var _s0 = obj_game.run.scrap;
            if (_scr != noone) { _scr.x = _pl.x; _scr.y = _pl.y - 4; with (_scr) event_perform(ev_step, ev_step_normal); }
            return st_result(_m >= SCRAP_MIN && _alive && !instance_exists(_chair) && _p >= SCRAP_PROP_MIN && instance_exists(_desk) && obj_game.run.scrap == _s0 + 1,
                "MACHINE DROPPED " + string(_m) + ", CHAIR TOOK TWO HITS AND DROPPED " + string(_p) + ", DESK STANDS " + string(instance_exists(_desk)) + ", PICKED UP " + string(obj_game.run.scrap - _s0));
        } },
        { name : "SHOTS SMASH SMALL PROPS", run : function()
        {
            var _pl = st_pl();
            st_board([]);
            var _chair = st_track(instance_create_depth(_pl.x, _pl.y - 40, 0, obj_prop_chair));
            repeat (6) { st_fire("KEY_P"); st_step(25); }
            var _scrap = instance_number(obj_scrap) + obj_game.run.scrap;     // dropped, or already picked up
            return st_result(!instance_exists(_chair) && _scrap > 0, "CHAIR BROKEN " + string(!instance_exists(_chair)) + ", SCRAP " + string(_scrap));
        } },
        { name : "KIOSK: BUY (NEEDS SCRAP), REROLL AT A RISING PRICE, UPGRADE A TIER", run : function()
        {
            st_board([["KEY_P", "KEY_P"]]);
            var _offer = kiosk_roll_offer();
            var _broke = kiosk_buy(_offer[0]) == undefined;
            obj_game.run.scrap = 100;
            var _price = kiosk_price(_offer[0].tier);
            var _res = kiosk_buy(_offer[0]);
            var _bought = _res != undefined && run_has_key(_offer[0].key) && obj_game.run.scrap == 100 - _price;
            var _r1 = kiosk_reroll_price();
            kiosk_reroll();
            var _r2 = kiosk_reroll_price();
            var _s0 = obj_game.run.scrap;
            var _ups = kiosk_upgradable();
            var _u = undefined;
            for (var i = 0; i < array_length(_ups); i++) if (_ups[i].key == "KEY_P") _u = _ups[i];
            var _up = (_u != undefined) ? kiosk_upgrade(_u) : undefined;
            var _tier = board_slot(board_find_key("KEY_P")).tier;
            return st_result(_broke && _bought && _r2 == _r1 + KIOSK_REROLL_STEP && _up != undefined && _tier == 2 && obj_game.run.scrap == _s0 - kiosk_upgrade_price(1),
                "BROKE REFUSED " + string(_broke) + ", BOUGHT " + string(_bought) + ", REROLL " + string(_r1) + " -> " + string(_r2) + ", P TIER " + string(_tier));
        } },
        { name : "COPIER: A COPY (MAYBE JAMMED) GOES TO THE STASH; JAMS CLEAR AFTER A FIGHT", run : function()
        {
            st_board([["KEY_P", "KEY_P"]]);
            var _c = copier_candidates();
            var _r = copier_copy(_c[0], 0.01);
            var _again = array_length(copier_candidates());
            board_place(board_home_socket("KEY_O"), "KEY_P", 1, true, true);
            obj_game.run.stash = [];
            var _jam_shots = array_length(st_events(st_sim(), "shot", "KEY_P"));
            board_unjam();
            var _fixed_shots = array_length(st_events(st_sim(), "shot", "KEY_P"));
            st_board([["KEY_B", "KEY_B"]]);
            var _r2 = copier_copy(copier_candidates()[0], 0.99);
            return st_result(_r.jammed && !_r2.jammed && _again == 0 && _jam_shots == 1 && _fixed_shots == 2,
                "ROLL 0.01 JAMMED " + string(_r.jammed) + ", ROLL 0.99 JAMMED " + string(_r2.jammed) + "; P SHOTS WHILE JAMMED " + string(_jam_shots) + ", AFTER " + string(_fixed_shots));
        } },
        { name : "TEST OFFICE: ONE KIOSK AND ONE COPIER", run : function()
        {
            return st_result(room != rm_test_office || (instance_number(obj_kiosk) == 1 && instance_number(obj_copier) == 1),
                "ROOM " + room_get_name(room) + ": KIOSKS " + string(instance_number(obj_kiosk)) + ", COPIERS " + string(instance_number(obj_copier)));
        } },
    ];
    return tests;
}

/// Run every test. Returns [{ name, pass, detail }]; each result also goes to the output log.
function selftest_run_all()
{
    var _results = [];
    var _pl = instance_find(obj_player, 0);
    if (_pl == noone)
    {
        show_debug_message("SELFTEST: no player in the room, cannot run");
        return _results;
    }
    var _board = variable_clone(obj_game.run.board);
    var _stash = variable_clone(obj_game.run.stash);
    var _cap = variable_clone(obj_game.run.capacitor);
    var _sc = variable_struct_exists(obj_game.run, "sc") ? obj_game.run.sc : undefined;
    var _scrap = obj_game.run.scrap, _rerolls = obj_game.run.kiosk_rerolls;
    var _cards = variable_clone(obj_hud.card_queue);
    var _heat = _pl.heat;
    var _saved = st_player_save();
    // Park the room's own machines while the tests run, so they neither move nor get hit.
    var _parked = [];
    with (obj_enemy_parent) array_push(_parked, id);
    for (var i = 0; i < array_length(_parked); i++) instance_deactivate_object(_parked[i]);
    obj_game.st_spawned = [];
    var _tests = selftest_list();
    var _day4 = selftest_list_day4();
    var _day5 = selftest_list_day5();
    var _all = [];
    for (var i = 0; i < array_length(_tests); i++) array_push(_all, _tests[i]);
    for (var i = 0; i < array_length(_day4); i++) array_push(_all, _day4[i]);
    for (var i = 0; i < array_length(_day5); i++) array_push(_all, _day5[i]);
    _tests = _all;
    var _passed = 0;
    for (var i = 0; i < array_length(_tests); i++)
    {
        st_world_reset();
        var _r = _tests[i].run();
        st_world_clean();
        st_player_load(_saved);
        array_push(_results, { name : _tests[i].name, pass : _r.pass, detail : _r.detail });
        if (_r.pass) _passed++;
        show_debug_message("SELFTEST " + (_r.pass ? "PASS" : "FAIL") + " | " + _tests[i].name + " | " + _r.detail);
    }
    show_debug_message("SELFTEST DONE " + string(_passed) + " / " + string(array_length(_tests)) + " PASSED");
    obj_game.run.board = _board;
    obj_game.run.stash = _stash;
    obj_game.run.capacitor = _cap;
    if (_sc == undefined) { if (variable_struct_exists(obj_game.run, "sc")) variable_struct_remove(obj_game.run, "sc"); }
    else obj_game.run.sc = _sc;
    obj_game.run.scrap = _scrap;
    obj_game.run.kiosk_rerolls = _rerolls;
    obj_hud.card_queue = _cards;
    with (obj_keystroke) callouts = [];
    for (var i = 0; i < array_length(_parked); i++) instance_activate_object(_parked[i]);
    st_player_load(_saved);
    _pl.heat = _heat;
    _pl.overclocked = (_heat >= HEAT_OVERCLOCK);
    return _results;
}


// ====================================================================== floors, destructibles, the run, bosses
function selftest_list_day5()
{
    static tests = [
        { name : "FLOOR GEN (BSP): 60 SEEDS PER FLOOR, ALL ZONES REACHABLE, EVERY POINT OF INTEREST, ELEVATOR FARTHEST", run : function()
        {
            var _bad = 0, _tries = 0, _n = 0, _zmin = 99, _zmax = 0, _why = "", _far = 0, _dead = 0, _fallback = 0;
            for (var f = 1; f <= FLOOR_LAST; f++)
            {
                for (var sd = 0; sd < 60; sd++)
                {
                    var _p = floorgen_plan(sd * 7919 + f, f);
                    _n++;
                    _tries += _p.tries;
                    if (!_p.ok) { _bad++; _why = _p.why; continue; }
                    var _nz = array_length(_p.zones);
                    _zmin = min(_zmin, _nz); _zmax = max(_zmax, _nz);
                    if (_p.kiosk == undefined || _p.copier == undefined || _p.vault == undefined || _p.elevator == undefined || _p.start == undefined) { _bad++; _why = "MISSING POI"; }
                    var _md = 0, _ed = -1, _st = 0;
                    for (var i = 0; i < _nz; i++)
                    {
                        var Z = _p.zones[i];
                        _md = max(_md, Z.dist);
                        if (Z.elevator) _ed = Z.dist;
                        if (Z.start) _st++;
                    }
                    if (_ed == _md && _st == 1) _far++;
                    _dead += _p.dead_ends;
                }
            }
            var _b = floorgen_plan(4242, BOSS_FLOOR);
            var _a = floorgen_plan(4242, 3), _a2 = floorgen_plan(4242, 3);
            var _same = array_equals(_a.cells, _a2.cells) && array_length(_a.props) == array_length(_a2.props);
            return st_result(_bad == 0 && _far == _n && _zmin >= ZONES_MIN && _zmax <= ZONES_MAX && _b.ok && _b.kernel != undefined && _same,
                string(_n) + " FLOORS, FAILED " + string(_bad) + (_bad > 0 ? " (" + _why + ")" : "") + ", ZONES " + string(_zmin) + "-" + string(_zmax)
                + ", AVG TRIES " + string_format(_tries / _n, 1, 2) + ", ELEVATOR FARTHEST " + string(_far) + "/" + string(_n)
                + ", SINGLE-DOOR ZONES " + string(_dead) + ", BOSS FLOOR OK " + string(_b.ok) + ", SAME SEED SAME FLOOR " + string(_same));
        } },
        { name : "GLASS: STOPS SHOTS BOTH WAYS UNTIL BROKEN, THEN THE WAY IS OPEN", run : function()
        {
            st_board([]);
            var _pl = st_pl();
            var _g = st_track(instance_create_depth(_pl.x - 8, _pl.y - 56, 0, obj_glass));
            var _hp0 = _g.prop_hp;
            st_fire("KEY_P", 90);
            st_step(30);
            var _stopped = (st_shots() == 0) && instance_exists(_g) && _g.prop_hp < _hp0;
            var _b = bullet_fire(_pl.x, _pl.y - 90, 270, 1);
            var _bullet_stopped = false;
            repeat (40) { if (!instance_exists(_b)) { _bullet_stopped = true; break; } with (_b) event_perform(ev_step, ev_step_normal); }
            var _bpos = instance_exists(_b) ? _b.y : -1;
            var _gx = _g.x + 8, _gy = _g.y + 8;
            repeat (20) if (instance_exists(_g)) prop_hit(_g, 1);
            var _open = !instance_exists(_g) && collision_point(_gx, _gy, obj_solid, false, true) == noone;
            return st_result(_stopped && _bullet_stopped && _open, "PLAYER SHOT STOPPED " + string(_stopped) + " (PANE " + string(_hp0) + " -> "
                + string(instance_exists(_g) ? _g.prop_hp : 0) + "), ENEMY BULLET STOPPED " + string(_bullet_stopped) + ", BROKEN AND OPEN " + string(_open));
        } },
        { name : "GLASS: DASHING INTO IT BREAKS IT", run : function()
        {
            st_board([]);
            var _pl = st_pl();
            var _g = st_track(instance_create_depth(_pl.x + 8, _pl.y - 12, 0, obj_glass));
            _pl.dash_timer = 6; _pl.dash_dx = 4; _pl.dash_dy = 0;
            with (_pl) event_perform(ev_step, ev_step_normal);
            var _broke = !instance_exists(_g);
            return st_result(_broke, "GLASS BROKEN BY THE DASH " + string(_broke));
        } },
        { name : "WATER COOLER: SMASHED, SPILLS A PUDDLE THAT SLOWS EVERYONE", run : function()
        {
            st_board([]);
            var _pl = st_pl();
            var _c = st_track(instance_create_depth(_pl.x, _pl.y + 1, 0, obj_prop_cooler));
            var _d = st_dummy(10, 4);
            _d.knock_mult = 0;
            prop_hit(_c, COOLER_HP);
            var _pd = instance_find(obj_puddle, 0);
            var _ok = !instance_exists(_c) && _pd != noone && _pd.team == "all";
            _pl.slow_timer = 0; _d.slow_timer = 0;
            if (_pd != noone) with (_pd) event_perform(ev_step, ev_step_normal);
            return st_result(_ok && _pl.slow_timer > 0 && _d.slow_timer > 0, "PUDDLE " + string(_ok) + ", INTERN SLOWED " + string(_pl.slow_timer > 0) + ", MACHINE SLOWED " + string(_d.slow_timer > 0));
        } },
        { name : "PRINTER PROP: BURSTS INTO INK (A SLOWING PUDDLE) AND THE SPLASH HURTS MACHINES", run : function()
        {
            st_board([]);
            var _pl = st_pl();
            var _p = st_track(instance_create_depth(_pl.x + 40, _pl.y, 0, obj_prop_printer));
            var _d = st_dummy(46, 8);
            prop_hit(_p, PRINTER_PROP_HP);
            var _pd = instance_find(obj_puddle, 0);
            return st_result(!instance_exists(_p) && _pd != noone && st_lost(_d) >= PRINTER_INK_DAMAGE,
                "BURST " + string(!instance_exists(_p)) + ", INK " + string(_pd != noone) + ", SPLASH -" + string(st_lost(_d)));
        } },
        { name : "ROLLING CHAIR: SHOTS SHOVE IT, A FAST CHAIR HURTS THE MACHINE IT HITS", run : function()
        {
            st_board([]);
            var _pl = st_pl();
            var _c = st_track(instance_create_depth(_pl.x, _pl.y - 30, 0, obj_prop_chair));
            _c.prop_hp = 100;
            var _y0 = _c.y;
            st_fire("KEY_P", 90);
            repeat (20) { st_step(1); with (_c) event_perform(ev_step, ev_step_normal); }
            var _moved = instance_exists(_c) ? _y0 - _c.y : 0;
            var _c2 = st_track(instance_create_depth(_pl.x + 30, _pl.y + 1, 0, obj_prop_chair));
            _c2.prop_hp = 100;
            var _d = st_dummy(60, 0);
            prop_shove(_c2, 0, 4);
            repeat (20) if (instance_exists(_c2)) with (_c2) event_perform(ev_step, ev_step_normal);
            return st_result(_moved > 2 && st_lost(_d) > 0, "SHOVED UP " + string(round(_moved)) + " PX, MACHINE HIT -" + string(st_lost(_d)));
        } },
        { name : "CUBICLE WALLS BREAK AFTER A FEW HITS; SMASHED PROPS DROP SCRAP", run : function()
        {
            st_board([]);
            var _pl = st_pl();
            var _w = st_track(instance_create_depth(_pl.x + 40, _pl.y, 0, obj_prop_partition_v));
            var _desk = st_track(instance_create_depth(_pl.x - 50, _pl.y, 0, obj_prop_desk));
            prop_hit(_w, CUBICLE_HP - 1);
            var _alive = instance_exists(_w);
            prop_hit(_w, 1);
            prop_hit(_desk, 999);
            return st_result(_alive && !instance_exists(_w) && instance_number(obj_scrap) > 0 && instance_exists(_desk),
                "STANDS AFTER " + string(CUBICLE_HP - 1) + " DAMAGE " + string(_alive) + ", BROKEN " + string(!instance_exists(_w))
                + ", SCRAP " + string(instance_number(obj_scrap)) + ", DESK UNBREAKABLE " + string(instance_exists(_desk)));
        } },
        { name : "FORCE QUIT: HOLD 4 FOR HALF A SECOND (RING FILLS), ONCE PER FLOOR", run : function()
        {
            st_board([["KEY_LALT", "KEY_LALT"], ["KEY_FN", "KEY_FN"], ["KEY_4", "KEY_4"]]);
            var _pl = st_pl();
            var _st = shortcut_state();
            obj_game.bot = { held : {}, pressed : {} };
            obj_game.bot.held[$ string(ord("4"))] = true;
            repeat (FORCE_QUIT_HOLD - 1) shortcut_step(_pl, true);
            var _early = floor_uses("SC_FORCE_QUIT");
            var _ring = _st[$ "hold_fq"] ?? 0;
            shortcut_step(_pl, true);
            var _fired = floor_uses("SC_FORCE_QUIT");
            obj_game.bot.held = {};
            shortcut_step(_pl, true);
            obj_game.bot.held[$ string(ord("4"))] = true;
            repeat (FORCE_QUIT_HOLD + 2) shortcut_step(_pl, true);
            var _again = floor_uses("SC_FORCE_QUIT");
            obj_game.bot = undefined;
            return st_result(shortcut_active("SC_FORCE_QUIT") && _early == 0 && _ring == FORCE_QUIT_HOLD - 1 && _fired == 1 && _again == 1,
                "BEFORE " + string(FORCE_QUIT_HOLD) + " FRAMES " + string(_early) + " (RING " + string(_ring) + "), AT " + string(_fired) + ", HELD AGAIN " + string(_again));
        } },
        { name : "TASK MANAGER: HOLD BACKSPACE FOR ONE SECOND, ONCE PER RUN", run : function()
        {
            st_board([["KEY_LCTRL", "KEY_LCTRL"], ["KEY_LALT", "KEY_LALT"], ["KEY_FN", "KEY_FN"], ["KEY_BACKSPACE", "KEY_BACKSPACE"]]);
            var _pl = st_pl();
            var _st = shortcut_state();
            obj_game.bot = { held : {}, pressed : {} };
            obj_game.bot.held[$ string(vk_backspace)] = true;
            repeat (TASK_MANAGER_HOLD - 1) shortcut_step(_pl, true);
            var _early = _st.run_uses[$ "SC_TASK_MANAGER"] ?? 0;
            shortcut_step(_pl, true);
            var _fired = _st.run_uses[$ "SC_TASK_MANAGER"] ?? 0;
            obj_game.bot = undefined;
            return st_result(shortcut_active("SC_TASK_MANAGER") && _early == 0 && _fired == 1, "BEFORE " + string(TASK_MANAGER_HOLD) + " FRAMES " + string(_early) + ", AT " + string(_fired));
        } },
        { name : "COPIER: COSTS SCRAP, THE PRICE RISES WITH EACH COPY", run : function()
        {
            st_board([["KEY_P", "KEY_P"]]);
            obj_game.run.copier_uses = 0;
            var _p0 = copier_price();
            obj_game.run.scrap = 0;
            var _broke = copier_buy({ key : "KEY_P", tier : 1 }, 0.99);
            obj_game.run.scrap = 100;
            var _r = copier_buy({ key : "KEY_P", tier : 1 }, 0.99);
            var _p1 = copier_price();
            var _paid = 100 - obj_game.run.scrap;
            obj_game.run.copier_uses = 0;
            return st_result(_broke == undefined && _r != undefined && _paid == _p0 && _p1 == _p0 + COPIER_PRICE_STEP,
                "FIRST " + string(_p0) + ", BROKE REFUSED " + string(_broke == undefined) + ", PAID " + string(_paid) + ", NEXT " + string(_p1));
        } },
        { name : "? WILDCARD: ABOUT ONE IN FOUR MIMICS A STASHED KEY; WITH NOTHING STASHED, NEVER", run : function()
        {
            st_board([]);
            var _m0 = 0;
            repeat (100) { with (obj_shot) instance_destroy(); st_fire("SHIFT_QUESTION"); if (st_shots("SHIFT_QUESTION") == 0) _m0++; }
            array_push(obj_game.run.stash, { key : "KEY_I", tier : 1 });
            var _m = 0, _n = 400;
            repeat (_n) { with (obj_shot) instance_destroy(); st_fire("SHIFT_QUESTION"); if (st_shots("KEY_I") > 0) _m++; }
            with (obj_shot) instance_destroy();
            var _share = _m / _n;
            return st_result(_m0 == 0 && _share > 0.17 && _share < 0.33, "EMPTY STASH MIMICS " + string(_m0) + ", WITH I STASHED " + string(_m) + "/" + string(_n)
                + " (" + string(round(_share * 100)) + "%)");
        } },
        { name : "ZZZ: THE FIRST HIT ON A SLEEPING MACHINE GETS THE BONUS AND WAKES IT", run : function()
        {
            st_board([]);
            var _d = st_dummy(0, -40);
            _d.status_add("sleep", 600);
            _d.take_damage(10);
            var _first = st_lost(_d);
            var _awake = !_d.status_has("sleep");
            _d.take_damage(10);
            var _second = st_lost(_d) - _first;
            return st_result(_first > 10 && _awake && abs(_second - 10) < 0.01, "FIRST HIT -" + string(_first) + ", AWAKE " + string(_awake) + ", SECOND HIT -" + string(_second));
        } },
        { name : "SERVER JUGGERNAUT: FRONT ARMOUR CUTS DAMAGE FROM THE FRONT, NOT FROM BEHIND", run : function()
        {
            st_board([]);
            var _pl = st_pl();
            var _j = st_track(instance_create_depth(_pl.x, _pl.y - 60, 0, obj_server_juggernaut, { respawns : false }));
            _j.front_dir = 270;     // facing down, toward the intern
            var _h0 = _j.hp;
            _j.take_damage(10, 0, -1);      // a shot travelling up: hits the front
            var _front = _h0 - _j.hp;
            _h0 = _j.hp;
            _j.take_damage(10, 0, 1);       // travelling down: hits the back
            var _back = _h0 - _j.hp;
            return st_result(abs(_front - 10 * JUGG_FRONT_MULT) < 0.01 && abs(_back - 10) < 0.01 && enemy_object("juggernaut") == obj_server_juggernaut,
                "FRONT -" + string(_front) + ", BACK -" + string(_back) + ", IN THE WAVE POOL FROM FLOOR 3 " + string(array_contains(floorgen_pool(3, "server"), "juggernaut")));
        } },
        { name : "KERNEL-11: SEGMENT EMPTIES, SHIELD AND CORES; CORES BREAK, NEXT PHASE; TASK MANAGER TAKES A PHASE; DEFEAT, WIN", run : function()
        {
            st_board([]);
            var _pl = st_pl();
            ini_open(SAVE_FILE);
            var _best = ini_read_real("run", "best_floor", 0), _won = ini_read_real("run", "won", 0);
            ini_close();
            var _k = instance_create_depth(_pl.x, _pl.y - 80, 0, obj_kernel, { arena : [_pl.x - 150, _pl.y - 150, _pl.x + 150, _pl.y + 40] });
            _k.active = true;
            _k.take_damage(KERNEL_HP / 3 + 80);
            var _seg = (_k.hp == _k.hp_max * 2 / 3) && _k.shield;
            var _cores = instance_number(obj_kernel_core);
            var _hp = _k.hp;
            _k.take_damage(50);
            var _blocked = (_k.hp == _hp);
            with (obj_kernel_core) take_damage(KERNEL_CORE_HP * 2);
            with (_k) event_perform(ev_step, ev_step_normal);
            var _p2 = (_k.phase == 2) && !_k.shield;
            _k.lose_phase();
            var _p3 = (_k.phase == 3) && (_k.hp == _k.hp_max / 3);
            _k.take_damage(40);
            var _heat = _k.kheat;
            _k.take_damage(100);
            var _stun = _k.crashed > 0;
            _k.lose_phase();
            var _win = instance_exists(obj_win);
            with (obj_win) instance_destroy();
            ini_open(SAVE_FILE);
            ini_write_real("run", "best_floor", _best); ini_write_real("run", "won", _won);
            ini_close();
            return st_result(_seg && _cores == KERNEL_CORES && _blocked && _p2 && _p3 && _heat > 0 && _stun && _win,
                "SEGMENT 1 -> SHIELD " + string(_seg) + ", CORES " + string(_cores) + ", SHIELD BLOCKS " + string(_blocked) + ", CORES BROKEN -> PHASE 2 " + string(_p2)
                + ", TASK MANAGER -> PHASE 3 " + string(_p3) + ", KERNEL HEAT " + string(round(_heat)) + ", OVERHEATED -> STUNNED " + string(_stun) + ", WIN SCREEN " + string(_win));
        } },
        { name : "VAULT: ONE TIER ABOVE THE FLOOR'S DROPS, AN UNOWNED KEY FIRST; THE VAULT ZONE IS TOUGHER", run : function()
        {
            st_board([["KEY_P", "KEY_P"]]);
            var _pl = st_pl();
            var _f0 = obj_game.run.floor_number;
            obj_game.run.floor_number = 1;
            var _base1 = drop_base_tier();
            obj_game.run.floor_number = 4;
            var _base4 = drop_base_tier();
            obj_game.run.floor_number = 1;
            var _v = st_track(instance_create_depth(_pl.x + 60, _pl.y, 0, obj_vault));
            var _fresh = true;
            repeat (30) if (run_has_key(_v.roll_key())) _fresh = false;
            _v.open_vault();
            var _pk = noone;
            with (obj_pickup_keycap) if (point_distance(x, y, _v.x, _v.y + 14) < 2) _pk = id;
            var _tier = (_pk != noone) ? _pk.tier : -1;
            if (_pk != noone) instance_destroy(_pk);
            var _e = st_track(instance_create_depth(0, 0, 0, obj_encounter, { zone : [_pl.x - 40, _pl.y - 40, _pl.x + 40, _pl.y + 40], pool : ["hound"], tough : true }));
            with (_e) event_perform(ev_step, ev_step_normal);
            var _waves = _e.waves_total;
            obj_game.run.floor_number = _f0;
            instance_destroy(_e);
            return st_result(_base1 == 1 && _base4 == 2 && _fresh && _tier == 2 && _waves == DIFF_WAVES[1] + VAULT_WAVES_BONUS,
                "DROP TIERS FLOOR 1: " + string(_base1) + ", FLOOR 4: " + string(_base4) + "; VAULT ON FLOOR 1 GIVES TIER " + string(_tier) + ", UNOWNED " + string(_fresh)
                + "; VAULT ZONE WAVES " + string(_waves));
        } },
        { name : "BETWEEN FLOORS: SCRAP, BOARD, STASH, TIERS AND RUN CHARGES CARRY; FLOOR CHARGES RESET", run : function()
        {
            st_board([["KEY_P", "KEY_P"]]);
            obj_game.run.scrap = 17;
            array_push(obj_game.run.stash, { key : "KEY_I", tier : 2 });
            var _st = shortcut_state();
            _st.run_uses[$ "SC_TASK_MANAGER"] = 1;
            floor_use("SC_FORCE_QUIT");
            var _room = obj_game.run.floor_room;
            obj_game.floor_begin();
            obj_game.run.floor_room = _room;
            with (obj_choice) instance_destroy();
            var _ok = obj_game.run.scrap == 17 && board_owns("KEY_P") && stash_find_key("KEY_I") >= 0 && stash_state()[stash_find_key("KEY_I")].tier == 2
                && (shortcut_state().run_uses[$ "SC_TASK_MANAGER"] ?? 0) == 1 && floor_uses("SC_FORCE_QUIT") == 0;
            return st_result(_ok, "SCRAP " + string(obj_game.run.scrap) + ", P ON BOARD " + string(board_owns("KEY_P")) + ", TASK MANAGER STILL USED "
                + string(shortcut_state().run_uses[$ "SC_TASK_MANAGER"] ?? 0) + ", FORCE QUIT USES " + string(floor_uses("SC_FORCE_QUIT")) + " (HEAT VENTS ON THE RIDE)");
        } },
    ];
    return tests;
}
