/// obj_board_menu: the board screen. The full 61-socket keyboard in its real layout with
/// the stash beside it; drag keycaps with the mouse. The game runs at 10% while it is open.
// Drawn on a 320 x 180 grid (game pixels): the GUI is 640 x 360, so everything is drawn at 2x.
sfx_play(snd_menu_open, 0.5);

// Layout (menu pixels)
kx0 = 6;            // keyboard left
ky0 = 18;           // keyboard top
row_pitch = 17;
stash_x = 222;      // stash panel
stash_y = 18;
stash_w = 94;
stash_bottom = 176;
item_y0 = 38;       // first stash item
item_h = 16;
items_visible = floor((stash_bottom - item_y0) / item_h);

opened = true;              // the frame it opens, the board key is still "pressed": ignore it once
drag = undefined;           // { key, tier, from : "socket" or "stash", index }
shake_socket = -1;          // socket that rejected a drop
shake_t = 0;
stash_scroll = 0;
sort_mode = 0;              // 0 = by row (home position), 1 = by kind
mx = 0;
my = 0;
panel = "order";            // under the board: "order" (typing order) or "shortcuts"
order_tab = [kx0, ky0 + 5 * row_pitch + 4, 52, 7];
sc_tab = [kx0 + 60, ky0 + 5 * row_pitch + 4, 80, 7];
sc_rows = [];               // [{ id, rect }] of the shortcut list, filled while drawing (hover links its keys)

socket_rect = function(_i)
{
    var _s = board_socket(_i);
    return [kx0 + round(_s.x * MENU_KEY_PITCH), ky0 + _s.row * row_pitch, ui_menu_key_width(_s.width), 16];
};

socket_at = function(_x, _y)
{
    var _n = array_length(board_sockets());
    for (var i = 0; i < _n; i++)
    {
        var _r = socket_rect(i);
        if (_x >= _r[0] && _x < _r[0] + _r[2] && _y >= _r[1] && _y < _r[1] + _r[3]) return i;
    }
    return -1;
};

in_stash_panel = function(_x, _y)
{
    return _x >= stash_x && _x < stash_x + stash_w && _y >= stash_y && _y < stash_bottom;
};

stash_item_at = function(_x, _y)
{
    if (!in_stash_panel(_x, _y) || _y < item_y0) return -1;
    var _i = stash_scroll + floor((_y - item_y0) / item_h);
    return (_i < array_length(stash_state()) && _i - stash_scroll < items_visible) ? _i : -1;
};

sort_button = [stash_x, stash_y + 9, stash_w, 9];

sort_stash = function()
{
    var _mode = sort_mode;
    array_sort(stash_state(), method({ mode : _mode }, function(_a, _b)
    {
        var _ka = keycap_get(_a.key), _kb = keycap_get(_b.key);
        if (mode == 1 && _ka.kind != _kb.kind) return _ka.kind - _kb.kind;
        return board_home_socket(_a.key) - board_home_socket(_b.key);
    }));
};

/// Next / previous typed socket on the same row (for highlighting what a key affects).
typed_beside = function(_socket, _step)
{
    var _s = board_socket(_socket);
    var _cells = board_row_sockets(_s.row);
    for (var i = _s.col + _step; i >= 0 && i < array_length(_cells); i += _step)
    {
        var _k = board_keycap(_cells[i]);
        if (_k != undefined && keycap_is_typed(_k)) return _cells[i];
    }
    return -1;
};

/// Sockets the keycap in this socket affects (its "affects" value, plus Shift's neighbours).
affected_sockets = function(_socket)
{
    var _k = board_keycap(_socket);
    var _out = [];
    if (_k == undefined) return _out;
    var _s = board_socket(_socket);
    switch (_k.affects)
    {
        case KEY_AFFECTS.NEXT:  array_push(_out, typed_beside(_socket, 1)); break;
        case KEY_AFFECTS.PREV:  array_push(_out, typed_beside(_socket, -1)); break;
        case KEY_AFFECTS.BELOW: array_push(_out, board_socket_below(_socket)); break;
        case KEY_AFFECTS.ABOVE:
            var _above = (_s.row > 0) ? board_row_sockets(_s.row - 1) : [];
            for (var i = 0; i < array_length(_above); i++)
            {
                var _a = board_socket(_above[i]);
                if (_a.x + _a.width > _s.x + 0.01 && _a.x < _s.x + _s.width - 0.01) array_push(_out, _above[i]);
            }
            break;
        case KEY_AFFECTS.ROW:
            var _row = board_row_sockets(_s.row);
            for (var i = 0; i < array_length(_row); i++) if (_row[i] != _socket) array_push(_out, _row[i]);
            break;
        case KEY_AFFECTS.GROUP:
            // Everything between this bracket and its partner on the row
            var _cells = board_row_sockets(_s.row);
            var _step = keycap_has_tag(_k, "GROUP_OPEN") ? 1 : -1;
            var _stop = (_step > 0) ? "GROUP_CLOSE" : "GROUP_OPEN";
            for (var i = _s.col + _step; i >= 0 && i < array_length(_cells); i += _step)
            {
                var _kk = board_keycap(_cells[i]);
                if (_kk != undefined && keycap_has_tag(_kk, _stop)) break;
                array_push(_out, _cells[i]);
            }
            break;
    }
    if (keycap_has_tag(_k, "SHIFT_NEIGHBOURS"))
    {
        var _n = board_neighbours(_socket);
        array_push(_out, _n.left, _n.right, _n.above, _n.below);
    }
    return _out;
};

/// Drop the dragged keycap at the mouse.
drop = function()
{
    // Read the slot now: the world keeps running at 10%, so a pickup can upgrade the key mid-drag.
    // Copier copies keep their copy and jammed flags wherever they go.
    var _src = (drag.from == "socket") ? board_slot(drag.index) : stash_state()[drag.index];
    drag.tier = _src.tier;
    var _copy = _src[$ "copy"] ?? false, _jam = _src[$ "jammed"] ?? false;
    var _t = socket_at(mx, my);
    if (_t >= 0)
    {
        if (!board_fits(drag.key, _t))
        {
            // Wide keys only fit matching sockets: snap back with a shake and a buzz.
            shake_socket = (drag.from == "socket") ? drag.index : _t;
            shake_t = MENU_SHAKE_FRAMES;
            sfx_play(snd_error, 0.6);
            return;
        }
        var _there = board_slot(_t);
        var _there_key = _there.key, _there_tier = _there.tier;
        var _there_copy = _there[$ "copy"] ?? false, _there_jam = _there[$ "jammed"] ?? false;
        if (drag.from == "socket")
        {
            if (drag.index == _t) return;
            board_place(_t, drag.key, drag.tier, _copy, _jam);
            board_place(drag.index, _there_key, _there_tier, _there_copy, _there_jam);   // swap (an empty target leaves the source empty)
        }
        else
        {
            board_place(_t, drag.key, drag.tier, _copy, _jam);
            array_delete(stash_state(), drag.index, 1);
            if (_there_key != "") array_push(stash_state(), { key : _there_key, tier : _there_tier, copy : _there_copy, jammed : _there_jam });
        }
        sfx_play(snd_key_3, 0.5, 0.9);
        return;
    }
    if (in_stash_panel(mx, my) && drag.from == "socket")
    {
        array_push(stash_state(), { key : drag.key, tier : drag.tier, copy : _copy, jammed : _jam });
        board_place(drag.index, "");
        sfx_play(snd_key_5, 0.5, 0.8);
    }
    // Anywhere else: it simply snaps back.
};

close = function()
{
    sfx_play(snd_menu_close, 0.5);
    obj_game.menu_cooldown = 2;     // so the same key press cannot reopen it
    instance_destroy();
};

// Test fire: plays the board through once in slow motion against a dummy, with a caption per beat.
test_button = [kx0 + 96, 158, 54, 9];
callout_button = [kx0, 158, 90, 9];
test = undefined;           // { beats : [{ captions, shots }], t, summary }

/// Plain words for one key event of a dry carriage (see obj_carriage.emit).
caption_key = function(_ev)
{
    var _out = _ev.label;
    var _notes = _ev.notes;
    if (_ev.shot)
    {
        _out += " FIRES";
        var _first = true;
        for (var i = 0; i < array_length(_notes); i++)
        {
            var _w = _notes[i].why;
            if (string_pos("FIRES ", _w) == 1) { _out += " " + string_delete(_w, 1, 6); _first = false; }
        }
        for (var i = 0; i < array_length(_notes); i++)
        {
            var _w = _notes[i].why;
            if (string_pos("FIRES ", _w) != 1) _out += ", " + string_replace(_w, "IS ", "");
        }
        return _out;
    }
    if (array_length(_notes) == 0)
    {
        var _k = keycap_get(_ev.key);
        if (keycap_has_tag(_k, "INDENT")) return _out + " SKIPS THE NEXT KEY AND DOUBLES THE ONE AFTER";
        if (keycap_has_tag(_k, "CHARGE_NEXT")) return _out + " PAUSES, THEN CHARGES THE NEXT KEY";
        return _out + " IS TYPED (" + string_upper(_k.name) + ")";
    }
    for (var i = 0; i < array_length(_notes); i++) _out += ((i == 0) ? " " : ", ") + _notes[i].why;
    return _out;
};

/// Run a dry carriage over one loop of the board and turn its events into beats with captions.
test_fire = function()
{
    var _pl = instance_find(obj_player, 0);
    if (_pl == noone) return;
    var _heat = _pl.heat;
    _pl.heat = 0;
    _pl.overclocked = false;
    var _c = instance_create_depth(0, 0, 0, obj_carriage, { owner : _pl, dry : true });
    var _plain_beats = 0;
    for (var f = 0; f < TEST_FIRE_MAX_FRAMES; f++)
    {
        _c.sim_step(true, 0);
        if (_c.loop_serial > 0) break;
        if (!board_has_typed_keys() && _c.typed_count == 0)
        {
            var _last = array_last(_c.log);
            if (_last != undefined && _last.type == "plain" && _last.frame == _c.sim_frame) _plain_beats++;
            if (_plain_beats >= 4) break;
        }
    }
    // One loop only: drop the first key of the next loop, typed in the step that wrapped round.
    var _log = [];
    for (var i = 0; i < array_length(_c.log); i++) if (_c.log[i].loop == 0) array_push(_log, _c.log[i]);
    var _returns = _c.return_count, _typed = _c.typed_count;
    instance_destroy(_c);
    _pl.heat = _heat;
    _pl.overclocked = (_heat >= HEAT_OVERCLOCK);

    var _beats = [];
    var _cur = undefined;
    var _n = 0;
    for (var i = 0; i < array_length(_log); i++)
    {
        var _ev = _log[i];
        if (_ev.type == "shot" || _ev.type == "split" || _ev.type == "emp")
        {
            if (_cur != undefined && _ev.type == "shot") array_push(_cur.shots, _ev);
            continue;
        }
        if (_ev.type == "reset") continue;
        if (_cur == undefined || _cur.frame != _ev.frame)
        {
            _cur = { frame : _ev.frame, captions : [], shots : [], head : "" };
            array_push(_beats, _cur);
        }
        switch (_ev.type)
        {
            case "key":
                if (_ev.group >= 0 || keycap_has_tag(keycap_get(_ev.key), "GROUP_OPEN")) break;
                if (_cur.head == "") { _n++; _cur.head = "BEAT " + string(_n); }
                array_push(_cur.captions, caption_key(_ev));
                break;
            case "skip":
                array_push(_cur.captions, _ev.label + " IS SKIPPED (TAB BEFORE IT)");
                break;
            case "volley":
                if (_cur.head == "") { _n++; _cur.head = "BEAT " + string(_n); }
                var _m = _ev.members;
                var _names = "";
                for (var j = 0; j < array_length(_m); j++) _names += ((j == 0) ? "" : ((j == array_length(_m) - 1) ? " AND " : ", ")) + _m[j].label;
                array_push(_cur.captions, (array_length(_m) == 0) ? "[ OPENS AN EMPTY GROUP: NOTHING FIRES" :
                    _names + ((array_length(_m) > 1) ? " FIRE TOGETHER (BRACKETS)" : " FIRES ALONE (A GROUP OF ONE)") + (_ev.closed ? "" : ", NO ] SO THE REST OF THE ROW"));
                for (var j = 0; j < array_length(_m); j++)
                    if (array_length(_m[j].notes) > 0) array_push(_cur.captions, "  " + caption_key(_m[j]));
                break;
            case "return":
                _cur.head = "RETURN";
                array_push(_cur.captions, string(_ev.keys) + " KEYS TYPED ON ROW " + string(_ev.row + 1) + ": THE SHOCKWAVE FIRES AND HEAT VENTS");
                break;
            case "plain":
                if (_cur.head == "") { _n++; _cur.head = "BEAT " + string(_n); }
                array_push(_cur.captions, "PLAIN SHOT (NO TYPED KEYS ON THE BOARD)");
                break;
        }
    }
    for (var i = array_length(_beats) - 1; i >= 0; i--) if (array_length(_beats[i].captions) == 0) array_delete(_beats, i, 1);
    test = { beats : _beats, t : 0, summary : string(_n) + " BEATS, " + string(_returns) + " RETURNS, " + string(_typed) + " KEYS TYPED" };
    obj_game.test_fires++;
    sfx_play(snd_key_4, 0.5, 1.2);
};

in_rect = function(_r)
{
    return mx >= _r[0] && mx < _r[0] + _r[2] && my >= _r[1] && my < _r[1] + _r[3];
};

sort_stash();
