/// obj_carriage: the typing cursor. Owned by the player (owner is set on creation).
// Holding an arrow key aims that way and types the board: row 1 left to right, a Carriage Return, row 2 ...
// row 4, then loops. One typed key per beat. Keys that are not typed ("What gets typed")
// and empty sockets are skipped instantly, and rows with nothing to type are skipped.
// With no typed keys on the board at all, each beat fires the plain shot instead.
//
// Every key typed is reported as an event (emit): obj_keystroke shows it beside the player (stamps, callouts,
// the paper tape). A "dry" carriage (dry = true on creation) fires nothing and touches nothing in the world:
// it only records the events in `log`. The self-tests and the board menu's Test fire step one with sim_step().

enum CARRIAGE_STATE
{
    IDLE,           // no arrow held (cursor waits, then resets)
    TYPING,         // an arrow held
}

if (!variable_instance_exists(id, "dry")) dry = false;
log           = [];     // events recorded (dry carriages)
sim_frame     = 0;      // frames stepped (events carry the frame they happened on)
cap_counts    = {};     // capacitor activations, for a dry carriage (a live one counts in obj_game.run)

state         = CARRIAGE_STATE.IDLE;
row           = 0;      // 0..3 = board rows 1..4
cursor_col    = -1;     // column of the last key typed on this row; -1 = start of the line
keys_on_row   = 0;      // keys typed on the current line so far (sizes the Return)
beat          = 0;      // frames until the next key may be typed
release_timer = 0;
line_serial   = 0;      // increases every new line (Comma finds the shots fired on its own line)
row_unbroken  = false;  // fire held without a break since this row began (Comma's rhythm bonus)
espresso_timer = 0;     // Espresso fire-rate boost left
idle_frames   = 0;      // frames since the last typed key (Heat vents when this is high)
typed_count   = 0;      // keys typed this run, and Carriage Returns fired (the tutorial reads these)
return_count  = 0;
last_shot     = noone;  // the most recent shot instance (Backspace rewinds it)
loop_serial   = 0;      // increases every full loop of the board (key 1's "first shot each loop")
one_used      = {};     // key 1: socket -> loop_serial it last tripled on
crit_count    = {};     // key 5: socket -> shots boosted so far
bank          = {};     // key 6: socket -> charges banked
bank_timer    = 0;
fire_queue    = [];     // delayed shots (key 2's second shot, key 6's dump): { key, mult, mods, delay }
pending_power = 1;      // the next typed key's power (Tab's double, Semicolon's charge); cleared at the Return
pending_halo  = -1;     // and the ring its shots wear
pending_notes = [];     // and the callouts that explain it ("BOOST", "CHARGED")
snap_pending  = false;  // Tab: the key it doubles fires from beside the target (set when Tab is typed)
snap_now      = false;  // ... armed once Tab's skip has happened, used by the next shot key
indent_pending = false; // Tab: skip the next typed key
row_last_shot = undefined;  // Quote: { key, socket } of the last shot key typed on this line
beat_extra    = 0;      // Semicolon's pause, added to the next beat
group_power   = 1;      // a bracket volley's share of the power that was waiting at its [
group_halo    = -1;
group_notes   = [];
group_members = [];     // key events of the volley being typed
group_serial  = 0;

// Aim (arrow keys): four directions only. The most recently pressed arrow that is still held wins.
aiming  = false;
aim_dir = 270;
arrows_held = [];       // indexes into the arrow table, oldest first

// Read by the board strip (obj_hud)
current_socket = -1;    // socket typed most recently
key_flash      = 0;     // frames left on the "key lit" flash
return_row     = -1;    // row whose Carriage Return just fired
return_flash   = 0;
plain_flash    = 0;

/// Report something the carriage did. Live carriages pass it to obj_keystroke; dry ones keep it.
emit = function(_ev)
{
    _ev.frame = sim_frame;
    _ev.loop = loop_serial;
    if (dry) { array_push(log, _ev); return; }
    with (obj_keystroke) receive(_ev);
};

/// A callout: a word shown next to a key's stamp, and the plain-words reason the Test fire caption uses.
/// _cat picks the colour: "boost" (keys above), "flow" (Tab, Comma, Quote, Semicolon, brackets), "caps" (Shift),
/// "gold", "emp", "warn".
note = function(_word, _why, _cat)
{
    return { word : _word, why : _why, cat : _cat };
};

/// The next socket to type on a row after column _after_col: { socket, upper, symbol } or undefined. A Shift
/// (UPPERCASE) passed on the way capitalises it without using a beat. Left Shift (SHIFTED_SYMBOLS) also gives
/// symbols their shifted form: a 1 or 8 right after it is typed as ! or *, and a / it capitalises becomes ?.
/// symbol is that symbol's keycap, or undefined. Outside a volley a ] has nothing to close, so it is passed like
/// a passive key (_in_group = false).
next_in_row = function(_row, _after_col, _in_group = false)
{
    var _cells = board_row_sockets(_row);
    var _upper = false;
    var _symbols = false;
    for (var i = _after_col + 1; i < array_length(_cells); i++)
    {
        var _k = board_keycap(_cells[i]);
        if (_k == undefined) continue;
        if (keycap_has_tag(_k, "UPPERCASE")) { _upper = true; _symbols = keycap_has_tag(_k, "SHIFTED_SYMBOLS"); continue; }
        var _bang = board_shift_symbol(_cells[i]);
        if (_bang != undefined) return { socket : _cells[i], upper : false, symbol : _bang };
        if (!keycap_is_typed(_k)) continue;
        if (!_in_group && keycap_has_tag(_k, "GROUP_CLOSE")) continue;
        var _sym = (_upper && _symbols) ? keycap_shifted_form(_k) : undefined;
        return { socket : _cells[i], upper : _upper && _sym == undefined, symbol : _sym };
    }
    return undefined;
};

/// Is a keycap with this tag in a socket next to (left, right, above, below) this one?
next_to_tag = function(_socket, _tag)
{
    var _n = board_neighbours(_socket);
    var _list = [_n.left, _n.right, _n.above, _n.below];
    for (var i = 0; i < 4; i++)
    {
        var _k = (_list[i] >= 0) ? board_keycap(_list[i]) : undefined;
        if (_k != undefined && keycap_has_tag(_k, _tag)) return true;
    }
    return false;
};

/// Where shots leave from: chest height, or the feet if the chest is inside a wall face.
shot_origin = function()
{
    var _ox = owner.x, _oy = owner.y - SHOT_ORIGIN_LIFT;
    if (position_meeting(_ox, _oy, obj_wall)) _oy = owner.y - 2;
    return [_ox, _oy];
};

/// Frames per beat: Espresso, caffeine, Overclock and Caps Lock mode all speed typing up.
beat_length = function()
{
    var _b = CARRIAGE_BEAT_FRAMES;
    if (espresso_timer > 0 || owner.caffeine_timer > 0) _b /= ESPRESSO_FIRE_MULT;
    if (owner.overclocked) _b /= OVERCLOCK_FIRE_MULT;
    if (owner.caps_mode) _b /= CAPS_FIRE_MULT;
    return max(2, round(_b));
};

output_mult = function(_socket)
{
    return board_output_mult(_socket) * global_mult();
};
/// Output from your state rather than the socket: Heat Overclock and Caps Lock mode.
global_mult = function()
{
    return (owner.overclocked ? OVERCLOCK_DAMAGE_MULT : 1) * (owner.caps_mode ? CAPS_OUTPUT_MULT : 1);
};

/// Fire a shot key through the pipeline. Shots inherit a little of the player's movement (strafing bends them).
fire = function(_key, _mult, _mods)
{
    if (dry)
    {
        var _id = is_string(_key) ? _key : _key.id;
        emit({ type : "shot", key : _id, mult : _mult, socket : _mods[$ "socket"] ?? -1, upper : _mods[$ "upper"] ?? false,
               echo : _mods[$ "echo"] ?? false, crit : _mods[$ "crit"] ?? false, jackpot : _mods[$ "jackpot"] ?? false,
               extra_tags : _mods[$ "extra_tags"] ?? [] });
        return [];
    }
    var _o = shot_origin();
    _mods.inherit_x = owner.hsp * SHOT_INHERIT;
    _mods.inherit_y = owner.vsp * SHOT_INHERIT;
    var _shots = pipeline_fire(_key, _mult, _o[0], _o[1], aim_dir, owner, _mods);
    if (array_length(_shots) > 0) last_shot = _shots[array_length(_shots) - 1];
    return _shots;
};

/// No typed keys on the board: a bare switch click. It counts as a key on the line, so Enter can Return it.
fire_plain = function()
{
    fire(keycap_plain_shot(), global_mult(), {});
    owner.heat_add(PLAIN_HEAT);
    if (!dry) sfx_plain_click(owner.heat);
    plain_flash = UI_KEY_FLASH_FRAMES;
    idle_frames = 0;
    keys_on_row += PLAIN_LINE_KEYS;
    beat = beat_length();
    emit({ type : "plain" });
};

/// Fire a shot key with everything the board around it adds: the keys above it (number keys, Zero), a Shift
/// beside it, a capital from Left Shift, and the pending power (Tab, Semicolon). _ctx comes from boosts_for().
fire_key = function(_key, _socket, _mult, _upper, _ctx, _halo)
{
    var _mods = { upper : _upper, shift_boost : next_to_tag(_socket, "SHIFT_NEIGHBOURS"), socket : _socket, line : line_serial,
                  extra_tags : _ctx.tags, halo : _halo };
    if (snap_now)
    {
        // Tab's spawn snap: the doubled key fires from just in front of the target instead of from you.
        snap_now = false;
        var _sp = snap_point();
        if (_sp != undefined) { _mods.origin = _sp; _mods.snapped = true; }
    }
    var _first = variable_clone(_mods);
    if (_ctx.mods[$ "crit"] == true) _first.crit = true;
    if (_ctx.mods[$ "jackpot"] == true) _first.jackpot = true;
    fire(_key, _mult * _ctx.first_power, _first);
    for (var i = 1; i <= _ctx.repeats; i++) array_push(fire_queue, { key : _key, mult : _mult, mods : _mods, delay : DOUBLE_FIRE_DELAY * i });
    for (var i = 1; i <= _ctx.dump; i++) array_push(fire_queue, { key : _key, mult : _mult, mods : _mods, delay : BANK_DUMP_SPACING * i });
    row_last_shot = { key : _key, socket : _socket };
};

/// Run the boosts of every keycap above this socket (affects BELOW). See pipeline_boost_handlers.
boosts_for = function(_socket, _is_shot)
{
    var _ctx = { carriage : id, src : -1, src_label : "", is_shot : _is_shot, power : 1, first_power : 1, tags : [], mods : {},
                 repeats : 0, dump : 0, notes : [] };
    var _handlers = pipeline_boost_handlers();
    var _srcs = board_boost_sources(_socket);
    var _rail = board_rail_sources(_socket);     // Space and AltGr under the bottom typed row
    for (var i = 0; i < array_length(_rail); i++) array_push(_srcs, _rail[i]);
    for (var i = 0; i < array_length(_srcs); i++)
    {
        var _k = board_keycap(_srcs[i]);
        _ctx.src = _srcs[i];
        _ctx.src_label = _k.label;
        for (var j = 0; j < array_length(_k.tags); j++)
        {
            var _h = _handlers[$ _k.tags[j]];
            if (_h != undefined && (_is_shot || !_h.shots_only)) _h.apply(_ctx);
        }
    }
    return _ctx;
};

/// A callout for keys whose effect is worth naming when it fires (where it changes something).
effect_note = function(_key)
{
    static words = {
        QUEUE : ["QUEUED", "IS HELD OVER YOU; THE NEXT RETURN RELEASES TWO"],
        TAPE_DETONATE : ["TAPE", "STICKS AND BLOWS UP AT THE NEXT RETURN"],
        RING_BLAST : ["RING", "SENDS A RING OUT AROUND YOU"],
        BEAM_SWEEP : ["SWEEP", "SWEEPS A LASER IN TOWARD YOUR AIM"],
        RECOIL : ["KICK", "SHOVES YOU BACK"],
        ALERT_SHOCKWAVE : ["ALERT!", "STUNS AND FRIGHTENS EVERYTHING NEAR YOU"],
        STAR_BURST : ["STAR", "FIRES AN EIGHT-WAY STAR"],
    };
    for (var i = 0; i < array_length(_key.tags); i++)
    {
        var _w = words[$ _key.tags[i]];
        if (_w != undefined) return note(_w[0], _w[1], "effect");
    }
    return undefined;
};

/// Type one key. _in_group: part of a bracket volley (the [ sets the one beat for all of them).
/// _symbol: the shifted symbol it is typed as (Left Shift before it), or undefined.
type_socket = function(_socket, _upper, _in_group = false, _symbol = undefined)
{
    var _key = board_keycap(_socket);
    var _base_label = _key.label;
    if (_symbol != undefined) _key = _symbol;
    cursor_col = board_socket(_socket).col;
    current_socket = _socket;
    key_flash = UI_KEY_FLASH_FRAMES;
    keys_on_row++;
    typed_count++;
    idle_frames = 0;
    owner.heat_add(_key.heat);
    if (!dry) sfx_key_click(owner.heat);
    var _emp = capacitor_activate(_socket, !dry, dry ? cap_counts : undefined);

    var _is_shot = (_key.kind == KEY_KIND.SHOT);
    var _ctx = boosts_for(_socket, _is_shot);
    var _notes = _ctx.notes;
    // Power for this key: Zero above it, and Tab's double or Semicolon's charge if one is waiting.
    // A [ passes the waiting power on to its whole volley instead of using it itself.
    var _opens_group = !_in_group && keycap_has_tag(_key, "GROUP_OPEN");
    var _power = _ctx.power;
    var _halo = -1;
    if (!_opens_group)
    {
        _power *= pending_power;
        _halo = pending_halo;
        for (var i = 0; i < array_length(pending_notes); i++) array_push(_notes, pending_notes[i]);
        pending_power = 1;
        pending_halo = -1;
        pending_notes = [];
    }
    if (_in_group)
    {
        _power *= group_power;
        if (_halo < 0) _halo = group_halo;
        for (var i = 0; i < array_length(group_notes); i++) array_push(_notes, group_notes[i]);
    }
    var _mult = output_mult(_socket) * _power;
    if (board_socket(_socket).gold) array_push(_notes, note("GOLD", "IS ON A GOLD SOCKET (X2)", "gold"));

    if (_is_shot)
    {
        if (_symbol != undefined) array_push(_notes, note(_symbol.label, "IS TYPED AS " + _symbol.label + " (" + _base_label + " AFTER LEFT SHIFT)", "caps"));
        if (_upper) array_push(_notes, note("CAPS", "IS CAPITALISED BY SHIFT (BIGGER, DOUBLE DAMAGE)", "caps"));
        var _en = effect_note(_key);
        if (_en != undefined) array_push(_notes, _en);
        if (next_to_tag(_socket, "SHIFT_NEIGHBOURS")) array_push(_notes, note("PIERCE+", "IS NEXT TO A SHIFT (FASTER, PIERCES ONE MORE)", "caps"));
        fire_key(_key, _socket, _mult, _upper, _ctx, _halo);
        var _roll = pipeline_last_note();
        if (_roll != "") array_push(_notes, note(_roll, "ROLLED " + _roll, "effect"));
        if (shortcut_active("SC_X_FACTOR") && keycap_has_tag(_key, "BEAM_DIAGONAL") && !dry) shortcut_announce("SC_X_FACTOR", "X-FACTOR");
    }
    else
    {
        // Flow keys act on the sequence around them. Tags not built yet still take their beat.
        if (keycap_has_tag(_key, "ESPRESSO"))
        {
            espresso_timer = max(espresso_timer, ESPRESSO_FRAMES * _power);   // refreshed if typed again
            array_push(_notes, note("FASTER", "SPEEDS UP TYPING FOR A FEW SECONDS", "flow"));
        }

        if (keycap_has_tag(_key, "INDENT"))
        {
            // Tab: skip the next typed key, double the one after it (take_next does the skipping).
            indent_pending = true;
            snap_pending = keycap_has_tag(_key, "SPAWN_SNAP");
            pending_power *= INDENT_MULT * (_in_group ? _power / group_power : _power);
            pending_halo = make_colour_rgb(140, 235, 255);
            array_push(pending_notes, note("BOOST", "IS DOUBLED (TAB SKIPPED THE KEY BEFORE IT)", "flow"));
        }

        if (keycap_has_tag(_key, "CHARGE_NEXT"))
        {
            // Semicolon: a pause for effect, then the next key is charged.
            pending_power *= SEMICOLON_MULT * (_in_group ? _power / group_power : _power);
            pending_halo = make_colour_rgb(255, 222, 130);
            array_push(pending_notes, note("CHARGED", "IS CHARGED X2 (SEMICOLON BEFORE IT)", "flow"));
            beat_extra += SEMICOLON_PAUSE;
            if (!dry) instance_create_depth(owner.x, owner.y - SHOT_ORIGIN_LIFT, DEPTH_FX, obj_fx, { kind : "ring", radius : 10, colour : make_colour_rgb(255, 222, 130) });
        }

        if (keycap_has_tag(_key, "REPEAT_PREV"))
        {
            if (row_last_shot != undefined)
            {
                // Quote: the last shot key typed on this line again, at half power.
                var _rq = row_last_shot;
                var _qm = output_mult(_rq.socket) * QUOTE_MULT * _power;
                fire(_rq.key, _qm, { socket : _socket, line : line_serial, echo : true, shift_boost : next_to_tag(_rq.socket, "SHIFT_NEIGHBOURS") });
                var _ql = is_string(_rq.key) ? keycap_get(_rq.key).label : _rq.key.label;
                array_push(_notes, note("REPEAT", "REPEATS " + _ql + " AT HALF POWER", "flow"));
            }
            else array_push(_notes, note("NOTHING", "HAS NO SHOT BEFORE IT TO REPEAT", "warn"));
        }

        if (keycap_has_tag(_key, "COMMA_SPLIT"))
        {
            var _n = row_unbroken ? COMMA_SPLIT_RHYTHM : COMMA_SPLIT;
            var _prev = -1;
            var _cells = board_row_sockets(row);
            for (var i = board_socket(_socket).col - 1; i >= 0; i--)
            {
                var _ck = board_keycap(_cells[i]);
                if (_ck != undefined && _ck.kind == KEY_KIND.SHOT) { _prev = _cells[i]; break; }
            }
            if (_prev >= 0)
            {
                // The previous shot key's shots from this line split on impact.
                if (!dry)
                {
                    var _line = line_serial;
                    with (obj_shot)
                    {
                        if (shot != undefined && !shot.dead && shot.socket == _prev && shot.line == _line) pipeline_add_split(shot, _n);
                    }
                }
                emit({ type : "split", socket : _prev, n : _n, own : false });
                array_push(_notes, note("SPLIT", "SPLITS " + board_keycap(_prev).label + " INTO " + string(_n) + " ON IMPACT", "flow"));
            }
            else
            {
                // Nothing before it: the comma fires a small shot of its own that splits.
                var _own = fire(keycap_plain_shot(), _mult * COMMA_SHOT_DAMAGE / PLAIN_DAMAGE_MULT, { socket : _socket, line : line_serial });
                for (var j = 0; j < array_length(_own); j++) pipeline_add_split(_own[j].shot, _n);
                emit({ type : "split", socket : _socket, n : _n, own : true });
                array_push(_notes, note("SPLIT", "FIRES ITS OWN SHOT THAT SPLITS INTO " + string(_n), "flow"));
            }
        }

        if (keycap_has_tag(_key, "ERASE_SWEEP"))
        {
            if (!dry) instance_create_depth(owner.x, owner.y - SHOT_ORIGIN_LIFT, DEPTH_FX, obj_eraser, { follow : owner, dir : aim_dir });
            array_push(_notes, note("ERASE", "SWEEPS AWAY BULLETS AND REWINDS YOUR LAST SHOT", "flow"));
        }
        if (!dry && keycap_has_tag(_key, "REWIND_LAST_SHOT") && instance_exists(last_shot) && last_shot.shot != undefined
            && !last_shot.shot.dead && !array_contains(last_shot.shot.tags, "REWIND"))
        {
            pipeline_rewind(last_shot);
            last_shot.shot.damage *= _power;
        }
    }

    if (_emp)
    {
        array_push(_notes, note("EMP", "RELEASES AN EMP (CAPACITOR SOCKET, EVERY FIFTH)", "emp"));
        emit({ type : "emp", socket : _socket });
    }

    var _ev = { type : "key", socket : _socket, key : _key.id, label : _key.label, upper : _upper, shot : _is_shot,
                power : _power, notes : _notes, group : _in_group ? group_serial : -1 };
    emit(_ev);
    if (_in_group) array_push(group_members, _ev);

    if (_opens_group)
    {
        // [ : every key up to ] on this row fires now, as one volley, on this one beat.
        group_serial++;
        group_power = pending_power;
        group_halo = pending_halo;
        group_notes = pending_notes;
        group_members = [];
        pending_power = 1;
        pending_halo = -1;
        pending_notes = [];
        var _closed = false;
        while (true)
        {
            var _gn = take_next(row, cursor_col, true);
            if (_gn == undefined) break;
            var _gk = board_keycap(_gn.socket);
            if (keycap_has_tag(_gk, "GROUP_CLOSE"))
            {
                // The ] is part of the volley: lit, counted and paid for, but it adds no beat.
                cursor_col = board_socket(_gn.socket).col;
                current_socket = _gn.socket;
                keys_on_row++;
                typed_count++;
                owner.heat_add(_gk.heat);
                if (capacitor_activate(_gn.socket, !dry, dry ? cap_counts : undefined)) emit({ type : "emp", socket : _gn.socket });
                _closed = true;
                break;
            }
            type_socket(_gn.socket, _gn.upper, true, _gn.symbol);
        }
        emit({ type : "volley", members : group_members, closed : _closed });
        group_power = 1;
        group_halo = -1;
        group_notes = [];
        group_members = [];
    }
    if (!_in_group)
    {
        beat = beat_length() + beat_extra;
        beat_extra = 0;
    }
};

/// Where Tab's spawn snap puts a shot: just in front of the Tab target (target-swap), else the nearest enemy in
/// the aim direction. [x, y] or undefined (then it fires from you as usual).
snap_point = function()
{
    if (dry) return undefined;
    var _t = pipeline_tab_target();
    if (_t == noone)
    {
        var _o = shot_origin();
        var _best = BEAM_RANGE;
        var _ad = aim_dir;
        with (obj_enemy_parent)
        {
            if (!can_be_hit()) continue;
            var _d = point_distance(_o[0], _o[1], x, y);
            if (_d < _best && abs(angle_difference(point_direction(_o[0], _o[1], x, y), _ad)) <= 45) { _best = _d; _t = id; }
        }
    }
    if (_t == noone) return undefined;
    var _back = aim_dir + 180;
    return [_t.x + lengthdir_x(TAB_SNAP_GAP, _back), _t.y - SHOT_ORIGIN_LIFT + lengthdir_y(TAB_SNAP_GAP, _back)];
};

/// The Carriage Return. Needs a keycap with CARRIAGE_RETURN (Enter) on the board.
carriage_return = function()
{
    var _enter = board_find_tag("CARRIAGE_RETURN");
    if (_enter < 0) return;
    var _tier = board_slot(_enter).tier;
    var _mult = board_tier_mult(_tier);
    var _n = keys_on_row;

    if (!dry)
    {
        // Every Return fires the shockwave, scaled by the keys typed and Enter's tier.
        var _radius = (RETURN_RADIUS_BASE + RETURN_RADIUS_PER_KEY * _n) * (1 + (_mult - 1) * RETURN_RADIUS_TIER);
        var _damage = (RETURN_DAMAGE_BASE + RETURN_DAMAGE_PER_KEY * _n) * _mult;
        instance_create_depth(owner.x, owner.y - SHOT_ORIGIN_LIFT * 0.5, DEPTH_FX, obj_shockwave,
            { follow : owner, radius_max : _radius, damage : _damage });

        // Heat 70+: chain lightning between the last three enemies hit, and loose keycaps are yanked toward you.
        if (owner.heat >= HEAT_TIER_2)
        {
            var _pts = [[owner.x, owner.y - SHOT_ORIGIN_LIFT]];
            var _hits = owner.recent_hits;
            for (var i = array_length(_hits) - 1; i >= 0; i--)
            {
                var _e = _hits[i];
                if (!instance_exists(_e) || !_e.can_be_hit()) continue;
                array_push(_pts, [_e.x, _e.y - SHOT_ORIGIN_LIFT]);
                combat_damage_enemy(_e, CHAIN_DAMAGE * _mult);
            }
            if (array_length(_pts) > 1) instance_create_depth(0, 0, DEPTH_FX, obj_fx, { kind : "bolt", points : _pts, colour : make_colour_rgb(150, 220, 255) });
            var _ox = owner.x, _oy = owner.y;
            with (obj_pickup_keycap) if (point_distance(x, y, _ox, _oy) <= CHAIN_PULL_RADIUS) pulled = true;
        }

        // Enter at tier 3+: dash, Tab and Space cooldowns reset.
        if (_tier >= RETURN_RESET_TIER) { owner.dash_cd = 0; owner.dash_charges = owner.dash_max(); owner.tab_cd = 0; owner.space_cd = 0; }
        sfx_bell();
        // Held shots (Queue, Tape) and the Return shortcuts (Ctrl+S, Ctrl+P).
        var _held = { q : 0, t : 0 };
        with (obj_shot) if (shot != undefined && !shot.dead && shot.owner == other.owner)
        {
            if (array_contains(shot.tags, "QUEUE")) _held.q++;
            if (array_contains(shot.tags, "TAPE_DETONATE") && shot.custom_motion) _held.t++;
        }
        shortcut_on_return(id);
        if (_held.q > 0) world_callout("RELEASE X" + string(_held.q * QUEUE_RELEASE), "effect");
        if (_held.t > 0) world_callout("DETONATE", "effect");
    }

    // The main Heat vent, more at higher Enter tiers.
    owner.heat_add(-HEAT_RETURN_VENT * _mult);

    return_count++;
    return_row = row;
    return_flash = UI_KEY_FLASH_FRAMES * 2;
    emit({ type : "return", keys : _n, row : row });
    next_line();
    beat = CARRIAGE_RETURN_PAUSE;
};

next_line = function()
{
    row = (row + 1) mod BOARD_TYPED_ROWS;
    if (row == 0) loop_serial++;
    cursor_col = -1;
    keys_on_row = 0;
    line_serial++;
    row_unbroken = aiming;
    // Tab and Semicolon do not carry across the Return; Quote only repeats shots from its own line.
    pending_power = 1;
    pending_halo = -1;
    pending_notes = [];
    indent_pending = false;
    snap_pending = false;
    snap_now = false;
    row_last_shot = undefined;
};

/// The next key to type after column _after_col, with Tab's skip applied: { socket, upper } or undefined.
take_next = function(_row, _after_col, _in_group = false)
{
    var _next = next_in_row(_row, _after_col, _in_group);
    if (_next != undefined && indent_pending && !keycap_has_tag(board_keycap(_next.socket), "GROUP_CLOSE"))
    {
        // Tab: the next typed key is skipped (no beat, no Heat); the one after it gets the double.
        indent_pending = false;
        snap_now = snap_pending;
        snap_pending = false;
        var _sk = board_keycap(_next.socket);
        emit({ type : "skip", socket : _next.socket, key : _sk.id, label : _sk.label });
        _next = next_in_row(_row, board_socket(_next.socket).col, _in_group);
    }
    return _next;
};

/// One beat: type the next key, or end the line (a Return if Enter is owned). Rows with nothing to type are
/// skipped without using a beat (at most one full loop). If nothing at all can be typed, the plain shot fires.
advance = function()
{
    if (!board_has_typed_keys()) { plain_advance(); return; }
    repeat (BOARD_TYPED_ROWS + 1)
    {
        var _next = take_next(row, cursor_col);
        if (_next != undefined) { type_socket(_next.socket, _next.upper, false, _next.symbol); return; }
        if (keys_on_row > 0 && board_has_tag("CARRIAGE_RETURN")) { carriage_return(); return; }
        next_line();
    }
    fire_plain();   // only keys with nothing to do (a lone ]): the switch still clicks
};

/// Plain mode: PLAIN_LINE_LENGTH plain shots make a line, then a Carriage Return if Enter is owned.
plain_advance = function()
{
    if (keys_on_row >= PLAIN_LINE_LENGTH)
    {
        if (board_has_tag("CARRIAGE_RETURN")) { carriage_return(); return; }
        next_line();
    }
    fire_plain();
};

reset = function()
{
    row = 0;
    cursor_col = -1;
    keys_on_row = 0;
    line_serial++;
    loop_serial++;
    current_socket = -1;
    pending_power = 1;
    pending_halo = -1;
    pending_notes = [];
    indent_pending = false;
    row_last_shot = undefined;
    emit({ type : "reset" });
};

/// One frame of typing. _aiming: an arrow is held; _dir: its direction. The live carriage calls this from Step
/// with the arrow keys; tests and Test fire call it directly on a dry carriage.
sim_step = function(_aiming, _dir)
{
    sim_frame++;
    if (beat > 0) beat--;
    if (key_flash > 0) key_flash--;
    if (return_flash > 0) return_flash--;
    if (plain_flash > 0) plain_flash--;
    if (espresso_timer > 0) espresso_timer--;
    idle_frames++;

    // Delayed shots (key 2's second shot, key 6's dump) fire even if the arrow has been let go.
    for (var i = array_length(fire_queue) - 1; i >= 0; i--)
    {
        var _q = fire_queue[i];
        _q.delay--;
        if (_q.delay <= 0)
        {
            array_delete(fire_queue, i, 1);
            fire(_q.key, _q.mult, _q.mods);
        }
    }

    aiming = _aiming;
    if (aiming) aim_dir = _dir;

    if (aiming)
    {
        state = CARRIAGE_STATE.TYPING;
        release_timer = 0;
        if (beat <= 0) advance();
    }
    else
    {
        // Key 6: banks a charge every BANK_FRAMES while you are not firing.
        bank_timer++;
        if (bank_timer >= BANK_FRAMES)
        {
            bank_timer = 0;
            var _sixes = board_find_all_tag("MOD_BANK_6");
            for (var i = 0; i < array_length(_sixes); i++)
            {
                var _k = string(_sixes[i]);
                bank[$ _k] = min(BANK_MAX, (bank[$ _k] ?? 0) + 1);
            }
        }
        state = CARRIAGE_STATE.IDLE;
        row_unbroken = false;
        release_timer++;
        // Keep the cursor where it is for a moment, then go back to the start of the document.
        if (release_timer == CARRIAGE_RESET_DELAY) reset();
    }
};

/// Enter pressed: a Carriage Return right now (short line, small finisher). Only with Enter owned and keys on the line.
try_return = function()
{
    if (keys_on_row > 0 && board_has_tag("CARRIAGE_RETURN")) carriage_return();
};
