/// obj_tutorial: contextual hints during a run, for things that first happen after the tutorial floor (first
/// passive key, first number key, first bracket, first shortcut). Each appears the first time it matters, as one
/// short line above the board strip; it never blocks play. Seen hints are saved (ini) so later runs do not repeat
/// them. Debug give "TUTORIAL" resets them. The basics are taught by the tutorial floor (obj_tut_floor).
// Each step: id (save key), text, trigger (it matters now), done (the player has done it), info (only informs:
// it goes after TUT_INFO_FRAMES). Conditions read obj_player, its carriage and obj_game.run.

moved = 0;              // pixels walked this room
aim_frames = 0;         // frames spent holding an arrow
last_x = 0;
last_y = 0;
if (instance_exists(obj_player)) { last_x = obj_player.x; last_y = obj_player.y; }
returns_at_heat = -1;   // Return count when the Heat prompt fired (a later Return clears it)

/// Owned anywhere (board or stash): any keycap that passes the test.
owns_where = function(_test)
{
    var _n = array_length(board_sockets());
    for (var i = 0; i < _n; i++)
    {
        var _k = board_keycap(i);
        if (_k != undefined && _test(_k)) return true;
    }
    var _st = stash_state();
    for (var i = 0; i < array_length(_st); i++) if (_test(keycap_get(_st[i].key))) return true;
    return false;
};

// Text lives in scr_tutorial_text. These hints only inform, so each goes after TUT_INFO_FRAMES.
var _txt = tutorial_hint_text();
steps = [
    { id : "passive", text : _txt.passive, info : true,
      trigger : function(_t)
      {
          // The essential keys from the tutorial (Enter, Shift) do not count: this is for the first new one.
          return _t.owns_where(function(_k) { return !keycap_is_typed(_k) && !keycap_has_tag(_k, "CARRIAGE_RETURN") && !keycap_has_tag(_k, "DASH"); });
      },
      done    : function(_t) { return false; } },
    { id : "number", text : _txt.number, info : true,
      trigger : function(_t) { return _t.owns_where(function(_k) { return keycap_has_tag(_k, "ORBITAL") || keycap_has_tag(_k, "MOD_DOUBLE_BELOW"); }); },
      done    : function(_t) { return false; } },
    { id : "bracket", text : _txt.bracket, info : true,
      trigger : function(_t) { return _t.owns_where(function(_k) { return keycap_has_tag(_k, "GROUP_OPEN") || keycap_has_tag(_k, "GROUP_CLOSE"); }); },
      done    : function(_t) { return false; } },
    { id : "shortcut", text : _txt.shortcut, info : true,
      trigger : function(_t)
      {
          var _list = shortcut_list();
          for (var i = 0; i < array_length(_list); i++) if (shortcut_active(_list[i].id)) return true;
          return false;
      },
      done    : function(_t) { return false; } },
];

/// Saved state
seen = {};
load = function()
{
    seen = {};
    ini_open(SAVE_FILE);
    for (var i = 0; i < array_length(steps); i++) if (ini_read_real("tutorial", steps[i].id, 0) == 1) seen[$ steps[i].id] = true;
    ini_close();
};
mark_done = function(_id)
{
    seen[$ _id] = true;
    ini_open(SAVE_FILE);
    ini_write_real("tutorial", _id, 1);
    ini_close();
};
is_done = function(_id) { return seen[$ _id] ?? false; };

/// Debug: forget every prompt (they show again from this moment).
reset = function()
{
    ini_open(SAVE_FILE);
    for (var i = 0; i < array_length(steps); i++) ini_write_real("tutorial", steps[i].id, 0);
    ini_close();
    seen = {};
    pending = [];
    current = -1;
    moved = 0;
    aim_frames = 0;
    returns_at_heat = -1;
};

carriage_value = function(_name)
{
    if (!instance_exists(obj_player) || !instance_exists(obj_player.carriage)) return 0;
    return variable_instance_get(obj_player.carriage, _name);
};

pending = [];           // step indexes that have triggered and are not done, in trigger order
current = -1;           // the step on screen (index into steps), or -1
shown_for = 0;          // frames the current prompt has been on screen
fade = 0;               // 0..1
leaving = false;        // fading out (done)
load();
