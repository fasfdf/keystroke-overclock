// scr_board: the 61 sockets of the ANSI 60% board, the board state, and position helpers.
// Socket layout comes from the keycap table: keycap_list() is in board order and each keycap's width is
// its home socket's width, so the layout and the table cannot disagree.
// Board state lives in obj_game.run.board: one slot per socket, { key : keycap id or "", tier : 0..4 }.

/// Keys per row, top to bottom.
function board_row_lengths()
{
    static lengths = [14, 14, 13, 12, 8];
    return lengths;
}

/// The 61 socket structs, index 0 = Esc ... 60 = Right Ctrl.
/// Each: { index, row (0-4), col, width (key units), x (left edge in key units), home (keycap id), gold, capacitor }
function board_sockets()
{
    static sockets = undefined;
    static gold_homes = ["KEY_W", "KEY_A", "KEY_S", "KEY_D", "KEY_F", "KEY_J", "KEY_K", "KEY_L", "KEY_SEMICOLON"];
    if (sockets != undefined) return sockets;

    sockets = [];
    var _keys = keycap_list();
    var _lengths = board_row_lengths();
    var _i = 0;
    for (var r = 0; r < BOARD_ROWS; r++)
    {
        var _x = 0;
        var _n = _lengths[r];
        for (var c = 0; c < _n; c++)
        {
            var _k = _keys[_i];
            array_push(sockets, {
                index     : _i,
                row       : r,
                col       : c,
                width     : _k.width,
                x         : _x,
                home      : _k.id,
                gold      : array_contains(gold_homes, _k.id),       // WASD and the home row
                capacitor : (r == 0 || r == BOARD_ROWS - 1) && (c == 0 || c == _n - 1),   // the four corners
            });
            _x += _k.width;
            _i++;
        }
    }
    return sockets;
}

function board_socket(_index)
{
    return board_sockets()[_index];
}

/// Socket indices of a row, left to right (filled or not).
function board_row_sockets(_row)
{
    var _out = [];
    var _all = board_sockets();
    for (var i = 0; i < array_length(_all); i++) if (_all[i].row == _row) array_push(_out, i);
    return _out;
}

// ------------------------------------------------------------------ state

function board_new()
{
    var _b = [];
    var _n = array_length(board_sockets());
    for (var i = 0; i < _n; i++) array_push(_b, { key : "", tier : 0 });
    return _b;
}

function board_state()
{
    return obj_game.run.board;
}

function board_slot(_index)
{
    return board_state()[_index];
}

function board_is_filled(_index)
{
    return board_state()[_index].key != "";
}

/// The keycap struct in a socket, or undefined.
function board_keycap(_index)
{
    var _slot = board_state()[_index];
    if (_slot.key == "" || slot_jammed(_slot)) return undefined;
    return keycap_get(_slot.key);
}

/// A Copier copy that jammed: it sits in its socket but does nothing until the next encounter is cleared.
function slot_jammed(_slot)
{
    return _slot[$ "jammed"] ?? false;
}
/// A slot's live keycap id ("" when empty or jammed).
function slot_live_key(_slot)
{
    return slot_jammed(_slot) ? "" : _slot.key;
}

function board_place(_index, _id, _tier = 1, _copy = false, _jammed = false)
{
    var _slot = board_state()[_index];
    _slot.key    = _id;
    _slot.tier   = (_id == "") ? 0 : _tier;
    _slot.copy   = (_id == "") ? false : _copy;     // made by the Copier (a second copy of a key you own)
    _slot.jammed = (_id == "") ? false : _jammed;
}

function board_clear()
{
    var _b = board_state();
    for (var i = 0; i < array_length(_b); i++) board_place(i, "");
}

/// Socket holding this keycap, or -1.
function board_find_key(_id)
{
    var _b = board_state();
    for (var i = 0; i < array_length(_b); i++) if (slot_live_key(_b[i]) == _id) return i;
    return -1;
}

/// Socket holding the original (not a Copier copy) of this keycap, jammed or not, or -1.
function board_find_original(_id)
{
    var _b = board_state();
    for (var i = 0; i < array_length(_b); i++) if (_b[i].key == _id && !(_b[i][$ "copy"] ?? false)) return i;
    return -1;
}

function board_owns(_id)
{
    return board_find_key(_id) >= 0;
}

/// Socket of the first keycap on the board carrying this tag, or -1. Abilities and passives look up their tag
/// here, never a particular key.
function board_find_tag(_tag)
{
    var _b = board_state();
    for (var i = 0; i < array_length(_b); i++)
    {
        if (slot_live_key(_b[i]) != "" && keycap_has_tag(keycap_get(_b[i].key), _tag)) return i;
    }
    return -1;
}

function board_has_tag(_tag)
{
    return board_find_tag(_tag) >= 0;
}

/// Every socket whose keycap carries this tag (e.g. one orbital per number key).
function board_find_all_tag(_tag)
{
    var _out = [];
    var _b = board_state();
    for (var i = 0; i < array_length(_b); i++)
    {
        if (slot_live_key(_b[i]) != "" && keycap_has_tag(keycap_get(_b[i].key), _tag)) array_push(_out, i);
    }
    return _out;
}

function board_count_tag(_tag)
{
    return array_length(board_find_all_tag(_tag));
}

/// Sockets whose keycap affects BELOW and sits directly above this socket (column trace).
/// The number keys and Zero boost the key below through these.
function board_boost_sources(_socket)
{
    var _out = [];
    var _s = board_socket(_socket);
    if (_s.row == 0) return _out;
    var _above = board_row_sockets(_s.row - 1);
    for (var i = 0; i < array_length(_above); i++)
    {
        var _k = board_keycap(_above[i]);
        if (_k != undefined && _k.affects == KEY_AFFECTS.BELOW && board_socket_below(_above[i]) == _socket) array_push(_out, _above[i]);
    }
    return _out;
}

// ------------------------------------------------------------------ stash and collecting
// The stash (obj_game.run.stash) holds owned keycaps that are not on the board: [{ key, tier }, ...].

function stash_state()
{
    return obj_game.run.stash;
}

function stash_find_key(_id)
{
    var _s = stash_state();
    for (var i = 0; i < array_length(_s); i++) if (_s[i].key == _id) return i;
    return -1;
}

/// Rail keys that affect ABOVE (Space, AltGr) under this socket: the rail (row 5) keys whose span overlaps it.
/// Only the bottom typed row (row 4) sits above the rail.
function board_rail_sources(_socket)
{
    var _out = [];
    var _s = board_socket(_socket);
    if (_s.row != BOARD_ROWS - 2) return _out;
    var _rail = board_row_sockets(BOARD_ROWS - 1);
    for (var i = 0; i < array_length(_rail); i++)
    {
        var _k = board_keycap(_rail[i]);
        if (_k == undefined || _k.affects != KEY_AFFECTS.ABOVE) continue;
        var _r = board_socket(_rail[i]);
        if (_r.x < _s.x + _s.width - 0.01 && _r.x + _r.width > _s.x + 0.01) array_push(_out, _rail[i]);
    }
    return _out;
}

/// Sockets under the rail key in this socket (the row-4 keys it boosts).
function board_rail_targets(_rail_socket)
{
    var _out = [];
    var _r = board_socket(_rail_socket);
    var _row = board_row_sockets(BOARD_ROWS - 2);
    for (var i = 0; i < array_length(_row); i++)
    {
        var _s = board_socket(_row[i]);
        if (_r.x < _s.x + _s.width - 0.01 && _r.x + _r.width > _s.x + 0.01) array_push(_out, _row[i]);
    }
    return _out;
}

/// Owned anywhere: on the board or in the stash. (Abilities and shortcuts need the key on the board: board_owns.)
function run_has_key(_id)
{
    return board_owns(_id) || stash_find_key(_id) >= 0;
}

/// The socket a keycap calls home (where it sits on a real keyboard).
function board_home_socket(_id)
{
    var _sockets = board_sockets();
    for (var i = 0; i < array_length(_sockets); i++) if (_sockets[i].home == _id) return i;
    return -1;
}

/// Pick up a keycap. An owned key goes up one tier, wherever it is, and no second copy is
/// made. A new key goes into its home socket if that is free, otherwise into the stash.
/// Returns { key, tier, old_tier, is_new, on_board } for the pickup card.
function keycap_collect(_id, _tier)
{
    var _res = { key : _id, tier : _tier, old_tier : 0, is_new : true, on_board : false };
    with (obj_game) run.pickups += 1;
    var _slot = undefined;
    var _b = board_find_original(_id);
    if (_b >= 0) { _slot = board_slot(_b); _res.on_board = true; }
    else
    {
        var _st = stash_find_key(_id);
        if (_st >= 0 && !(stash_state()[_st][$ "copy"] ?? false)) _slot = stash_state()[_st];
    }
    if (_slot != undefined)
    {
        _res.is_new = false;
        _res.old_tier = _slot.tier;
        _slot.tier = min(_slot.tier + 1, TIER_MAX);
        _res.tier = _slot.tier;
        return _res;
    }
    var _home = board_home_socket(_id);
    if (_home >= 0 && !board_is_filled(_home))
    {
        board_place(_home, _id, _tier);
        _res.on_board = true;
    }
    else array_push(stash_state(), { key : _id, tier : _tier });
    return _res;
}

/// Debug: put a keycap in its home socket at tier 1 (clearing whatever is there).
function board_put_home(_id)
{
    var _home = board_home_socket(_id);
    if (_home >= 0) board_place(_home, _id, 1);
}

/// Debug KIT: the old starting kit, for testing. A new run starts with an empty board.
function board_starting_kit()
{
    static kit = ["KEY_W", "KEY_A", "KEY_S", "KEY_D", "KEY_ENTER", "KEY_LSHIFT", "KEY_P", "KEY_B"];
    board_clear();
    obj_game.run.stash = [];
    for (var i = 0; i < array_length(kit); i++) board_put_home(kit[i]);
}

/// True when any typed row holds a key the carriage would type. With none, each beat fires the plain shot.
function board_has_typed_keys()
{
    var _b = board_state();
    var _sockets = board_sockets();
    for (var i = 0; i < array_length(_b); i++)
    {
        if (slot_live_key(_b[i]) == "" || _sockets[i].row >= BOARD_TYPED_ROWS) continue;
        if (keycap_is_typed(keycap_get(_b[i].key)) || board_shift_symbol(i) != undefined) return true;
    }
    return false;
}

/// A 1 or 8 in the socket right after Left Shift (same row) is typed as ! or *. Returns the
/// symbol keycap that socket types as, or undefined. (/ becomes ? whenever Left Shift capitalises it.)
function board_shift_symbol(_index)
{
    var _k = board_keycap(_index);
    if (_k == undefined || keycap_is_typed(_k)) return undefined;
    var _sym = keycap_shifted_form(_k);
    if (_sym == undefined) return undefined;
    var _n = board_neighbours(_index);
    if (_n.left < 0) return undefined;
    var _lk = board_keycap(_n.left);
    return (_lk != undefined && keycap_has_tag(_lk, "UPPERCASE") && keycap_has_tag(_lk, "SHIFTED_SYMBOLS")) ? _sym : undefined;
}

/// Can this keycap go in this socket? Any keycap fits any socket of the same width.
function board_fits(_id, _socket)
{
    return keycap_get(_id).width == board_socket(_socket).width;
}

// ------------------------------------------------------------------ output

/// Speed multiplier for moving in the direction of a movement key (1 if not owned or not moving that way).
function board_move_boost(_id)
{
    var _i = board_find_key(_id);
    if (_i < 0) return 1;
    return 1 + MOVE_BOOST_BASE + MOVE_BOOST_PER_TIER * (board_slot(_i).tier - 1);
}

function board_tier_mult(_tier)
{
    switch (_tier)
    {
        case 2: return TIER_MULT_TACTILE;
        case 3: return TIER_MULT_LINEAR;
        case 4: return TIER_MULT_OVERCLOCK;
        default: return TIER_MULT_MEMBRANE;
    }
}

/// Output multiplier for whatever sits in a socket: switch tier, times 2 on a gold socket.
function board_output_mult(_index)
{
    var _m = board_tier_mult(board_slot(_index).tier);
    if (board_socket(_index).gold) _m *= GOLD_SOCKET_MULT;
    return _m;
}

// ------------------------------------------------------------------ positions

/// Typing order for a row: filled sockets, left to right, empties skipped.
function board_row_order(_row)
{
    var _out = [];
    var _cells = board_row_sockets(_row);
    for (var i = 0; i < array_length(_cells); i++) if (board_keycap(_cells[i]) != undefined) array_push(_out, _cells[i]);   // jammed copies sit out
    return _out;
}

/// The next filled socket typed after this one on the same row, or -1.
function board_next_key(_index)
{
    var _s = board_socket(_index);
    var _cells = board_row_sockets(_s.row);
    for (var i = _s.col + 1; i < array_length(_cells); i++) if (board_is_filled(_cells[i])) return _cells[i];
    return -1;
}

/// The filled socket typed just before this one on the same row, or -1.
function board_prev_key(_index)
{
    var _s = board_socket(_index);
    var _cells = board_row_sockets(_s.row);
    for (var i = _s.col - 1; i >= 0; i--) if (board_is_filled(_cells[i])) return _cells[i];
    return -1;
}

/// The socket in the given row under a point (in key units). Rows are staggered by fractions of a key,
/// so the point sits just right of a key's centre: that gives 1 over Q, Q over A, A over Z, like finger columns.
function board_socket_at(_row, _x_units)
{
    if (_row < 0 || _row >= BOARD_ROWS) return -1;
    var _cells = board_row_sockets(_row);
    for (var i = 0; i < array_length(_cells); i++)
    {
        var _s = board_socket(_cells[i]);
        if (_x_units >= _s.x && _x_units < _s.x + _s.width) return _cells[i];
    }
    return -1;
}

function board_socket_below(_index)
{
    var _s = board_socket(_index);
    return board_socket_at(_s.row + 1, _s.x + _s.width * 0.5 + 0.01);
}

function board_socket_above(_index)
{
    var _s = board_socket(_index);
    return board_socket_at(_s.row - 1, _s.x + _s.width * 0.5 - 0.01);
}

/// The key directly below (column trace): the socket underneath if it holds a keycap, else -1.
function board_key_below(_index)
{
    var _b = board_socket_below(_index);
    return (_b >= 0 && board_is_filled(_b)) ? _b : -1;
}

/// Neighbouring sockets, filled or not (-1 at the board's edge): { left, right, above, below }.
function board_neighbours(_index)
{
    var _s = board_socket(_index);
    var _cells = board_row_sockets(_s.row);
    return {
        left  : (_s.col > 0) ? _cells[_s.col - 1] : -1,
        right : (_s.col < array_length(_cells) - 1) ? _cells[_s.col + 1] : -1,
        above : board_socket_above(_index),
        below : board_socket_below(_index),
    };
}
