/// obj_tut_floor: the tutorial floor (rm_tutorial). A row of small rooms; each door opens
/// once the player has done what its room teaches. Each step shows a two-line explanation with its keys drawn
/// as keycaps (text: scr_tutorial_text). It hands out the essential keys (Enter, P, Shift) as floor pickups.
/// Dying here restarts only the room you are in: obj_game.tut keeps the checkpoint (step, room, board, stash).
/// Set on creation by obj_tut_spawns: rooms ([{ x0, x1, sx, sy }] in room pixels), gate_cabinet, fight (the
/// fight room's obj_encounter).
steps = tutorial_floor_steps();
txt = tutorial_floor_text();
if (obj_game.tut == undefined)
{
    obj_game.tut = { step : 0, room : 0, board : variable_clone(obj_game.run.board), stash : variable_clone(obj_game.run.stash) };
}
step = obj_game.tut.step;           // the step being taught (index into steps)
cur_room = obj_game.tut.room;       // the room the player has reached
applied = false;                    // progress applied to the fresh room (first Step)
reached_oc = false;                 // the overclock room: 100 Heat reached
done_t = 0;                         // "done" flash after a step
moved = 0;
last_x = 0;
last_y = 0;
ini_open(SAVE_FILE);
skip_ok = ini_read_real("tutorial", "floor_done", 0) == 1;
ini_close();

/// Counters at the start of a step: goals count from here.
start_step = function()
{
    var _pl = instance_find(obj_player, 0);
    base_returns = (_pl != noone) ? _pl.carriage.return_count : 0;
    base_typed = (_pl != noone) ? _pl.carriage.typed_count : 0;
    base_dodges = (_pl != noone) ? _pl.dash_dodges : 0;
    base_tests = obj_game.test_fires;
    reached_oc = false;
    moved = 0;
};
start_step();

/// Has the player done what step _i teaches?
goal_met = function(_i)
{
    var _pl = instance_find(obj_player, 0);
    if (_pl == noone) return false;
    var _c = _pl.carriage;
    switch (steps[_i].id)
    {
        case "move":      return moved >= TUT_MOVE_DISTANCE;
        case "fire":      return !instance_exists(gate_cabinet) || gate_cabinet.state == ENEMY_STATE.DEAD;
        case "enter":     return run_has_key("KEY_ENTER") && _c.return_count > base_returns;
        case "typing":    return run_has_key("KEY_P") && _c.typed_count > base_typed;
        case "board":
            if (obj_game.test_fires <= base_tests) return false;
            var _ex = explain_board();
            var _n = array_length(board_sockets());
            for (var s = 0; s < _n; s++) if (board_socket(s).gold && _ex.sock[s].state == "typed") return true;
            return false;
        case "dash":      return board_has_tag("DASH") && _pl.dash_dodges > base_dodges;
        case "fight":     return instance_exists(fight) && fight.state == ENCOUNTER_STATE.CLEARED;
        case "overclock":
            if (_pl.overclocked) reached_oc = true;
            return reached_oc && !_pl.overclocked;
    }
    return false;   // the elevator: obj_elevator calls finish()
};

/// The fresh room after a retry (or the first time): open the doors already earned, remove what was already
/// taken or done, and put the player at the start of the room they had reached.
apply_progress = function()
{
    applied = true;
    with (obj_door) if (index < other.step) instance_destroy();
    with (obj_pickup_keycap) if (run_has_key(key)) instance_destroy();
    if (step > 1 && instance_exists(gate_cabinet)) instance_destroy(gate_cabinet);
    if (step > 6 && instance_exists(fight)) instance_destroy(fight);
    var _pl = instance_find(obj_player, 0);
    if (_pl != noone && cur_room > 0)
    {
        _pl.x = rooms[cur_room].sx;
        _pl.y = rooms[cur_room].sy;
        with (obj_camera) { cam_x = _pl.x - VIEW_W / 2; cam_y = _pl.y - VIEW_H / 2; }
    }
    if (_pl != noone) { last_x = _pl.x; last_y = _pl.y; }
    start_step();
};

/// Entering a new room: this is where a crash will put you back, with the keys you had at the door.
checkpoint = function()
{
    obj_game.tut = { step : step, room : cur_room, board : variable_clone(obj_game.run.board), stash : variable_clone(obj_game.run.stash) };
};

/// A crash in the tutorial (obj_game.restart_run): back to the start of this room with this room's keys.
retry_room = function()
{
    var _t = obj_game.tut;
    obj_game.run.board = variable_clone(_t.board);
    obj_game.run.stash = variable_clone(_t.stash);
    obj_game.run.capacitor = {};
    room_restart();
};

/// Skip (only once the tutorial has been finished before): the run starts on Floor 1 with the essential keys.
skip = function()
{
    with (obj_game)
    {
        tut_from_menu = false;
        clear_saved_run();
        new_run(1);
        give_essential_keys();
        tut = undefined;
    }
    room_goto(rm_floor);
};

/// The elevator: Floor 1, the real run, with the keys the tutorial handed out.
finish = function()
{
    ini_open(SAVE_FILE);
    ini_write_real("tutorial", "floor_done", 1);
    ini_close();

    var _from_menu = (instance_exists(obj_game) && obj_game.tut_from_menu);

    if (_from_menu)
    {
        with (obj_game)
        {
            tut = undefined;
            tut_from_menu = false;
            world_hold = false;
            world_freeze = 0;
        }
        ui_return_to_main_menu();
        return;
    }

    with (obj_game)
    {
        tut_from_menu = false;
        run.floor_number = 1;
        run.floor_room = -1;
        run.capacitor = {};
        give_essential_keys();
        tut = undefined;
        callout = other.txt.floor_1;
        callout_sub = other.txt.floor_1b;
        callout_timer = CALLOUT_FRAMES;
    }
    room_goto(rm_floor);
};

// The tutorial is played the first time only: once it has been finished, a new game goes straight to Floor 1
// (debug word TUTORIAL forgets that it was finished). The self-test and difficulty runs go their own way.
if (skip_ok && !obj_game.tut_from_menu && !obj_game.selftest_auto && !instance_exists(obj_sim)) skip();