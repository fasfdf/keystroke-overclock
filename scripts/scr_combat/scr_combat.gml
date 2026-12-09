// scr_combat: shared rules for damage, world pausing and screen shake.

/// True on frames the world must not advance: during the crash freeze, and on 9 frames in 10 while the board
/// menu is open (the game runs at 10%). Every world object's Step starts with: if (world_paused()) exit;
function world_paused()
{
    return instance_exists(obj_game) && obj_game.world_hold;
}

/// Player damage to an enemy. Every source goes through here: shots, splashes, shockwaves, lightning, trails.
/// Records the enemy for the chain-lightning Return, and applies Equals (SHARE_DAMAGE) when it is on the board.
function combat_damage_enemy(_target, _amount, _kx = 0, _ky = 0, _share = true, _crit = false)
{
    if (!instance_exists(_target) || !_target.can_be_hit()) return;
    _target.take_damage(_amount, _kx, _ky, _crit);

    if (instance_exists(obj_player))
    {
        with (obj_player)
        {
            var _i = array_get_index(recent_hits, _target);
            if (_i >= 0) array_delete(recent_hits, _i, 1);
            array_push(recent_hits, _target);
            if (array_length(recent_hits) > 3) array_delete(recent_hits, 0, 1);
        }
    }

    // Equals: a portion of the damage is shared with every enemy within a radius of the target hit.
    if (_share && board_has_tag("SHARE_DAMAGE"))
    {
        var _tx = _target.x, _ty = _target.y;
        var _part = _amount * EQUALS_SHARE;
        with (obj_enemy_parent)
        {
            if (id == _target || !can_be_hit()) continue;
            if (point_distance(x, y, _tx, _ty) <= EQUALS_RADIUS) take_damage(_part, 0, 0);
        }
    }
}

/// Shake the camera (strength in pixels; the strongest current request wins).
function camera_shake(_amount)
{
    if (instance_exists(obj_camera)) obj_camera.shake = max(obj_camera.shake, _amount);
}

/// Roll which keycap an enemy drops: weighted toward keys you do not own yet and keys
/// whose effect is built. Keys already at the top tier are left out.
function drop_roll_key()
{
    var _list = keycap_list();
    var _ids = [], _weights = [], _total = 0;
    for (var i = 0; i < array_length(_list); i++)
    {
        var _k = _list[i];
        var _w = DROP_WEIGHT_BASE;
        var _b = board_find_key(_k.id), _s = stash_find_key(_k.id);
        if (_b < 0 && _s < 0) _w *= DROP_WEIGHT_NOT_OWNED;
        else
        {
            var _tier = (_b >= 0) ? board_slot(_b).tier : stash_state()[_s].tier;
            if (_tier >= TIER_MAX) continue;
        }
        if (keycap_is_implemented(_k)) _w *= DROP_WEIGHT_BUILT;
        array_push(_ids, _k.id);
        array_push(_weights, _w);
        _total += _w;
    }
    if (_total <= 0) return undefined;
    var _r = random(_total);
    for (var i = 0; i < array_length(_ids); i++)
    {
        _r -= _weights[i];
        if (_r < 0) return _ids[i];
    }
    return _ids[array_length(_ids) - 1];
}

/// Drop a keycap on the floor: mostly Membrane, sometimes Tactile. _tier forces the tier (elite drops).
/// The tier normal drops start at on this floor (one higher from DROP_TIER_UP_FLOOR).
function drop_base_tier()
{
    var _f = instance_exists(obj_game) ? obj_game.run.floor_number : 1;
    return (_f >= DROP_TIER_UP_FLOOR) ? 2 : 1;
}

function drop_keycap(_x, _y, _tier = -1)
{
    var _id = drop_roll_key();
    if (_id == undefined) return;
    if (_tier < 1) _tier = drop_base_tier() + ((random(1) < DROP_TACTILE_CHANCE) ? 1 : 0);
    instance_create_depth(_x, _y, 0, obj_pickup_keycap, { key : _id, tier : _tier });
}

/// Capacitor sockets (the four corners): count an activation of the keycap in this socket;
/// every EMP_EVERY-th releases an EMP. An activation is a typed beat, or a passive key's own trigger:
/// Esc's freeze and Ctrl/Alt shortcuts call this when they are built. Returns true when it pulses.
/// _spawn = false and a _counts struct of its own: a dry (test) carriage counts without touching the run.
function capacitor_activate(_socket, _spawn = true, _counts = undefined)
{
    if (_socket < 0 || !board_socket(_socket).capacitor) return false;
    if (_counts == undefined)
    {
        if (!instance_exists(obj_player)) return false;
        _counts = obj_game.run.capacitor;
    }
    var _k = string(_socket);
    _counts[$ _k] = (_counts[$ _k] ?? 0) + 1;
    if (_counts[$ _k] mod EMP_EVERY != 0) return false;
    if (_spawn && instance_exists(obj_player)) instance_create_depth(obj_player.x, obj_player.y - SHOT_ORIGIN_LIFT, DEPTH_FX, obj_emp, {});
    return true;
}

/// The current floor's value from a per-floor difficulty table in scr_tuning (DIFF_...). Floor 0 is the tutorial.
function floor_diff(_table)
{
    var _f = instance_exists(obj_game) ? obj_game.run.floor_number : 1;
    return _table[clamp(_f, 0, min(FLOOR_MAX, array_length(_table) - 1))];
}

/// True when (x, y) is inside the camera view, at least _margin pixels in. Machines only start an attack on
/// screen, so nothing fires at you from off screen without warning.
function on_screen(_x, _y, _margin = ONSCREEN_MARGIN)
{
    var _cam = view_camera[0];
    var _vx = camera_get_view_x(_cam), _vy = camera_get_view_y(_cam);
    return _x >= _vx + _margin && _x <= _vx + VIEW_W - _margin && _y >= _vy + _margin && _y <= _vy + VIEW_H - _margin;
}
