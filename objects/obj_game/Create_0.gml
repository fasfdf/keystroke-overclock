/// obj_game: persistent run controller. Holds run state (board, stash), pauses the world for the board menu
/// and the crash, opens the board menu, and the debug give.
// Only one may exist (guards against re-entering the first room, and room_restart on a crash).
if (instance_number(obj_game) > 1)
{
    instance_destroy();
    exit;
}

randomize();

/// A new run: empty board, empty stash ("Starting state"). _floor: 0 = the tutorial floor.
new_run = function(_floor = 1)
{
    run = {
        seed         : random_get_seed(),
        floor_number : _floor,
        board        : board_new(),    // one slot per socket: { key, tier } (scr_board)
        stash        : [],             // owned keycaps not on the board: { key, tier }
        nkro_seen    : false,          // the N-Key Rollover callout has been shown this run
        pickups      : 0,              // keycaps collected this run (the tutorial counts them)
        capacitor    : {},             // activations per capacitor socket (string index -> count)
        scrap        : 0,              // paperclips: the kiosk's currency
        floor_room   : -1,             // the room floor_begin last ran for
        kiosk_rerolls : 0,             // rerolls bought this floor (the price rises)
        copier_uses  : 0,              // copies made this run (the Copier's price rises)
        seed_override : -1,            // debug SEED: replay this floor seed instead of the run's own
        floor_seed_used : 0,           // the seed the current floor was built from (shown on the pause screen)
        // results (a crash or the win screen)
        time         : 0,              // frames played on floors (not counting pauses and menus)
        kills        : 0,              // machines destroyed
        best_saved   : false,
    };
    // run.sc (shortcut memory) is made on first use by shortcut_state().
};

/// A floor starts (first frame with a player in a new room, and after a restart): once-per-floor uses reset,
/// jammed copies stay jammed until an encounter is cleared, and Win offers its pick of three.
floor_begin = function()
{
    run.floor_room = room;
    run.kiosk_rerolls = 0;
    var _st = shortcut_state();
    _st.floor_uses = {};
    _st.history = [];
    if (board_has_tag("FLOOR_PICK_3") && !instance_exists(obj_choice))
    {
        instance_create_depth(0, 0, -8500, obj_choice, { mode : "win", options : choice_roll_keys(WIN_CHOICES, ""), tier : 1 });
    }
};

/// The essential keys: the tutorial hands these out, and a run that starts on Floor 1
/// (after the tutorial, after skipping it, or after a crash) starts with them.
give_essential_keys = function()
{
    var _kit = ["KEY_ENTER", "KEY_P", "KEY_LSHIFT"];
    for (var i = 0; i < array_length(_kit); i++) if (!run_has_key(_kit[i])) keycap_collect(_kit[i], 1);
    run.pickups = 0;
};

/// The best floor reached, saved (ini, works on the web build). 6 = KERNEL-11's floor; "won" is saved apart.
best_floor = function()
{
    ini_open(SAVE_FILE);
    var _b = ini_read_real("run", "best_floor", 0);
    ini_close();
    return _b;
};
save_best = function(_floor)
{
    ini_open(SAVE_FILE);
    if (_floor > ini_read_real("run", "best_floor", 0)) ini_write_real("run", "best_floor", _floor);
    ini_close();
};

/// The Freight Elevator arrived: the next floor (after floor 5, the boss floor). Heat vents on the ride (the
/// new floor's intern starts cool); board, stash, scrap, tiers and once-per-run charges carry; once-per-floor
/// charges reset in floor_begin.
next_floor = function()
{
    run.floor_number = (run.floor_number >= FLOOR_LAST) ? BOSS_FLOOR : run.floor_number + 1;
    run.floor_room = -1;
    run.seed_override = -1;
    save_best(run.floor_number);
    world_hold = false;
    if (room == rm_floor) room_restart(); else room_goto(rm_floor);
};

/// Load floor _f of this run right now (debug GOTO / SEED / BOSS).
goto_floor = function(_f)
{
    run.floor_number = _f;
    run.floor_room = -1;
    world_hold = false;
    if (room == rm_floor) room_restart(); else room_goto(rm_floor);
};

/// A floor was built (obj_floorgen): the floor number and its name.
floor_arrived = function()
{
    var _f = run.floor_number;
    callout = (_f >= BOSS_FLOOR) ? "TOP FLOOR" : "FLOOR " + string(_f);
    callout_sub = floor_name(_f);
    callout_timer = CALLOUT_FRAMES;
};

/// Crash restart: a fresh run in a fresh copy of the room. Nothing else is persistent, so nothing is left behind.
/// In the tutorial a crash only restarts the tutorial room you are in (obj_tut_floor keeps the checkpoint).
/// Anywhere else the run is over: Floor 1 again, with the three essential keys.
restart_run = function()
{
    if (room == rm_tutorial)
    {
        audio_stop_all();
        debug_typing = false;
        world_hold = false;
        with (obj_tut_floor) retry_room();
        return;
    }
    new_run();
    give_essential_keys();
    audio_stop_all();
    debug_typing = false;
    debug_toast_timer = 0;
    callout_timer = 0;
    world_hold = false;
    if (room == rm_test_office) room_restart(); else room_goto(rm_floor);
};

if (room != rm_menu)
{
    new_run((room == rm_tutorial) ? 0 : 1);
    if (room != rm_tutorial) give_essential_keys();
}

world_hold = false;     // world objects skip their Step while true (world_paused)
world_freeze = 0;       // Esc's Emergency Abort: frames of frozen time left
ui_was_open = false;    // a menu or panel was open at Begin Step (its Esc must not also open the pause screen)
heard_input = false;    // web rule: no sound until the player has pressed something (sfx_* check this)
menu_tick = 0;
board_key = false;      // the board key was pressed this frame (set in Begin Step)
menu_cooldown = 0;      // frames before the menu may reopen (closing and reopening on one key press)

// Debug give: hold the right mouse button, type a keycap label, release. See Step.
debug_typing = false;
debug_buffer = "";
debug_toast = "";
debug_toast_timer = 0;

// Big centre-screen callouts (shortcut unlocks, the floor number)
callout = "";
callout_sub = "SHORTCUT UNLOCKED";
tut = undefined;        // tutorial floor checkpoint (obj_tut_floor): { step, room, board, stash }
callout_timer = 0;

// Settings (saved): fewer, smaller callouts once the player knows the game.
ini_open(SAVE_FILE);
reduced_callouts = ini_read_real("settings", "reduced_callouts", 0) == 1;
ini_close();
set_reduced_callouts = function(_on)
{
    reduced_callouts = _on;
    ini_open(SAVE_FILE);
    ini_write_real("settings", "reduced_callouts", _on ? 1 : 0);
    ini_close();
};
callout_uses = {};      // callout word -> times shown (each is big for its first few uses)
test_fires = 0;         // board menu Test fires (the tutorial asks for one)

// Key self-tests (debug word SELFTEST; or OVERCLOCK_SELFTEST=1 in the environment on desktop)
selftest_results = [];
selftest_timer = 0;
selftest_auto = DEBUG_ENABLED && (os_browser == browser_not_a_browser) && (environment_get_variable("OVERCLOCK_SELFTEST") == "1");
st_spawned = [];        // instances a self-test made (scr_selftest cleans them up)
cull_t = 0;             // culling pass timer (Begin Step, rm_floor only)
// The difficulty runs (desktop only, OVERCLOCK_SIM=1): obj_sim plays scripted zones and logs the numbers.
if (DEBUG_ENABLED && os_browser == browser_not_a_browser && environment_get_variable("OVERCLOCK_SIM") == "1" && !instance_exists(obj_sim))
    instance_create_depth(0, 0, 0, obj_sim);
bot = undefined;        // a scripted player (obj_sim, the difficulty runs): { held, pressed } of keycodes (scr_input)

/// Culling: wake everything near the view, put furniture, pickups and scrap far from it to sleep.
cull_world = function()
{
    var _cam = view_camera[0];
    var _l = camera_get_view_x(_cam) - CULL_MARGIN, _t = camera_get_view_y(_cam) - CULL_MARGIN;
    var _w = VIEW_W + 2 * CULL_MARGIN, _h = VIEW_H + 2 * CULL_MARGIN;
    instance_activate_region(_l, _t, _w, _h, true);
    var _pad = 24;
    with (obj_prop_parent) if (bbox_right < _l - _pad || bbox_left > _l + _w + _pad || bbox_bottom < _t - _pad || bbox_top > _t + _h + _pad) instance_deactivate_object(id);
    with (obj_scrap) if (x < _l - _pad || x > _l + _w + _pad || y < _t - _pad || y > _t + _h + _pad) instance_deactivate_object(id);
    with (obj_pickup_keycap) if (x < _l - _pad || x > _l + _w + _pad || y < _t - _pad || y > _t + _h + _pad) instance_deactivate_object(id);
};