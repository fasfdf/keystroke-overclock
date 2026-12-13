/// A new floor (or a restart): once-per-floor uses reset, Win's pick.
if (instance_exists(obj_player) && run.floor_room != room) floor_begin();

/// The physical Esc key is always pause. Menus and panels use it to close themselves first.
if (!ui_was_open && !debug_typing && keyboard_check_pressed(vk_escape) && !instance_exists(obj_pause) && !instance_exists(obj_ride) && !instance_exists(obj_win) && !instance_exists(obj_main_menu))
{
    instance_create_depth(0, 0, -9500, obj_pause);
}

/// Board menu: backquote (or B) opens it. The menu closes itself on the same keys or Esc.
if (!instance_exists(obj_crash) && !instance_exists(obj_board_menu) && !instance_exists(obj_pause) && !instance_exists(obj_choice)
    && !station_open() && !debug_typing && board_key && menu_cooldown <= 0)
{
    instance_create_depth(0, 0, -8000, obj_board_menu);
}

/// Debug give: hold the right mouse button, type a keycap's label ("P", "BKSP", "SHIFT", "RSHIFT", "-"),
/// release. It is collected like a floor pickup (new key at Membrane, or one tier up) and shows its card.
// Esc, Tab, Enter and Backspace can be pressed directly while holding the button; a lone space means Space.
// Special words: ALL puts every keycap on the board, CLEAR empties board and stash, KIT gives the old test kit,
// TUTORIAL forgets which tutorial prompts have been seen (and that the tutorial floor was finished),
// SELFTEST runs the key self-tests, FLOOR0 to FLOOR5 sets the floor (difficulty), WAVES re-arms encounters.
// GOTO1 to GOTO6 loads that floor of the run; SEED123 replays a floor seed (shown on the pause screen); BOSS goes
// straight to KERNEL-11 with your board, BOSS ALL with every keycap, BOSS P B 2 with exactly those keycaps (and
// the essential three); OFFICE opens the hand-built test office.
if (DEBUG_ENABLED && !instance_exists(obj_board_menu) && !instance_exists(obj_crash) && mouse_check_button_pressed(mb_right))
{
    debug_typing = true;
    keyboard_string = "";
}

if (debug_typing)
{
    debug_buffer = keyboard_string;

    var _direct = "";
    if (keyboard_check_pressed(vk_escape)) _direct = "KEY_ESC";
    if (keyboard_check_pressed(CAPS_KEYCODE)) _direct = "KEY_CAPS";
    if (keyboard_check_pressed(vk_tab))    _direct = "KEY_TAB";
    if (keyboard_check_pressed(vk_enter))  _direct = "KEY_ENTER";
    if (keyboard_check_pressed(vk_backspace) && debug_buffer == "") _direct = "KEY_BACKSPACE";
    if (_direct != "")
    {
        hud_card_push(keycap_collect(_direct, 1));
        keyboard_string = "";
        debug_buffer = "";
    }

    if (!mouse_check_button(mb_right))
    {
        debug_typing = false;
        var _text = string_upper(debug_buffer);
        if (_text == " ") _text = "SPACE";
        _text = string_trim(_text);
        var _msg = "";
        if (_text == "ALL")
        {
            board_clear();
            run.stash = [];
            var _list = keycap_list();
            for (var i = 0; i < array_length(_list); i++) board_put_home(_list[i].id);
            _msg = "EVERY KEYCAP ON THE BOARD";
        }
        else if (_text == "CLEAR")
        {
            board_clear();
            run.stash = [];
            _msg = "BOARD AND STASH CLEARED";
        }
        else if (_text == "TUTORIAL")
        {
            with (obj_tutorial) reset();
            ini_open(SAVE_FILE);
            ini_write_real("tutorial", "floor_done", 0);
            ini_close();
            _msg = "TUTORIAL PROMPTS RESET";
        }
        else if (_text == "SELFTEST")
        {
            selftest_results = selftest_run_all();
            selftest_timer = 60 * 20;
            var _ok = 0;
            for (var i = 0; i < array_length(selftest_results); i++) if (selftest_results[i].pass) _ok++;
            _msg = "SELFTEST: " + string(_ok) + " / " + string(array_length(selftest_results)) + " PASSED";
        }
        else if (string_pos("FLOOR", _text) == 1 && string_length(_text) > 5)
        {
            var _f = clamp(real(string_digits(_text)), 0, FLOOR_MAX);
            run.floor_number = _f;
            with (obj_enemy_parent) apply_difficulty();
            with (obj_encounter) rearm();
            _msg = "FLOOR " + string(_f) + ": DIFFICULTY SET, ENCOUNTERS RE-ARMED";
        }
        else if (string_pos("GOTO", _text) == 1 && string_length(_text) > 4)
        {
            var _g = clamp(real(string_digits(_text)), 1, BOSS_FLOOR);
            run.seed_override = -1;
            goto_floor(_g);
            _msg = "FLOOR " + string(_g);
        }
        else if (string_pos("SEED", _text) == 1 && string_length(string_digits(_text)) > 0)
        {
            run.seed_override = real(string_digits(_text));
            goto_floor(max(1, run.floor_number));
            _msg = "SEED " + string(run.seed_override) + " ON FLOOR " + string(run.floor_number);
        }
        else if (_text == "BOSS" || string_pos("BOSS ", _text) == 1)
        {
            var _words = string_split(string_trim(string_delete(_text, 1, 4)), " ", true);
            if (array_length(_words) == 1 && _words[0] == "ALL")
            {
                board_clear(); run.stash = [];
                var _list = keycap_list();
                for (var i = 0; i < array_length(_list); i++) board_put_home(_list[i].id);
            }
            else if (array_length(_words) > 0)
            {
                board_clear(); run.stash = [];
                give_essential_keys();
                for (var i = 0; i < array_length(_words); i++)
                {
                    var _k = keycap_find_by_text(_words[i]);
                    if (_k != undefined && !run_has_key(_k.id)) keycap_collect(_k.id, 1);
                }
            }
            run.seed_override = -1;
            goto_floor(BOSS_FLOOR);
            _msg = "KERNEL-11";
        }
        else if (_text == "OFFICE")
        {
            room_goto(rm_test_office);
            _msg = "TEST OFFICE";
        }
        else if (_text == "WAVES")
        {
            with (obj_encounter) rearm();
            _msg = "ENCOUNTERS RE-ARMED";
        }
        else if (_text == "SCRAP")
        {
            run.scrap += 50;
            _msg = "+50 SCRAP";
        }
        else if (_text == "KIT")
        {
            board_starting_kit();
            _msg = "TEST KIT: WASD, ENTER, SHIFT, P, B";
        }
        else if (_text != "")
        {
            var _key = keycap_find_by_text(_text);
            if (_key == undefined) _msg = "NO KEYCAP CALLED " + _text;
            else hud_card_push(keycap_collect(_key.id, 1));
        }
        if (_msg != "")
        {
            debug_toast = _msg;
            debug_toast_timer = DEBUG_TOAST_FRAMES;
        }
        debug_buffer = "";
        keyboard_string = "";
    }
}

if (debug_toast_timer > 0) debug_toast_timer--;

// Shortcut cards: the first time each shortcut becomes active in a run (pickup-style card, scr_shortcuts).
shortcut_check_new();
if (callout_timer > 0) callout_timer--;

if (selftest_timer > 0) selftest_timer--;
// The automatic self-test run (OVERCLOCK_SELFTEST=1) happens in the test office, where the kiosk and copier are.
if (selftest_auto && room != rm_test_office && !instance_exists(obj_board_menu)) { room_goto(rm_test_office); exit; }
if (selftest_auto && instance_exists(obj_player) && room == rm_test_office)
{
    selftest_auto = false;
    selftest_results = selftest_run_all();
    selftest_timer = 60 * 20;
}
