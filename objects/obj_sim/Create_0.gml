/// obj_sim: the difficulty runs (desktop only: launch with OVERCLOCK_SIM=1). A scripted player
/// (obj_game.bot, read through scr_input) fights each machine alone, then a typical zone (a full encounter from
/// the floor's pool), on floors 1, 3 and 5, in a plain arena (obj_floorgen "arena"). For each run it logs how
/// long the clear took and how much Heat the hits cost. Lines start "SIM |" in the output log.
/// The bot: aims along the nearest machine's row or column (arrows, four directions), keeps its distance,
/// strafes, dashes when a bullet is about to reach it, and Returns when Heat is high. It is not a good player:
/// the numbers are a floor for a careful human, not a ceiling.
persistent = true;
game_set_speed(SIM_GAME_SPEED, gamespeed_fps);    // the runs go as fast as the machine allows
scen = [];
var _floors = [1, 3, 5];
var _machines = ["hound", "printer", "riot", "fan", "ticket", "juggernaut"];
if (environment_get_variable("OVERCLOCK_SIM_QUICK") == "1")
{
    _floors = [];
    array_push(scen, { floor : 1, what : "printer", zone : false }, { floor : 3, what : "zone", zone : true }, { floor : 3, what : "zone", zone : true });
}
for (var f = 0; f < array_length(_floors); f++)
{
    for (var m = 0; m < array_length(_machines); m++) array_push(scen, { floor : _floors[f], what : _machines[m], zone : false });
    repeat (2) array_push(scen, { floor : _floors[f], what : "zone", zone : true });
}
idx = -1;
phase = "next";     // next, wait (room loading), run
t = 0;
hits = 0;
heat_hits = 0;
results = [];
target = noone;
enc = noone;
last_dir = -1;
arena = [0, 0, room_width, room_height];     // the run's arena (the bot stays inside it: it cannot path)
flank = 1;          // which way it walks round a Riot Bot's shield
sim_cap = 120 * 60; // a run gives up after two minutes

/// The kit for each floor: a starting board plus what a run has usually found by then.
kit = function(_floor)
{
    var _k = ["KEY_ENTER", "KEY_P", "KEY_LSHIFT"];
    if (_floor >= 3) _k = array_concat(_k, ["KEY_O", "KEY_K", "KEY_C"]);
    if (_floor >= 5) _k = array_concat(_k, ["KEY_I", "KEY_B", "KEY_Y"]);
    return _k;
};

log_result = function(_why)
{
    var _s = scen[idx];
    var _left = 0;
    with (obj_enemy_parent) if (can_be_hit()) _left++;
    if (_why == "timeout")
    {
        var _pl = obj_player;
        with (obj_enemy_parent) if (can_be_hit())
            show_debug_message("SIM |   left: " + object_get_name(object_index) + " state " + string(state) + " hp " + string(round(hp)) + "/" + string(round(hp_max))
                + " at " + string(round(x)) + "," + string(round(y)) + " dist " + string(round(point_distance(x, y, _pl.x, _pl.y))) + " sees " + string(can_see(_pl.x, _pl.y)));
        show_debug_message("SIM |   intern at " + string(round(_pl.x)) + "," + string(round(_pl.y)) + " heat " + string(round(_pl.heat)));
    }
    var _r = { floor : _s.floor, what : _s.what, secs : t / 60, hits : hits, heat : heat_hits, why : _why };
    array_push(results, _r);
    show_debug_message("SIM | floor " + string(_s.floor) + " | " + _s.what + " | " + _why + " | "
        + string_format(t / 60, 1, 1) + " s | hits " + string(hits) + " | heat from hits " + string(heat_hits) + ((_why == "timeout") ? " | machines left " + string(_left) : ""));
};

summary = function()
{
    show_debug_message("SIM | ---- summary (averages) ----");
    var _floors = [1, 3, 5];
    for (var f = 0; f < 3; f++)
    {
        var _n = 0, _secs = 0, _heat = 0, _crash = 0;
        for (var i = 0; i < array_length(results); i++)
        {
            var _r = results[i];
            if (_r.floor != _floors[f] || _r.what != "zone") continue;
            _n++; _secs += _r.secs; _heat += _r.heat; if (_r.why == "crash") _crash++;
        }
        if (_n > 0) show_debug_message("SIM | floor " + string(_floors[f]) + " typical zone | " + string_format(_secs / _n, 1, 1)
            + " s | heat from hits " + string_format(_heat / _n, 1, 0) + " | crashed " + string(_crash) + "/" + string(_n));
    }
    show_debug_message("SIM | done");
};
