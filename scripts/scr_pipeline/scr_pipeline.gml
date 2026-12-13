// scr_pipeline: every shot passes through three stages, and each stage loops over the shot's tags.
//   Spawner : once, before any shot exists     -> count, spread, origin, size, stats   (handler.spawn)
//   Flight  : every frame, per shot instance    -> speed, range, homing, bounce, arcs   (handler.flight, handler.wall)
//   Impact  : when it hits, lands or runs out   -> on-hit effects, splits, puddles      (handler.impact, handler.expire)
// Effects are tags that stack. There is no key-specific code here: keys only choose tags (scr_keycaps).
// Handlers receive (shot, arg). Set shot.keep = true in impact to survive a hit, shot.keep_wall = true in
// wall to survive touching a wall, shot.custom_motion = true in spawn to move the shot yourself in flight.

/// Fire a shot keycap (an id, or a keycap struct such as keycap_plain_shot()) in direction _dir.
/// _mult is the output multiplier (tier x gold x Overclock). _mods (optional struct) carries what the board
/// around the key adds: { upper : capitalised by Left Shift, shift_boost : next to a Shift, socket, line,
/// extra_tags : tags added by the keys above it (number keys), crit, jackpot, echo (Quote), halo (a colour),
/// inherit_x / inherit_y : velocity added from the player's movement, origin : [x, y] to fire from somewhere else
/// (Tab's spawn snap) }. Active shortcuts add their own tags (scr_shortcuts: shortcut_shot_tags).
/// Lobbed and targeted shots aim at a point AIM_TARGET_DISTANCE ahead. Returns the shot instances.
function pipeline_fire(_key, _mult, _x, _y, _dir, _owner, _mods = undefined)
{
    if (_mods == undefined) _mods = {};
    pipeline_last_note("");
    if (is_string(_key)) _key = keycap_get(_key);
    var _st = _key.stats;
    var _tags = variable_clone(_key.tags);
    if (_mods[$ "shift_boost"] == true) array_push(_tags, "PIERCE_EXTRA");
    var _extra = _mods[$ "extra_tags"] ?? [];
    for (var i = 0; i < array_length(_extra); i++) if (!array_contains(_tags, _extra[i])) array_push(_tags, _extra[i]);
    var _sc = shortcut_shot_tags(_tags);
    for (var i = 0; i < array_length(_sc); i++) if (!array_contains(_tags, _sc[i])) array_push(_tags, _sc[i]);
    var _origin = _mods[$ "origin"];
    if (_origin != undefined) { _x = _origin[0]; _y = _origin[1]; }
    var _shot = {
        key           : _key.id,
        tags          : _tags,
        damage        : SHOT_DAMAGE * _st.damage * _mult * shortcut_damage_mult(),
        speed         : SHOT_SPEED * _st.speed,
        range         : SHOT_RANGE * _st.range,     // 0 or less = unlimited
        size          : SHOT_SIZE * _st.size,
        scale         : 1,                          // drawing scale (capitals are drawn bigger)
        count         : 1,
        spread        : 0,
        dir           : _dir,
        x             : _x,
        y             : _y,
        tx            : _x + lengthdir_x(AIM_TARGET_DISTANCE, _dir),
        ty            : _y + lengthdir_y(AIM_TARGET_DISTANCE, _dir),
        z             : 0,                          // visual height (arcs)
        owner         : _owner,
        socket        : _mods[$ "socket"] ?? -1,    // board socket that fired it (Comma looks these up)
        line          : _mods[$ "line"] ?? -1,      // carriage line serial it was fired on
        look          : (_key.id == "PLAIN") ? "plain" : "pellet",
        hits_enemies  : true,
        hits_walls    : true,
        custom_motion : false,
        travelled     : 0,
        life          : 0,
        hit_list      : [],
        keep          : false,
        keep_wall     : false,
        wall_dx       : 0,
        wall_dy       : 0,
        dead          : false,
        crit          : false,                      // x2 (or a x7 jackpot); numbers show "!" and Zero vents
        crit_knock    : false,                      // key 5's crit also knocks back
        crit_vented   : false,
        echo          : false,                      // a Quote repeat (drawn as a ghost)
        halo          : _mods[$ "halo"] ?? -1,      // colour ring for doubled or charged shots, -1 = none
        aim           : _dir,                       // the aim it was fired along (X-Factor's cross is built on it)
        area          : 1,                          // multiplier for every radius it makes (splashes, puddles, rings)
        knock         : 1,                          // multiplier for the knockback it gives
        immortal      : false,                      // held shots (Queue, Tape) ignore SHOT_MAX_LIFE
        note          : "",                         // a callout word decided while it spawned (the ? roll)
    };

    // --- Spawner stage
    pipeline_stage(_shot, "spawn", undefined);
    pipeline_last_note(_shot.note);
    if (_shot.dead) return [];      // replaced by something else while spawning (? mimicking a stash key)
    if (_shot.look == "pellet" && _key.id == "PLAIN") _shot.look = "plain";

    // Capitalised by Left Shift: bigger, slower, double damage.
    if (_mods[$ "upper"] == true)
    {
        _shot.damage *= SHIFT_UPPER_DAMAGE;
        _shot.size   *= SHIFT_UPPER_SIZE;
        _shot.scale  *= SHIFT_UPPER_SIZE;
        _shot.speed  *= SHIFT_UPPER_SPEED;
    }
    if (_mods[$ "shift_boost"] == true) _shot.speed *= SHIFT_NEIGHBOUR_SPEED;

    // Crits only come from keys (5 every fifth shot, 7's jackpot). A jackpot is x7 and counts as a crit.
    if (_mods[$ "jackpot"] == true) { _shot.damage *= JACKPOT_MULT; _shot.crit = true; }
    else if (_mods[$ "crit"] == true) { _shot.damage *= CRIT_MULT; _shot.crit = true; _shot.crit_knock = true; }
    if (_mods[$ "echo"] == true) _shot.echo = true;

    // Shots inherit a small share of the player's movement (strafing bends them slightly). Shots that move
    // themselves (arcs, orbits) keep their own paths.
    var _ix = _mods[$ "inherit_x"] ?? 0, _iy = _mods[$ "inherit_y"] ?? 0;

    var _out = [];
    for (var i = 0; i < _shot.count; i++)
    {
        var _s = variable_clone(_shot);
        if (_shot.count > 1) _s.dir += lerp(-_shot.spread * 0.5, _shot.spread * 0.5, i / (_shot.count - 1));
        if (!_s.custom_motion && (_ix != 0 || _iy != 0))
        {
            var _vx = lengthdir_x(_s.speed, _s.dir) + _ix;
            var _vy = lengthdir_y(_s.speed, _s.dir) + _iy;
            _s.dir = point_direction(0, 0, _vx, _vy);
            _s.speed = point_distance(0, 0, _vx, _vy);
        }
        array_push(_out, pipeline_spawn_instance(_s));
    }
    shortcut_after_fire(_shot, _owner, _mods);
    return _out;
}

/// The callout word the last fired shot decided while spawning ("" if none), e.g. what ? rolled.
function pipeline_last_note(_set = undefined)
{
    static note = "";
    if (_set != undefined) note = _set;
    return note;
}

/// A Carriage Return happened: held shots (Queue, Tape) run their "on_return" stage.
function pipeline_on_return(_owner)
{
    with (obj_shot)
    {
        if (shot == undefined || shot.dead || shot.owner != _owner) continue;
        pipeline_stage(shot, "on_return", id);
    }
}

/// Hit an enemy without ending the shot (beams, rings, slashes, shockwaves): damage, crit, impact tags.
/// Returns false if a shield stopped it.
function pipeline_touch(_s, _target, _damage_mult = 1)
{
    array_push(_s.hit_list, _target);
    if (_target.blocks_shot(point_direction(_s.x, _s.y, _target.x, _target.y - SHOT_ORIGIN_LIFT)))
    {
        instance_create_depth(_target.x, _target.y - 8, DEPTH_FX, obj_fx, { kind : "ring", radius : 4, colour : make_colour_rgb(120, 200, 255) });
        return false;
    }
    var _a = point_direction(_s.x, _s.y, _target.x, _target.y);
    var _kb = SHOT_KNOCKBACK * _s.knock;
    combat_damage_enemy(_target, _s.damage * _damage_mult, lengthdir_x(_kb, _a), lengthdir_y(_kb, _a), true, _s.crit);
    if (_s.crit && !_s.crit_vented) pipeline_crit_landed(_s);
    var _keep = _s.keep;
    pipeline_stage(_s, "impact", _target);
    _s.keep = _keep;
    return true;
}

/// A laser from (x, y) along _dir for _len pixels: stops at walls (or reflects, _bounces times), touches every
/// enemy it crosses once (or, with _tick > 0, again after _tick frames). Returns the points of its path.
function pipeline_beam(_s, _x, _y, _dir, _len, _bounces = 0, _tick = 0)
{
    var _pts = [[_x, _y]];
    var _left = _len;
    var _step = 2;
    var _list = ds_list_create();
    if (_tick > 0 && !variable_struct_exists(_s, "tick_times")) _s.tick_times = {};
    while (_left > 0)
    {
        var _nx = _x + lengthdir_x(_step, _dir), _ny = _y + lengthdir_y(_step, _dir);
        var _wall = collision_point(_nx, _ny, obj_solid, false, true);
        if (_wall != noone)
        {
            prop_hit(_wall, _s.damage * 0.5);
            if (_bounces <= 0) break;
            _bounces--;
            var _hx = collision_point(_nx, _y, obj_solid, false, true) != noone;
            var _hy = collision_point(_x, _ny, obj_solid, false, true) != noone;
            var _dx = lengthdir_x(1, _dir), _dy = lengthdir_y(1, _dir);
            if (_hx) _dx = -_dx;
            if (_hy) _dy = -_dy;
            if (!_hx && !_hy) { _dx = -_dx; _dy = -_dy; }
            _dir = point_direction(0, 0, _dx, _dy);
            array_push(_pts, [_x, _y]);
            continue;
        }
        _x = _nx; _y = _ny;
        _left -= _step;
        ds_list_clear(_list);
        var _n = collision_circle_list(_x, _y, BEAM_WIDTH + 3, obj_enemy_parent, false, true, _list, false);
        for (var i = 0; i < _n; i++)
        {
            var _t = _list[| i];
            if (!_t.can_be_hit()) continue;
            if (_tick > 0)
            {
                var _k = string(_t);
                if (_s.life - (_s.tick_times[$ _k] ?? -1000) < _tick) continue;
                _s.tick_times[$ _k] = _s.life;
                if (!pipeline_touch(_s, _t, SWEEP_DAMAGE_MULT)) { _left = 0; break; }
            }
            else
            {
                if (array_contains(_s.hit_list, _t)) continue;
                if (!pipeline_touch(_s, _t)) { _left = 0; break; }
            }
        }
    }
    ds_list_destroy(_list);
    array_push(_pts, [_x, _y]);
    return _pts;
}

/// Turn a shot toward (tx, ty) by at most _turn degrees this frame.
function pipeline_turn_toward(_s, _tx, _ty, _turn)
{
    var _want = point_direction(_s.x, _s.y, _tx, _ty);
    _s.dir += clamp(angle_difference(_want, _s.dir), -_turn, _turn);
}

/// The enemy Tab's target-swap picked, if it is still there.
function pipeline_tab_target()
{
    if (!instance_exists(obj_player)) return noone;
    var _t = obj_player.tab_target;
    return (_t != noone && instance_exists(_t) && _t.can_be_hit()) ? _t : noone;
}

/// Drop a field (burn line, corrosive puddle, vacuum) where a shot is.
function pipeline_field(_s, _kind, _radius, _frames)
{
    instance_create_depth(_s.x, _s.y, DEPTH_PUDDLE - 1, obj_field, { kind : _kind, radius : _radius * _s.area, frames : _frames });
}

/// Comma: make a live shot split into _n sub-projectiles when it next hits something.
function pipeline_add_split(_s, _n)
{
    if (array_contains(_s.tags, "SPLIT_ON_IMPACT")) { _s.split_n = max(_s.split_n, _n); return; }
    array_push(_s.tags, "SPLIT_ON_IMPACT");   // last, so a ricochet can keep the shot alive first
    _s.split_n = _n;
}

/// Backspace: turn a live shot around. It flies back to its owner through walls, hitting enemies on the way
/// for double damage, and cools Heat when it arrives.
function pipeline_rewind(_inst)
{
    var _s = _inst.shot;
    _s.tags = ["REWIND"];
    _s.damage *= REWIND_DAMAGE_MULT;
    _s.hit_list = [];
    _s.hits_walls = false;
    _s.custom_motion = false;
    _s.z = 0;
    _s.range = 0;
    _s.speed = REWIND_SPEED;
    _s.life = 0;
    _s.hits_enemies = true;
}

/// Put a shot struct into the world.
function pipeline_spawn_instance(_shot)
{
    var _inst = instance_create_depth(_shot.x, _shot.y, DEPTH_SHOTS, obj_shot);
    _inst.shot = _shot;
    return _inst;
}

/// Run one stage on every tag of a shot that has a handler for it.
function pipeline_stage(_shot, _stage, _arg)
{
    var _handlers = pipeline_tag_handlers();
    var _tags = _shot.tags;
    for (var i = 0; i < array_length(_tags); i++)
    {
        var _h = _handlers[$ _tags[i]];
        if (_h == undefined) continue;
        var _f = _h[$ _stage];
        if (_f != undefined) _f(_shot, _arg);
        if (_shot.dead) return;
    }
}

/// --- Flight stage: called by obj_shot every Step.
function pipeline_flight(_inst)
{
    var _s = _inst.shot;
    _s.life++;
    pipeline_stage(_s, "flight", _inst);
    if (_s.dead) return;

    if (!_s.custom_motion)
    {
        var _dx = lengthdir_x(_s.speed, _s.dir);
        var _dy = lengthdir_y(_s.speed, _s.dir);
        var _wall_inst = _s.hits_walls ? collision_circle(_s.x + _dx, _s.y + _dy, _s.size, obj_solid, false, true) : noone;
        if (_wall_inst != noone)
        {
            prop_shove(_wall_inst, _s.dir, CHAIR_SHOVE * _s.knock);   // rolling chairs roll
            prop_hit(_wall_inst, _s.damage);   // destructibles break (scrap)
            _s.wall_dx = _dx;
            _s.wall_dy = _dy;
            _s.keep_wall = false;
            pipeline_stage(_s, "wall", _inst);
            if (_s.dead) return;
            if (!_s.keep_wall)
            {
                pipeline_stage(_s, "expire", _inst);
                pipeline_end(_s, _inst);
                return;
            }
        }
        else
        {
            _s.x += _dx;
            _s.y += _dy;
            _s.travelled += _s.speed;
        }
    }

    if (_s.hits_enemies) pipeline_check_hits(_s, _inst, _s.size);
    if (_s.dead) return;

    if ((_s.range > 0 && _s.travelled >= _s.range) || (_s.life > SHOT_MAX_LIFE && !_s.immortal))
    {
        pipeline_stage(_s, "expire", _inst);
        pipeline_end(_s, _inst);
        return;
    }
    _inst.x = _s.x;
    _inst.y = _s.y;
}

/// Hit every enemy touching the shot that it has not hit yet.
function pipeline_check_hits(_s, _inst, _radius)
{
    var _list = ds_list_create();
    var _n = collision_circle_list(_s.x, _s.y, _radius, obj_enemy_parent, false, true, _list, true);
    for (var i = 0; i < _n && !_s.dead; i++)
    {
        var _t = _list[| i];
        if (array_contains(_s.hit_list, _t) || !_t.can_be_hit()) continue;
        pipeline_hit(_s, _t, _inst);
    }
    ds_list_destroy(_list);
}

/// --- Impact stage: damage, then the impact handlers decide whether the shot survives.
function pipeline_hit(_s, _target, _inst)
{
    array_push(_s.hit_list, _target);
    if (_target.blocks_shot(_s.dir))
    {
        // A shield in the way (Riot Bot): the shot stops dead with a spark and does no damage.
        instance_create_depth(_s.x, _s.y, DEPTH_FX, obj_fx, { kind : "ring", radius : 4, colour : make_colour_rgb(120, 200, 255) });
        pipeline_stage(_s, "expire", _inst);
        pipeline_end(_s, _inst);
        return;
    }
    var _kb = (_s.crit_knock ? CRIT_KNOCKBACK : SHOT_KNOCKBACK) * _s.knock;
    combat_damage_enemy(_target, _s.damage, lengthdir_x(_kb, _s.dir), lengthdir_y(_kb, _s.dir), true, _s.crit);
    if (_s.crit && !_s.crit_vented) pipeline_crit_landed(_s);
    _s.keep = false;
    pipeline_stage(_s, "impact", _target);
    if (_s.dead) return;
    if (!_s.keep) pipeline_end(_s, _inst);
}

/// Area damage at a point (splashes). Every enemy in range takes the shot's damage once.
function pipeline_area_damage(_s, _x, _y, _radius)
{
    var _list = ds_list_create();
    var _n = collision_circle_list(_x, _y, _radius, obj_enemy_parent, false, true, _list, false);
    for (var i = 0; i < _n; i++)
    {
        var _t = _list[| i];
        if (_t.can_be_hit())
        {
            var _a = point_direction(_x, _y, _t.x, _t.y);
            combat_damage_enemy(_t, _s.damage, lengthdir_x(SHOT_KNOCKBACK * _s.knock, _a), lengthdir_y(SHOT_KNOCKBACK * _s.knock, _a));
        }
    }
    ds_list_destroy(_list);
}

/// A crit connected: Zero (CRIT_VENT) on the board vents Heat, once per shot.
function pipeline_crit_landed(_s)
{
    _s.crit_vented = true;
    var _z = board_find_tag("CRIT_VENT");
    if (_z >= 0 && instance_exists(_s.owner)) with (_s.owner) heat_add(-ZERO_CRIT_VENT * board_tier_mult(board_slot(_z).tier));
}

/// Bounce a shot off the wall it just touched (shared by RICOCHET and WALL_BOUNCE).
function pipeline_reflect(_s)
{
    var _hx = collision_circle(_s.x + _s.wall_dx, _s.y, _s.size, obj_solid, false, true) != noone;
    var _hy = collision_circle(_s.x, _s.y + _s.wall_dy, _s.size, obj_solid, false, true) != noone;
    var _dx = _s.wall_dx, _dy = _s.wall_dy;
    if (_hx) _dx = -_dx;
    if (_hy) _dy = -_dy;
    if (!_hx && !_hy) { _dx = -_dx; _dy = -_dy; }   // corner
    _s.dir = point_direction(0, 0, _dx, _dy);
    _s.keep_wall = true;
}

/// Spray _n copies of a shot (without _tag) around a full circle from where it is. _skip: an enemy they ignore.
function pipeline_radial(_s, _tag, _n, _damage_mult, _skip)
{
    for (var i = 0; i < _n; i++)
    {
        var _c = pipeline_clone_without(_s, _tag);
        _c.damage *= _damage_mult;
        _c.dir = _s.dir + i * 360 / _n;
        _c.travelled = 0;
        _c.life = 0;
        _c.range = SHOT_RANGE * 0.35;
        _c.scale *= 0.6;
        _c.size *= 0.6;
        _c.hit_list = (_skip != noone) ? [_skip] : [];
        _c.look = "mini";
        _c.crit_vented = true;     // the parent shot's crit vents at most once
        pipeline_spawn_instance(_c);
    }
}

// ====================================================================== board boosts
// What a keycap above a shot (affects BELOW) does to it when it fires, keyed by the boosting tag.
// The carriage builds a context and runs every boost tag of every key above the typed key:
//   ctx = { carriage, src (the boosting socket), is_shot, power (all shots and, for Zero, any typed key's effect),
//           first_power (the first shot only), tags (added to the shot), mods, repeats (extra shots after a
//           short delay), dump (extra shots fired in a burst), notes (callouts: a word and the reason, see
//           pipeline_note), src_label (the boosting key's label) }
// shots_only: the boost does nothing when the key below is not a shot; Zero is the exception.

function pipeline_boost_handlers()
{
    static handlers = {
        // 1: the key below's first shot in each loop is x3.
        MOD_ONCE_PER_LOOP_TRIPLE : { shots_only : true, apply : function(_c)
        {
            var _k = string(_c.src);
            var _used = _c.carriage.one_used;
            if ((_used[$ _k] ?? -1) == _c.carriage.loop_serial) return;
            _used[$ _k] = _c.carriage.loop_serial;
            _c.first_power *= ONE_LOOP_MULT;
            array_push(_c.notes, pipeline_note("X3", "DOES X3 DAMAGE (" + _c.src_label + " IS ABOVE IT, FIRST SHOT THIS LOOP)"));
        } },
        // 2: fires twice.
        MOD_DOUBLE_FIRE : { shots_only : true, apply : function(_c)
        {
            _c.repeats += 1;
            array_push(_c.notes, pipeline_note("X2", "FIRES TWICE (" + _c.src_label + " IS ABOVE IT)"));
        } },
        // 3: a three-way fan.
        MOD_FAN_3 : { shots_only : true, apply : function(_c)
        {
            array_push(_c.tags, "FAN_3");
            array_push(_c.notes, pipeline_note("FAN", "FIRES A THREE-WAY FAN (" + _c.src_label + " IS ABOVE IT)"));
        } },
        // 4: bounces off walls four times.
        MOD_WALL_BOUNCE_4 : { shots_only : true, apply : function(_c)
        {
            array_push(_c.tags, "WALL_BOUNCE");
            array_push(_c.notes, pipeline_note("BOUNCE", "BOUNCES OFF WALLS (" + _c.src_label + " IS ABOVE IT)"));
        } },
        // 5: every fifth shot is a guaranteed crit with knockback.
        MOD_EVERY_5TH_CRIT : { shots_only : true, apply : function(_c)
        {
            var _k = string(_c.src);
            var _cc = _c.carriage.crit_count;
            _cc[$ _k] = (_cc[$ _k] ?? 0) + 1;
            if (_cc[$ _k] mod CRIT_EVERY == 0)
            {
                _c.mods.crit = true;
                array_push(_c.notes, pipeline_note("CRIT", "IS A CRIT (" + _c.src_label + " IS ABOVE IT, EVERY FIFTH SHOT)"));
            }
        } },
        // 6: banks charges while you are not firing (the carriage fills the bank), dumps them now.
        MOD_BANK_6 : { shots_only : true, apply : function(_c)
        {
            var _k = string(_c.src);
            var _bank = _c.carriage.bank;
            var _n = floor(_bank[$ _k] ?? 0);
            if (_n <= 0) return;
            _c.dump += _n;
            _bank[$ _k] = 0;
            array_push(_c.notes, pipeline_note("BANK " + string(_n), "DUMPS " + string(_n) + " BANKED SHOTS (" + _c.src_label + " IS ABOVE IT)"));
        } },
        // 7: a 1 in 7 jackpot for x7.
        MOD_JACKPOT_7 : { shots_only : true, apply : function(_c)
        {
            if (irandom(JACKPOT_ODDS - 1) == 0)
            {
                _c.mods.jackpot = true;
                array_push(_c.notes, pipeline_note("JACKPOT", "HITS THE JACKPOT, X7 (" + _c.src_label + " IS ABOVE IT)"));
            }
        } },
        // 8: shots burst into eight mini shots on impact.
        MOD_BURST_8 : { shots_only : true, apply : function(_c)
        {
            array_push(_c.tags, "BURST_8");
            array_push(_c.notes, pipeline_note("BURST", "BURSTS INTO 8 ON IMPACT (" + _c.src_label + " IS ABOVE IT)"));
        } },
        // 9: shots circle you briefly before launching.
        MOD_CIRCLE_FIRST : { shots_only : true, apply : function(_c)
        {
            array_push(_c.tags, "ORBIT_FIRST");
            array_push(_c.notes, pipeline_note("ORBIT", "CIRCLES YOU BEFORE LAUNCHING (" + _c.src_label + " IS ABOVE IT)"));
        } },
        // 0: doubles the effect of the key below, whatever it is.
        MOD_DOUBLE_BELOW : { shots_only : false, apply : function(_c)
        {
            _c.power *= ZERO_MULT;
            array_push(_c.notes, pipeline_note("DOUBLE", "IS DOUBLED (" + _c.src_label + " IS ABOVE IT)"));
        } },
        // Space (rail, under the bottom typed row): bigger area and more knockback for the keys above it.
        AREA_ABOVE : { shots_only : true, apply : function(_c)
        {
            array_push(_c.tags, "AREA_UP");
            array_push(_c.notes, pipeline_note("AREA+", "HAS BIGGER AREA AND KNOCKBACK (SPACE IS BELOW IT)"));
        } },
        // AltGr (rail): the keys above it also burn.
        BURN_ABOVE : { shots_only : true, apply : function(_c)
        {
            array_push(_c.tags, "BURN");
            array_push(_c.notes, pipeline_note("BURN", "ALSO BURNS (ALTGR IS BELOW IT)"));
        } },
    };
    return handlers;
}

/// A boost's callout: the word shown beside the key's stamp and the plain-words reason (Test fire captions).
function pipeline_note(_word, _why)
{
    return { word : _word, why : _why, cat : "boost" };
}

function pipeline_end(_s, _inst)
{
    _s.dead = true;
    if (instance_exists(_inst)) instance_destroy(_inst);
}

/// Copy a shot into a new instance with one tag removed (used by splits so children do not split again).
function pipeline_clone_without(_s, _tag)
{
    var _c = variable_clone(_s);
    var _tags = [];
    for (var i = 0; i < array_length(_s.tags); i++) if (_s.tags[i] != _tag) array_push(_tags, _s.tags[i]);
    _c.tags = _tags;
    _c.dead = false;
    return _c;
}

/// Nearest enemy within _range of (x, y) that the shot has not hit, or noone.
function pipeline_nearest_unhit(_s, _x, _y, _range)
{
    var _best = noone;
    var _best_d = _range;
    with (obj_enemy_parent)
    {
        if (!can_be_hit() || array_contains(_s.hit_list, id)) continue;
        var _d = point_distance(_x, _y, x, y - SHOT_ORIGIN_LIFT);
        if (_d < _best_d) { _best_d = _d; _best = id; }
    }
    return _best;
}

// ====================================================================== tag handlers
// The keys of this struct are the implemented pipeline tags; keycap_implemented_tags() must agree.

function pipeline_tag_handlers()
{
    static handlers = {

        // Default projectile look. Any SHOT key without a more specific look uses this.
        BASIC : {
            spawn : function(_s, _a) { _s.look = "pellet"; },
        },

        // T: passes through enemies.
        PIERCE : {
            spawn  : function(_s, _a) { _s.pierce_left = PIERCE_HITS; _s.look = "tack"; },
            impact : function(_s, _target)
            {
                if (_s.pierce_left > 0) { _s.pierce_left--; _s.keep = true; }
            },
        },

        // R: bounces off walls, and from an enemy to the next enemy.
        RICOCHET : {
            spawn : function(_s, _a) { _s.bounces_left = RICOCHET_BOUNCES; _s.look = "rubber"; },
            wall  : function(_s, _inst)
            {
                if (_s.bounces_left <= 0) return;
                _s.bounces_left--;
                pipeline_reflect(_s);
            },
            impact : function(_s, _target)
            {
                if (_s.bounces_left <= 0) return;
                _s.bounces_left--;
                var _next = pipeline_nearest_unhit(_s, _s.x, _s.y, RICOCHET_SEEK_RANGE);
                if (_next != noone) _s.dir = point_direction(_s.x, _s.y, _next.x, _next.y - SHOT_ORIGIN_LIFT);
                else _s.dir += 180 + irandom_range(-30, 30);
                _s.travelled = 0;   // a fresh range after each bounce
                _s.keep = true;
            },
        },

        // W: unlimited range, starts slow and speeds up.
        ACCELERATE : {
            spawn  : function(_s, _a) { _s.range = 0; _s.speed = ACCEL_START_SPEED; _s.look = "streak"; },
            flight : function(_s, _inst) { _s.speed = min(_s.speed + ACCEL_RATE, ACCEL_MAX_SPEED); },
        },

        // A: a short, wide fan of pellets.
        CONE_BLAST : {
            spawn : function(_s, _a)
            {
                _s.count = CONE_PELLETS;
                _s.spread = CONE_SPREAD;
                _s.range = CONE_RANGE;
                _s.damage *= CONE_DAMAGE_MULT;
                _s.look = "puff";
            },
        },

        // S: lobbed over everything, lands at the aim point (clamped), splashes.
        ARC_SPLASH : {
            spawn : function(_s, _a)
            {
                var _d = point_distance(_s.x, _s.y, _s.tx, _s.ty);   // AIM_TARGET_DISTANCE ahead
                _s.arc_sx = _s.x;
                _s.arc_sy = _s.y;
                _s.arc_ex = _s.x + lengthdir_x(_d, _s.dir);
                _s.arc_ey = _s.y + lengthdir_y(_d, _s.dir);
                _s.arc_peak = ARC_HEIGHT;
                _s.range = 0;
                _s.custom_motion = true;
                _s.hits_enemies = false;
                _s.hits_walls = false;
                _s.look = "staple";
            },
            flight : function(_s, _inst)
            {
                var _t = min(1, _s.life / ARC_FRAMES);
                _s.x = lerp(_s.arc_sx, _s.arc_ex, _t);
                _s.y = lerp(_s.arc_sy, _s.arc_ey, _t);
                _s.z = sin(_t * pi) * _s.arc_peak;
                if (_t >= 1)
                {
                    pipeline_area_damage(_s, _s.x, _s.y, ARC_SPLASH_RADIUS);
                    instance_create_depth(_s.x, _s.y, DEPTH_FX, obj_fx, { kind : "ring", radius : ARC_SPLASH_RADIUS, colour : c_silver });
                    pipeline_stage(_s, "expire", _inst);
                    pipeline_end(_s, _inst);
                }
            },
        },

        // D: leaves a puddle where it stops, whatever stops it.
        SLOW_PUDDLE : {
            spawn  : function(_s, _a) { _s.look = "donut"; _s.puddled = false; },
            impact : function(_s, _target) { pipeline_tag_handlers().SLOW_PUDDLE.drop(_s); },
            expire : function(_s, _inst) { pipeline_tag_handlers().SLOW_PUDDLE.drop(_s); },
            drop   : function(_s)
            {
                if (_s.puddled) return;
                _s.puddled = true;
                instance_create_depth(_s.x, _s.y, DEPTH_PUDDLE, obj_puddle, { radius : PUDDLE_RADIUS * _s.area, frames : PUDDLE_FRAMES });
            },
        },

        // Y: splits into two partway through its flight.
        FORK : {
            spawn  : function(_s, _a) { _s.look = "fork"; },
            flight : function(_s, _inst)
            {
                var _at = (_s.range > 0) ? _s.range * FORK_AT : SHOT_RANGE * FORK_AT;
                if (_s.travelled < _at) return;
                for (var i = -1; i <= 1; i += 2)
                {
                    var _c = pipeline_clone_without(_s, "FORK");
                    _c.dir += FORK_ANGLE * i;
                    pipeline_spawn_instance(_c);
                }
                pipeline_end(_s, _inst);
            },
        },

        // U: flies out, turns back to the player, hits on both legs.
        BOOMERANG : {
            spawn  : function(_s, _a) { _s.range = 0; _s.boom_out = true; _s.look = "boomerang"; },
            flight : function(_s, _inst)
            {
                if (_s.boom_out && _s.travelled >= BOOMERANG_RANGE) pipeline_tag_handlers().BOOMERANG.turn(_s);
                if (!_s.boom_out)
                {
                    if (!instance_exists(_s.owner)) { pipeline_end(_s, _inst); return; }
                    var _ox = _s.owner.x, _oy = _s.owner.y - SHOT_ORIGIN_LIFT;
                    _s.dir = point_direction(_s.x, _s.y, _ox, _oy);
                    if (point_distance(_s.x, _s.y, _ox, _oy) <= BOOMERANG_CATCH) pipeline_end(_s, _inst);
                }
            },
            wall   : function(_s, _inst)
            {
                if (_s.boom_out) { pipeline_tag_handlers().BOOMERANG.turn(_s); _s.keep_wall = true; }
            },
            impact : function(_s, _target) { _s.keep = true; },
            turn   : function(_s)
            {
                _s.boom_out = false;
                _s.hits_walls = false;   // the return leg flies over furniture back to your hand
                _s.hit_list = [];        // so it can hit the same enemies again on the way back
            },
        },

        // Added by the board (Shift neighbours): one extra enemy pierced, on top of any PIERCE.
        PIERCE_EXTRA : {
            spawn  : function(_s, _a) { _s.extra_pierce = SHIFT_NEIGHBOUR_PIERCE; },
            impact : function(_s, _target)
            {
                if (!_s.keep && _s.extra_pierce > 0) { _s.extra_pierce--; _s.keep = true; }
            },
        },

        // Added by Comma: on impact (an enemy, or a wall that stops it) the shot splits into split_n
        // sub-projectiles that keep its other tags, and so its flight effects.
        SPLIT_ON_IMPACT : {
            impact : function(_s, _target) { pipeline_tag_handlers().SPLIT_ON_IMPACT.split(_s, _s.dir); },
            wall   : function(_s, _inst)
            {
                if (!_s.keep_wall) pipeline_tag_handlers().SPLIT_ON_IMPACT.split(_s, _s.dir + 180);
            },
            split  : function(_s, _dir)
            {
                var _n = _s.split_n;
                for (var i = 0; i < _n; i++)
                {
                    var _c = pipeline_clone_without(_s, "SPLIT_ON_IMPACT");
                    _c.damage *= COMMA_CHILD_DAMAGE;
                    _c.dir = _dir + lerp(-COMMA_SPREAD * 0.5, COMMA_SPREAD * 0.5, (_n > 1) ? i / (_n - 1) : 0.5);
                    _c.travelled = 0;
                    _c.life = 0;
                    _c.scale *= 0.7;
                    _c.size *= 0.7;
                    pipeline_spawn_instance(_c);
                }
            },
        },

        // Full Stop and K: massive knockback on the target.
        KNOCKBACK_HUGE : {
            spawn  : function(_s, _a) { if (_s.look == "pellet") _s.look = "kick"; },
            impact : function(_s, _target)
            {
                if (!_target.can_be_hit()) return;
                var _d = _s.dir;
                var _kk = KNOCKBACK_HUGE_SPEED * _s.knock;
                with (_target) { kx += lengthdir_x(_kk, _d) * knock_mult; ky += lengthdir_y(_kk, _d) * knock_mult; }
            },
        },

        // Full Stop and J: stuns the target (it drops its wind-up and stops attacking for a moment).
        STUN : {
            spawn  : function(_s, _a) { _s.look = array_contains(_s.tags, "KNOCKBACK_HUGE") ? "fullstop" : "jam"; },
            impact : function(_s, _target) { _target.stun(KEY_STUN_FRAMES); },
        },

        // Added by 3 above: a three-way fan.
        FAN_3 : {
            spawn : function(_s, _a) { _s.count *= 3; _s.spread += FAN_SPREAD; },
        },

        // Added by 4 above: bounces off walls four times (after any ricochets it already has).
        WALL_BOUNCE : {
            spawn : function(_s, _a) { _s.wall_bounces = WALL_BOUNCES; },
            wall  : function(_s, _inst)
            {
                if (_s.keep_wall || _s.wall_bounces <= 0) return;
                _s.wall_bounces--;
                pipeline_reflect(_s);
                instance_create_depth(_s.x, _s.y, DEPTH_FX, obj_fx, { kind : "ring", radius : 4, colour : make_colour_rgb(255, 170, 80) });
            },
        },

        // Added by 8 above: bursts into eight mini shots when it hits an enemy or stops at a wall.
        BURST_8 : {
            impact : function(_s, _target) { pipeline_radial(_s, "BURST_8", BURST_COUNT, BURST_CHILD_DAMAGE, _target); },
            wall   : function(_s, _inst) { if (!_s.keep_wall) pipeline_radial(_s, "BURST_8", BURST_COUNT, BURST_CHILD_DAMAGE, noone); },
        },

        // Added by 9 above: circles the owner for a moment, then launches along the current aim.
        ORBIT_FIRST : {
            spawn  : function(_s, _a)
            {
                _s.orbit_t = 0;
                _s.orbit_a = _s.dir + 180;
                _s.custom_motion = true;
                _s.hits_walls = false;
            },
            flight : function(_s, _inst)
            {
                if (_s.orbit_t >= ORBIT_FIRST_FRAMES) return;
                if (!instance_exists(_s.owner)) { pipeline_end(_s, _inst); return; }
                _s.orbit_t++;
                var _off = angle_difference(_s.dir, _s.orbit_a - 180);   // this pellet's share of a fan
                var _a = _s.orbit_a + _off + _s.orbit_t * 360 / ORBIT_FIRST_FRAMES;
                _s.x = _s.owner.x + lengthdir_x(ORBIT_FIRST_RADIUS, _a);
                _s.y = _s.owner.y - SHOT_ORIGIN_LIFT + lengthdir_y(ORBIT_FIRST_RADIUS, _a);
                if (_s.orbit_t >= ORBIT_FIRST_FRAMES)
                {
                    _s.custom_motion = false;
                    _s.hits_walls = true;
                    var _c = variable_instance_exists(_s.owner, "carriage") ? _s.owner.carriage : noone;
                    if (instance_exists(_c)) _s.dir = _c.aim_dir + _off;
                    _s.travelled = 0;
                }
            },
        },


        // ------------------------------------------------------------ More keys

        // Q: holds its shot (it hovers over you) and releases two at the next Carriage Return.
        QUEUE : {
            spawn  : function(_s, _a)
            {
                _s.custom_motion = true; _s.hits_enemies = false; _s.hits_walls = false; _s.immortal = true;
                _s.range = 0; _s.look = "queue";
                var _n = 0;
                with (obj_shot) if (shot != undefined && !shot.dead && array_contains(shot.tags, "QUEUE")) _n++;
                _s.queue_slot = _n;
            },
            flight : function(_s, _inst)
            {
                if (!instance_exists(_s.owner)) { pipeline_end(_s, _inst); return; }
                _s.x = _s.owner.x + (_s.queue_slot mod 5) * 6 - 12;
                _s.y = _s.owner.y - SHOT_ORIGIN_LIFT - QUEUE_HOVER - (_s.queue_slot div 5) * 6 + sin(_s.life / 9) * 1.5;
            },
            on_return : function(_s, _inst)
            {
                var _c = variable_instance_exists(_s.owner, "carriage") ? _s.owner.carriage : noone;
                var _dir = instance_exists(_c) ? _c.aim_dir : _s.dir;
                var _o = instance_exists(_c) ? _c.shot_origin() : [_s.x, _s.y];
                for (var i = 0; i < QUEUE_RELEASE; i++)
                {
                    var _q = pipeline_clone_without(_s, "QUEUE");
                    _q.x = _o[0]; _q.y = _o[1];
                    _q.dir = _dir + (i - (QUEUE_RELEASE - 1) / 2) * 10;
                    _q.custom_motion = false; _q.hits_enemies = true; _q.hits_walls = true; _q.immortal = false;
                    _q.range = SHOT_RANGE; _q.travelled = 0; _q.life = 0; _q.look = "pellet";
                    pipeline_spawn_instance(_q);
                }
                pipeline_end(_s, _inst);
            },
        },

        // R: a slow paper plane that glides toward the nearest enemy (Tab's target first).
        HOMING : {
            spawn  : function(_s, _a) { _s.look = "plane"; },
            flight : function(_s, _inst)
            {
                var _t = pipeline_tab_target();
                if (_t == noone || point_distance(_s.x, _s.y, _t.x, _t.y) > HOMING_RANGE) _t = pipeline_nearest_unhit(_s, _s.x, _s.y, HOMING_RANGE);
                if (_t != noone) pipeline_turn_toward(_s, _t.x, _t.y - SHOT_ORIGIN_LIFT, HOMING_TURN);
            },
        },

        // T: sticks to what it hits (or the wall) and detonates at the next Carriage Return.
        TAPE_DETONATE : {
            spawn  : function(_s, _a) { _s.look = "tape"; _s.stuck = noone; _s.stuck_dx = 0; _s.stuck_dy = 0; },
            impact : function(_s, _target)
            {
                _s.stuck = _target; _s.stuck_dx = _s.x - _target.x; _s.stuck_dy = _s.y - _target.y;
                _s.keep = true; _s.custom_motion = true; _s.hits_enemies = false; _s.hits_walls = false; _s.immortal = true; _s.range = 0;
            },
            wall   : function(_s, _inst)
            {
                if (_s.keep_wall) return;
                _s.keep_wall = true; _s.custom_motion = true; _s.hits_enemies = false; _s.hits_walls = false; _s.immortal = true; _s.range = 0;
            },
            flight : function(_s, _inst)
            {
                if (_s.stuck != noone && instance_exists(_s.stuck)) { _s.x = _s.stuck.x + _s.stuck_dx; _s.y = _s.stuck.y + _s.stuck_dy; }
            },
            on_return : function(_s, _inst)
            {
                if (!_s.custom_motion) return;     // still flying: it has not stuck to anything yet
                var _r = TAPE_RADIUS * _s.area;
                var _d = _s.damage;
                _s.damage *= TAPE_DAMAGE_MULT;
                pipeline_area_damage(_s, _s.x, _s.y, _r);
                _s.damage = _d;
                instance_create_depth(_s.x, _s.y, DEPTH_FX, obj_fx, { kind : "ring", radius : _r, colour : make_colour_rgb(200, 200, 120) });
                camera_shake(1);
                pipeline_end(_s, _inst);
            },
        },

        // I: a thin instant laser.
        BEAM_INSTANT : {
            spawn  : function(_s, _a) { pipeline_tag_handlers().BEAM_INSTANT.setup(_s); },
            setup  : function(_s)
            {
                _s.custom_motion = true; _s.hits_enemies = false; _s.hits_walls = false; _s.range = 0;
                _s.look = "beam"; _s.beam_pts = []; _s.beam_done = false; _s.beam_bounces = _s[$ "beam_bounces"] ?? 0;
            },
            flight : function(_s, _inst)
            {
                if (!_s.beam_done)
                {
                    _s.beam_done = true;
                    if (_s[$ "xfactor"] == true)
                    {
                        // X-Factor: both lasers as a cross through you, both ways.
                        _s.beam_pts = [];
                        for (var i = 0; i < 4; i++)
                        {
                            var _p = pipeline_beam(_s, _s.x, _s.y, _s.aim + DIAG_ANGLE + i * 90, XFACTOR_LENGTH, 0, 0);
                            array_push(_s.beam_pts, _p);
                        }
                    }
                    else _s.beam_pts = [pipeline_beam(_s, _s.x, _s.y, _s.dir, BEAM_RANGE, _s.beam_bounces, 0)];
                }
                if (_s.life >= BEAM_SHOW_FRAMES) pipeline_end(_s, _inst);
            },
        },
        // \ and /: which diagonal (they run before BEAM_DIAGONAL in the key's tags).
        DIAG_BACK    : { spawn : function(_s, _a) { _s.dir -= DIAG_ANGLE; } },
        DIAG_FORWARD : { spawn : function(_s, _a) { _s.dir += DIAG_ANGLE; } },
        // \ and /: a diagonal laser (the beam itself is I-Beam's).
        BEAM_DIAGONAL : {
            spawn  : function(_s, _a) { pipeline_tag_handlers().BEAM_INSTANT.setup(_s); _s.look = "beam_diag"; },
            flight : function(_s, _inst) { pipeline_tag_handlers().BEAM_INSTANT.flight(_s, _inst); },
        },
        // \: its laser ricochets off walls.
        BEAM_RICOCHET : { spawn : function(_s, _a) { _s.beam_bounces = BEAM_BOUNCES; } },
        // Added by X-Factor (\ + /): the laser becomes the cross.
        X_FACTOR : { spawn : function(_s, _a) { _s.xfactor = true; _s.look = "xfactor"; } },

        // L: a laser pointer beam that sweeps toward your aim and follows it.
        BEAM_SWEEP : {
            spawn  : function(_s, _a)
            {
                _s.custom_motion = true; _s.hits_enemies = false; _s.hits_walls = false; _s.range = 0; _s.immortal = true;
                _s.look = "sweep"; _s.beam_pts = []; _s.dir -= SWEEP_START;
            },
            flight : function(_s, _inst)
            {
                if (!instance_exists(_s.owner) || _s.life > SWEEP_FRAMES) { pipeline_end(_s, _inst); return; }
                var _c = _s.owner.carriage;
                var _o = _c.shot_origin();
                _s.x = _o[0]; _s.y = _o[1];
                _s.dir += clamp(angle_difference(_c.aim_dir, _s.dir), -SWEEP_TURN, SWEEP_TURN);
                _s.beam_pts = [pipeline_beam(_s, _s.x, _s.y, _s.dir, BEAM_RANGE, 0, SWEEP_TICK)];
            },
        },

        // O: an expanding ring centred on you.
        RING_BLAST : {
            spawn  : function(_s, _a)
            {
                _s.custom_motion = true; _s.hits_enemies = false; _s.hits_walls = false; _s.range = 0;
                _s.look = "oring"; _s.ring_r = 0;
            },
            flight : function(_s, _inst)
            {
                if (instance_exists(_s.owner)) { _s.x = _s.owner.x; _s.y = _s.owner.y - SHOT_ORIGIN_LIFT; }
                var _k = min(1, _s.life / RING_FRAMES);
                _s.ring_r = RING_MAX_RADIUS * _s.area * (1 - power(1 - _k, 2));
                var _r = _s.ring_r;
                var _hits = [];
                with (obj_enemy_parent) if (can_be_hit() && !array_contains(_s.hit_list, id) && point_distance(_s.x, _s.y, x, y - SHOT_ORIGIN_LIFT) <= _r + 4) array_push(_hits, id);
                for (var i = 0; i < array_length(_hits); i++) pipeline_touch(_s, _hits[i]);
                if (_s.life >= RING_FRAMES) pipeline_end(_s, _inst);
            },
        },

        // F: flagged enemies take bonus damage.
        FLAG : {
            spawn  : function(_s, _a) { _s.look = "flag"; },
            impact : function(_s, _target) { _target.status_add("flag", FLAG_FRAMES); },
        },
        // G: roots the target briefly.
        ROOT : {
            spawn  : function(_s, _a) { _s.look = "glue"; },
            impact : function(_s, _target) { _target.status_add("root", ROOT_FRAMES); },
        },
        // H: leaves a burning line along its path.
        BURN_TRAIL : {
            spawn  : function(_s, _a) { _s.look = "highlight"; _s.trail_at = 0; },
            flight : function(_s, _inst)
            {
                if (_s.travelled - _s.trail_at < HIGHLIGHT_EVERY) return;
                _s.trail_at = _s.travelled;
                pipeline_field(_s, "burn", HIGHLIGHT_RADIUS, HIGHLIGHT_FRAMES);
            },
        },
        // K: a recoil shove on you.
        RECOIL : {
            spawn : function(_s, _a)
            {
                if (!instance_exists(_s.owner) || !variable_instance_exists(_s.owner, "push_x")) return;
                _s.owner.push_x -= lengthdir_x(RECOIL_PUSH, _s.dir);
                _s.owner.push_y -= lengthdir_y(RECOIL_PUSH, _s.dir);
            },
        },
        // Z: the target sleeps; sleeping enemies take bonus damage.
        SLEEP : {
            spawn  : function(_s, _a) { _s.look = "dart"; },
            impact : function(_s, _target) { _target.status_add("sleep", SLEEP_FRAMES); },
        },
        // X: a very short range, very high damage slash in front of you.
        SLASH_SHORT : {
            spawn  : function(_s, _a)
            {
                _s.custom_motion = true; _s.hits_enemies = false; _s.hits_walls = false; _s.range = 0;
                _s.look = "slash"; _s.slashed = false;
            },
            flight : function(_s, _inst)
            {
                if (!_s.slashed)
                {
                    _s.slashed = true;
                    var _r = SLASH_RANGE * _s.area;
                    var _hits = [];
                    with (obj_enemy_parent)
                    {
                        if (!can_be_hit()) continue;
                        var _d = point_distance(_s.x, _s.y, x, y - SHOT_ORIGIN_LIFT);
                        if (_d <= _r + 6 && abs(angle_difference(point_direction(_s.x, _s.y, x, y - SHOT_ORIGIN_LIFT), _s.dir)) <= SLASH_ARC / 2) array_push(_hits, id);
                    }
                    for (var i = 0; i < array_length(_hits); i++) pipeline_touch(_s, _hits[i]);
                }
                if (_s.life >= SLASH_FRAMES) pipeline_end(_s, _inst);
            },
        },
        // C: splashes a corrosive puddle that deals damage over time.
        CORROSIVE_PUDDLE : {
            spawn  : function(_s, _a) { _s.look = "coffee"; _s.splashed = false; },
            impact : function(_s, _target) { pipeline_tag_handlers().CORROSIVE_PUDDLE.drop(_s); },
            expire : function(_s, _inst) { pipeline_tag_handlers().CORROSIVE_PUDDLE.drop(_s); },
            drop   : function(_s) { if (_s.splashed) return; _s.splashed = true; pipeline_field(_s, "corrode", CORRODE_RADIUS, CORRODE_FRAMES); },
        },
        // V: pulls nearby enemies toward the impact point.
        VACUUM : {
            spawn  : function(_s, _a) { _s.look = "vacuum"; _s.sucked = false; },
            impact : function(_s, _target) { pipeline_tag_handlers().VACUUM.drop(_s); },
            expire : function(_s, _inst) { pipeline_tag_handlers().VACUUM.drop(_s); },
            drop   : function(_s) { if (_s.sucked) return; _s.sucked = true; pipeline_field(_s, "vacuum", VACUUM_RADIUS, VACUUM_FRAMES); },
        },
        // N: sticks to the target; each note makes it take 10% more damage, stacking.
        STICKY_NOTE : {
            spawn  : function(_s, _a) { _s.look = "note"; },
            impact : function(_s, _target) { _target.status_add("sticky", -1, 1); },
        },
        // Ctrl+X marks cutting keys with this; Ctrl+X does the rest (CUT_SALVAGE).
        CUTTING : {},

        // Added by AltGr below the key: its shots also burn.
        BURN : { impact : function(_s, _target) { _target.status_add("burn", BURN_FRAMES); } },
        // Added by Space below the key: bigger area and more knockback.
        AREA_UP : { spawn : function(_s, _a) { _s.size *= SPACE_AREA_MULT; _s.scale *= SPACE_AREA_MULT; _s.area *= SPACE_AREA_MULT; _s.knock *= SPACE_KNOCK_MULT; } },

        // ! (Shift + 1): "Alert!" high-crit shockwave that stuns and frightens nearby enemies.
        ALERT_SHOCKWAVE : {
            spawn  : function(_s, _a)
            {
                _s.custom_motion = true; _s.hits_enemies = false; _s.hits_walls = false; _s.range = 0;
                _s.look = "alert"; _s.alerted = false; _s.crit = true; _s.damage *= ALERT_DAMAGE_MULT * CRIT_MULT;
            },
            flight : function(_s, _inst)
            {
                if (instance_exists(_s.owner)) { _s.x = _s.owner.x; _s.y = _s.owner.y - SHOT_ORIGIN_LIFT; }
                if (!_s.alerted)
                {
                    _s.alerted = true;
                    var _r = ALERT_RADIUS * _s.area;
                    var _hits = [];
                    with (obj_enemy_parent) if (can_be_hit() && point_distance(_s.x, _s.y, x, y - SHOT_ORIGIN_LIFT) <= _r) array_push(_hits, id);
                    for (var i = 0; i < array_length(_hits); i++)
                    {
                        if (!pipeline_touch(_s, _hits[i])) continue;
                        _hits[i].stun(KEY_STUN_FRAMES);
                        _hits[i].status_add("fear", FEAR_FRAMES);
                    }
                    camera_shake(2);
                }
                if (_s.life >= 14) pipeline_end(_s, _inst);
            },
        },
        // * (Shift + 8): an eight-way star.
        STAR_BURST : { spawn : function(_s, _a) { _s.count = STAR_COUNT; _s.spread = 360 - 360 / STAR_COUNT; _s.look = "star"; } },
        // ? (Shift + /): a wildcard. Mimics an unequipped stash key, or rolls an effect it applies on impact.
        WILDCARD : {
            spawn  : function(_s, _a)
            {
                var _pool = [];
                if (instance_exists(obj_game))
                {
                    var _st = stash_state();
                    for (var i = 0; i < array_length(_st); i++)
                    {
                        var _k = keycap_get(_st[i].key);
                        if (_k.kind == KEY_KIND.SHOT && !board_owns(_k.id)) array_push(_pool, _st[i]);
                    }
                }
                if (array_length(_pool) > 0 && random(1) < WILD_MIMIC_CHANCE)
                {
                    var _pick = _pool[irandom(array_length(_pool) - 1)];
                    var _mk = keycap_get(_pick.key);
                    // The mimic keeps the ? shot's output (tier, gold, Overclock) and adds the stash key's own tier.
                    pipeline_fire(_mk, _s.damage / SHOT_DAMAGE * board_tier_mult(_pick.tier), _s.x, _s.y, _s.dir, _s.owner, {});
                    _s.note = "MIMICS " + _mk.label;
                    _s.dead = true;
                    return;
                }
                _s.wild = choose("burn", "poison", "freeze", "charm", "plant");
                _s.note = string_upper(_s.wild);
                _s.look = "wild";
            },
            impact : function(_s, _target)
            {
                if (_s.wild == "plant") _target.transmute();
                else _target.status_add(_s.wild, WILD_FRAMES);
            },
        },

        // ------------------------------------------------------------ shortcut tags (added by scr_shortcuts)
        // Ctrl+A: projectile size and area radius x2.5.
        SELECT_ALL : { spawn : function(_s, _a) { _s.size *= SELECT_ALL_MULT; _s.scale *= SELECT_ALL_MULT; _s.area *= SELECT_ALL_MULT; } },
        // Ctrl+F: marks the enemy it hits; later shots curve sharply toward the marked target.
        MARK_ON_HIT : { impact : function(_s, _target) { shortcut_mark(_target); } },
        CURVE_TO_MARK : {
            flight : function(_s, _inst)
            {
                if (_s.custom_motion || !instance_exists(obj_player)) return;
                var _m = obj_player.mark_target;
                if (_m == noone || !instance_exists(_m) || !_m.can_be_hit() || array_contains(_s.hit_list, _m)) return;
                pipeline_turn_toward(_s, _m.x, _m.y - SHOT_ORIGIN_LIFT, MARK_TURN);
            },
        },
        // Steering (Fn + W, A, S, D): shots bend toward enemies in the quadrant of each arrow key you own.
        STEER : {
            flight : function(_s, _inst)
            {
                if (_s.custom_motion || !instance_exists(obj_player)) return;
                var _dirs = shortcut_steer_dirs();
                if (array_length(_dirs) == 0) return;
                var _px = obj_player.x, _py = obj_player.y;
                var _best = noone, _bd = STEER_RANGE;
                with (obj_enemy_parent)
                {
                    if (!can_be_hit() || array_contains(_s.hit_list, id)) continue;
                    var _ed = point_direction(_px, _py, x, y);
                    var _in = false;
                    for (var i = 0; i < array_length(_dirs); i++) if (abs(angle_difference(_ed, _dirs[i])) <= 45) { _in = true; break; }
                    if (!_in) continue;
                    var _d = point_distance(_s.x, _s.y, x, y);
                    if (_d < _bd) { _bd = _d; _best = id; }
                }
                if (_best != noone)
                {
                    pipeline_turn_toward(_s, _best.x, _best.y - SHOT_ORIGIN_LIFT, STEER_TURN);
                    if (_s[$ "steered"] != true) { _s.steered = true; shortcut_announce("SC_STEERING"); }
                }
            },
        },
        // Ctrl+X: close-range or cutting hits slice a chunk off and may drop coolant or caffeine.
        CUT_SALVAGE : {
            impact : function(_s, _target)
            {
                var _close = instance_exists(_s.owner) && point_distance(_s.owner.x, _s.owner.y, _target.x, _target.y) <= CUT_RANGE;
                if (!_close && !array_contains(_s.tags, "CUTTING")) return;
                shortcut_cut(_target);
            },
        },

        // Set by Backspace on the last shot: home back to the owner, pass through everything, cool Heat on arrival.
        REWIND : {
            flight : function(_s, _inst)
            {
                if (!instance_exists(_s.owner)) { pipeline_end(_s, _inst); return; }
                var _ox = _s.owner.x, _oy = _s.owner.y - SHOT_ORIGIN_LIFT;
                _s.dir = point_direction(_s.x, _s.y, _ox, _oy);
                if (point_distance(_s.x, _s.y, _ox, _oy) <= _s.speed + 2)
                {
                    with (_s.owner) heat_add(-REWIND_COOL);
                    pipeline_end(_s, _inst);
                }
            },
            impact : function(_s, _target) { _s.keep = true; },
        },
    };
    return handlers;
}

// ====================================================================== drawing
// Placeholder looks: simple shapes, one per tag family, so shot types are easy to tell apart.

function pipeline_draw(_s)
{
    var _x = _s.x, _y = _s.y - _s.z;
    var _r = _s.size;
    var _k = _s.scale;
    if (array_contains(_s.tags, "REWIND"))
    {
        // Rewinding: a white ghost of the shot with a short tail toward where it came from
        draw_set_alpha(0.5);
        draw_set_colour(make_colour_rgb(140, 235, 255));
        draw_line_width(_x, _y, _x - lengthdir_x(8, _s.dir), _y - lengthdir_y(8, _s.dir), 2);
        draw_set_alpha(1);
    }
    if (_s.halo >= 0 || _s.crit)
    {
        // Doubled, charged or critical: a coloured ring behind the shot
        ui_draw_ring(_x, _y, _r + 2.5 * _k, 1, _s.crit ? make_colour_rgb(255, 110, 40) : _s.halo, 0.8);
    }
    if (_s.echo) draw_set_alpha(0.55);     // a Quote repeat: a ghost of the original
    switch (_s.look)
    {
        case "plain":       // no keycaps: a small grey click
            draw_set_colour(make_colour_rgb(150/4, 150/4, 165/4));
            draw_circle(_x, _y, max(1, _r * 0.8) * 2, false);
			draw_set_colour(make_colour_rgb(150, 150, 165));
            draw_circle(_x, _y, max(1, _r * 0.8), false);
            break;
        case "tack":        // T: a silver pin with a red head
            draw_set_colour(c_silver);
            draw_line_width(_x - lengthdir_x(6 * _k, _s.dir), _y - lengthdir_y(6 * _k, _s.dir), _x, _y, _k);
            draw_set_colour(c_red);
            draw_circle(_x, _y, 1.5 * _k, false);
            break;
        case "rubber":      // R: an orange ball with a dark rim
            draw_set_colour(make_colour_rgb(110, 40, 20));
            draw_circle(_x, _y, _r + 1, false);
            draw_set_colour(make_colour_rgb(255, 140, 40));
            draw_circle(_x, _y, _r, false);
            break;
        case "streak":      // W: a cyan streak that lengthens as it speeds up
            var _len = 2 + _s.speed * 1.6;
            draw_set_colour(make_colour_rgb(80, 220, 255));
            draw_line_width(_x - lengthdir_x(_len, _s.dir), _y - lengthdir_y(_len, _s.dir), _x, _y, 2);
            draw_set_colour(c_white);
            draw_circle(_x, _y, 1, false);
            break;
        case "puff":        // A: yellow puffs that grow and fade
            var _k = (_s.range > 0) ? _s.travelled / _s.range : 0;
            draw_set_alpha(1 - _k * 0.8);
            draw_set_colour(make_colour_rgb(255, 230, 90));
            draw_circle(_x, _y, _r + _k * 3, false);
            draw_set_alpha(1);
            break;
        case "staple":      // S: a ground shadow plus a grey staple in the air
            draw_set_alpha(0.35);
            draw_set_colour(c_black);
            draw_ellipse(_s.x - 3, _s.y - 1.5, _s.x + 3, _s.y + 1.5, false);
            draw_set_alpha(1);
            draw_set_colour(make_colour_rgb(70, 70, 85));
            draw_rectangle(_x - 3, _y - 2, _x + 3, _y + 1, false);
            draw_set_colour(make_colour_rgb(200, 205, 215));
            draw_rectangle(_x - 2, _y - 1, _x + 2, _y, false);
            break;
        case "donut":       // D: a big pink ring
            draw_set_colour(make_colour_rgb(255, 120, 190));
            ui_draw_ring(_x, _y, _r, 2.5, make_colour_rgb(255, 120, 190), 1);
            draw_set_colour(make_colour_rgb(255, 230, 160));
            draw_circle(_x, _y - _r * 0.4, 1, false);
            break;
        case "fork":        // Y: a green chevron
            var _a = _s.dir;
            draw_set_colour(make_colour_rgb(110, 230, 110));
            draw_triangle(_x + lengthdir_x(4, _a), _y + lengthdir_y(4, _a),
                          _x + lengthdir_x(3, _a + 140), _y + lengthdir_y(3, _a + 140),
                          _x + lengthdir_x(3, _a - 140), _y + lengthdir_y(3, _a - 140), false);
            break;
        case "boomerang":   // U: a spinning purple V
            var _spin = _s.life * 25;
            draw_set_colour(make_colour_rgb(190, 120, 255));
            draw_line_width(_x, _y, _x + lengthdir_x(5, _spin), _y + lengthdir_y(5, _spin), 2);
            draw_line_width(_x, _y, _x + lengthdir_x(5, _spin + 100), _y + lengthdir_y(5, _spin + 100), 2);
            break;
        case "fullstop":    // Full Stop: a heavy black dot with a white rim
            draw_set_colour(c_white);
            draw_circle(_x, _y, _r + 1, false);
            draw_set_colour(make_colour_rgb(20, 20, 28));
            draw_circle(_x, _y, _r, false);
            break;
        case "jam":         // J: a crumpled sheet of paper
            draw_set_colour(make_colour_rgb(235, 235, 225));
            draw_rectangle(_x - 2 * _k, _y - 2 * _k, _x + 2 * _k, _y + 2 * _k, false);
            draw_set_colour(make_colour_rgb(150, 150, 160));
            draw_point(_x, _y);
            break;
        case "kick":        // K: an orange wedge
            draw_set_colour(make_colour_rgb(255, 150, 60));
            draw_triangle(_x + lengthdir_x(4, _s.dir), _y + lengthdir_y(4, _s.dir),
                          _x + lengthdir_x(3, _s.dir + 120), _y + lengthdir_y(3, _s.dir + 120),
                          _x + lengthdir_x(3, _s.dir - 120), _y + lengthdir_y(3, _s.dir - 120), false);
            break;
        case "queue":       // Q: a held shot hovering over you, waiting for the Return
            draw_set_colour(make_colour_rgb(255, 222, 130));
            draw_rectangle(_x - 2, _y - 2, _x + 2, _y + 2, true);
            draw_set_colour(c_white);
            draw_point(_x, _y);
            break;
        case "plane":       // R: a white paper plane
            draw_set_colour(c_white);
            draw_triangle(_x + lengthdir_x(5, _s.dir), _y + lengthdir_y(5, _s.dir), _x + lengthdir_x(4, _s.dir + 150), _y + lengthdir_y(4, _s.dir + 150),
                          _x + lengthdir_x(4, _s.dir - 150), _y + lengthdir_y(4, _s.dir - 150), false);
            draw_set_colour(make_colour_rgb(160, 170, 190));
            draw_line(_x, _y, _x + lengthdir_x(4, _s.dir + 180), _y + lengthdir_y(4, _s.dir + 180));
            break;
        case "tape":        // T: a strip of tape (blinking once it has stuck)
            draw_set_colour((_s.custom_motion && (_s.life div 10) mod 2 == 0) ? make_colour_rgb(255, 90, 60) : make_colour_rgb(220, 210, 150));
            draw_line_width(_x - lengthdir_x(3, _s.dir + 90), _y - lengthdir_y(3, _s.dir + 90), _x + lengthdir_x(3, _s.dir + 90), _y + lengthdir_y(3, _s.dir + 90), 2);
            break;
        case "beam":        // I: a thin white laser like a text cursor
        case "beam_diag":   // \ and /: a magenta laser
        case "xfactor":     // X-Factor: a gold cross
        case "sweep":       // L: a red laser pointer with a dot
            var _bc = c_white;
            if (_s.look == "beam_diag") _bc = make_colour_rgb(255, 90, 220);
            if (_s.look == "xfactor") _bc = make_colour_rgb(255, 210, 80);
            if (_s.look == "sweep") _bc = make_colour_rgb(255, 50, 50);
            var _fade = (_s.look == "sweep") ? 1 : 1 - _s.life / (BEAM_SHOW_FRAMES + 1);
            for (var b = 0; b < array_length(_s.beam_pts); b++)
            {
                var _pts = _s.beam_pts[b];
                for (var p = 0; p < array_length(_pts) - 1; p++)
                {
                    draw_set_alpha(_fade * 0.6);
                    draw_set_colour(_bc);
                    draw_line_width(_pts[p][0], _pts[p][1], _pts[p + 1][0], _pts[p + 1][1], 3);
                    draw_set_alpha(_fade);
                    draw_set_colour(c_white);
                    draw_line(_pts[p][0], _pts[p][1], _pts[p + 1][0], _pts[p + 1][1]);
                }
                if (_s.look == "sweep" && array_length(_pts) > 0) { draw_set_colour(_bc); draw_circle(array_last(_pts)[0], array_last(_pts)[1], 2, false); }
            }
            break;
        case "oring":       // O: an expanding cyan ring around you
            ui_draw_ring(_x, _y, max(1, _s.ring_r), 2, make_colour_rgb(110, 220, 255), 1 - _s.life / (RING_FRAMES + 2));
            break;
        case "flag":        // F: a little red flag
            draw_set_colour(make_colour_rgb(200, 200, 200));
            draw_line(_x, _y + 2, _x, _y - 4);
            draw_set_colour(c_red);
            draw_triangle(_x, _y - 4, _x + 4, _y - 3, _x, _y - 1, false);
            break;
        case "glue":        // G: a white glob of glue
            draw_set_colour(make_colour_rgb(240, 240, 230));
            draw_circle(_x, _y, _r + 0.5, false);
            draw_set_colour(make_colour_rgb(190, 190, 170));
            draw_circle(_x + 0.5, _y + 0.5, _r * 0.5, false);
            break;
        case "highlight":   // H: a fluorescent yellow nib
            draw_set_colour(make_colour_rgb(230, 255, 60));
            draw_line_width(_x - lengthdir_x(5, _s.dir), _y - lengthdir_y(5, _s.dir), _x, _y, 3);
            break;
        case "dart":        // Z: a blue sleep dart
            draw_set_colour(make_colour_rgb(150, 170, 255));
            draw_line_width(_x - lengthdir_x(5, _s.dir), _y - lengthdir_y(5, _s.dir), _x, _y, 1);
            draw_set_colour(make_colour_rgb(255, 120, 200));
            draw_circle(_x - lengthdir_x(5, _s.dir), _y - lengthdir_y(5, _s.dir), 1, false);
            break;
        case "slash":       // X: a quick white arc in front of you
            draw_set_alpha(1 - _s.life / (SLASH_FRAMES + 1));
            draw_set_colour(c_white);
            for (var a = -SLASH_ARC / 2; a < SLASH_ARC / 2; a += 10)
            {
                var _rr = SLASH_RANGE * _s.area;
                draw_line_width(_x + lengthdir_x(_rr, _s.dir + a), _y + lengthdir_y(_rr, _s.dir + a), _x + lengthdir_x(_rr, _s.dir + a + 10), _y + lengthdir_y(_rr, _s.dir + a + 10), 2);
            }
            break;
        case "coffee":      // C: a brown splash with steam
            draw_set_colour(make_colour_rgb(120, 70, 30));
            draw_circle(_x, _y, _r + 0.5, false);
            draw_set_colour(make_colour_rgb(200, 150, 90));
            draw_point(_x - 1, _y - 1);
            break;
        case "vacuum":      // V: a grey swirl
            draw_set_colour(make_colour_rgb(170, 170, 190));
            for (var a = 0; a < 3; a++) draw_line(_x, _y, _x + lengthdir_x(4, _s.life * 30 + a * 120), _y + lengthdir_y(4, _s.life * 30 + a * 120));
            break;
        case "note":        // N: a yellow sticky note
            draw_set_colour(make_colour_rgb(255, 240, 110));
            draw_rectangle(_x - 2, _y - 2, _x + 2, _y + 2, false);
            break;
        case "alert":       // !: a yellow shockwave with a "!"
            ui_draw_ring(_x, _y, ALERT_RADIUS * _s.area * min(1, _s.life / 6), 3, make_colour_rgb(255, 240, 90), 1 - _s.life / 15);
            ui_text_draw_outlined(_x - 1, _y - 14, "!", make_colour_rgb(255, 240, 90), c_black);
            break;
        case "star":        // *: gold stars
            draw_set_colour(make_colour_rgb(255, 220, 90));
            for (var a = 0; a < 4; a++) draw_line(_x - lengthdir_x(2.5, a * 45), _y - lengthdir_y(2.5, a * 45), _x + lengthdir_x(2.5, a * 45), _y + lengthdir_y(2.5, a * 45));
            break;
        case "wild":        // ?: a shot in the colour of what it rolled
            var _wc = make_colour_rgb(255, 140, 40);
            switch (_s.wild) { case "poison": _wc = make_colour_rgb(120, 230, 90); break; case "freeze": _wc = make_colour_rgb(140, 210, 255); break;
                               case "charm": _wc = make_colour_rgb(255, 130, 200); break; case "plant": _wc = make_colour_rgb(80, 170, 80); break; }
            draw_set_colour(_wc);
            draw_circle(_x, _y, _r + 1, false);
            draw_set_colour(c_white);
            draw_point(_x, _y);
            break;
        case "mini":        // 8's burst: tiny white sparks
            draw_set_colour(make_colour_rgb(255, 250, 200));
            draw_circle(_x, _y, max(1, _r), false);
            break;
        default:            // pellet
            draw_set_colour(c_white);
            draw_circle(_x, _y, _r, false);
            break;
    }
    draw_set_alpha(1);
    draw_set_colour(c_white);
}
