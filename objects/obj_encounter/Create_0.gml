/// obj_encounter: a zone that fights back. Entering the zone starts waves: each machine is
/// announced by a spawn marker before it appears, never on top of you, and the next wave starts once most of the
/// current one is dead, so the pressure stays on. Wave size, wave count and the elite share come from the
/// floor's difficulty table. Set on creation:
///   zone : [x1, y1, x2, y2]   pool : machine names to draw from ("hound", "printer", "riot", "ticket", "fan")
///   fixed (optional) : exact machines for a single wave (the tutorial fight)   rearm_after (optional) : re-arms
///   after a while with you outside it (the test room)
if (!variable_instance_exists(id, "fixed")) fixed = undefined;
if (!variable_instance_exists(id, "rearm_after")) rearm_after = false;
if (!variable_instance_exists(id, "pool")) pool = ["hound"];
if (!variable_instance_exists(id, "tough")) tough = false;          // the Keycap Vault's zone: more, bigger waves
if (!variable_instance_exists(id, "holdout")) holdout = false;      // the Freight Elevator: waves until told to stop
if (!variable_instance_exists(id, "entries")) entries = undefined;  // spawn here instead (holdout: the doorways)
holdout_stop = false;
enum ENCOUNTER_STATE
{
    ARMED,
    ACTIVE,
    CLEARED,
}
state = ENCOUNTER_STATE.ARMED;
wave = 0;
waves_total = 1;
members = [];       // machines of the current wave (and markers still counting down)
pending = 0;        // markers not yet hatched
gap = 0;
wave_size = 0;      // machines announced this wave (the next wave comes when most of these are gone)
away = 0;           // frames with the player outside the zone, once cleared

spots = undefined;   // candidate spawn spots, built on first use (walls may not exist yet at creation)

/// A grid over the zone, keeping only clear floor.
build_spots = function()
{
    spots = [];
    for (var _y = zone[1] + 12; _y < zone[3] - 4; _y += 24)
    {
        for (var _x = zone[0] + 12; _x < zone[2] - 8; _x += 24)
        {
            if (collision_rectangle(_x - 8, _y - 10, _x + 8, _y + 1, obj_solid, false, true) == noone) array_push(spots, [_x, _y]);
        }
    }
};

player_inside = function()
{
    if (!instance_exists(obj_player)) return false;
    var _p = obj_player;
    return _p.x >= zone[0] && _p.x <= zone[2] && _p.y >= zone[1] && _p.y <= zone[3];
};

/// A spot at least SPAWN_MIN_DIST from the player and away from spots already used this wave, or undefined.
pick_spot = function(_used)
{
    if (spots == undefined)
    {
        if (entries != undefined && array_length(entries) > 0) spots = entries;
        else build_spots();
    }
    var _order = array_create(array_length(spots), 0);
    for (var i = 0; i < array_length(spots); i++) _order[i] = i;
    array_shuffle_ext(_order);
    for (var i = 0; i < array_length(_order); i++)
    {
        var _s = spots[_order[i]];
        if (instance_exists(obj_player) && point_distance(_s[0], _s[1], obj_player.x, obj_player.y) < ((entries != undefined) ? SPAWN_MIN_DIST * 0.6 : SPAWN_MIN_DIST)) continue;
        var _ok = true;
        for (var j = 0; j < array_length(_used); j++) if (point_distance(_s[0], _s[1], _used[j][0], _used[j][1]) < 28) { _ok = false; break; }
        if (_ok) return _s;
    }
    return undefined;
};

/// Announce one wave: markers first, machines when they hatch (obj_spawn_marker).
spawn_wave = function()
{
    members = [];
    wave_size = 0;
    var _list = [];
    if (fixed != undefined) _list = fixed;
    else
    {
        var _size = floor_diff(DIFF_WAVE_SIZE) + (tough ? VAULT_SIZE_BONUS : 0);
        var _cost = 0;
        while (_cost < _size)
        {
            var _name = pool[irandom(array_length(pool) - 1)];
            array_push(_list, _name);
            _cost += enemy_wave_cost(_name);
            if (_name == "hound" && _cost < _size) { array_push(_list, "hound"); _cost++; }   // hounds hunt in packs
        }
    }
    var _used = [];
    var _pack = 0;
    var _pack_spot = undefined;
    for (var i = 0; i < array_length(_list); i++)
    {
        var _name = _list[i];
        var _spot;
        if (_name == "hound" && _pack_spot != undefined && _pack < 3) { _spot = [_pack_spot[0] + (_pack - 1) * 14, _pack_spot[1] + 6]; _pack++; }
        else
        {
            _spot = pick_spot(_used);
            if (_spot == undefined) continue;
            array_push(_used, _spot);
            _pack = (_name == "hound") ? 1 : 0;
            _pack_spot = (_name == "hound") ? _spot : undefined;
        }
        var _elite = (fixed == undefined) && random(1) < floor_diff(DIFF_ELITE_SHARE) + (tough ? VAULT_ELITE_BONUS : 0);
        var _m = instance_create_depth(_spot[0], _spot[1], DEPTH_PUDDLE - 3, obj_spawn_marker,
            { what : _name, elite : _elite, encounter : id, pack_slot : (_name == "hound") ? _pack - 1 : 0 });
        array_push(members, _m);
        pending++;
        wave_size++;
    }
};

/// Back to armed (debug FLOOR / WAVES, and the test room's re-arm). Machines still standing are removed.
rearm = function()
{
    for (var i = 0; i < array_length(members); i++) if (instance_exists(members[i])) instance_destroy(members[i]);
    members = [];
    pending = 0;
    state = ENCOUNTER_STATE.ARMED;
    away = 0;
};
