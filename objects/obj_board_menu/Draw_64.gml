/// The board screen, drawn on a 320 x 180 grid at 2x.
ui_scale_begin(0, 0, 2);

var _gold = make_colour_rgb(255, 222, 130);
var _cap = make_colour_rgb(160, 205, 255);
var _hi = make_colour_rgb(140, 235, 255);
var _dim = make_colour_rgb(110, 110, 135);
var _red = make_colour_rgb(230, 50, 50);

draw_set_alpha(0.93);
draw_set_colour(make_colour_rgb(24, 24, 38));
draw_rectangle(0, 0, 320, 180, false);
draw_set_alpha(1);

// Title and legend
ui_text_draw(kx0, 4, "BOARD", c_white);
ui_text_draw(kx0 + 26, 4, "GAME AT 10%", _dim);
var _lx = 92;
draw_set_colour(_gold); draw_rectangle(_lx, 4, _lx + 4, 8, false); ui_text_draw(_lx + 7, 4, "GOLD X2", _gold); _lx += 40;
draw_set_colour(_cap); draw_rectangle(_lx, 4, _lx + 4, 8, false); ui_text_draw(_lx + 7, 4, "CAPACITOR", _cap); _lx += 48;
draw_set_colour(_red); draw_triangle(_lx, 4, _lx + 4, 4, _lx + 4, 8, false); ui_text_draw(_lx + 7, 4, "NOT BUILT", _red); _lx += 48;
ui_text_draw(_lx, 4, "FADED: NOT TYPED", _dim);
var _rail_col = explain_colour("rail");
ui_text_draw(kx0, 11, "ROW 5 IS THE RAIL: CTRL, WIN, ALT, SPACE, FN AND MENU ONLY WORK THERE", _rail_col, 0.85);
draw_set_colour(c_white);

// Hover (not while dragging)
var _hover_socket = (drag == undefined) ? socket_at(mx, my) : -1;
if (_hover_socket >= 0 && !board_is_filled(_hover_socket)) _hover_socket = -1;
var _hover_stash = (drag == undefined) ? stash_item_at(mx, my) : -1;
var _affected = (_hover_socket >= 0) ? affected_sockets(_hover_socket) : [];
var _drop_target = (drag != undefined) ? socket_at(mx, my) : -1;

// ------------------------------------------------------------ the 61 sockets
var _ex = explain_board();
var _rects = {};
var _n = array_length(board_sockets());
for (var i = 0; i < _n; i++)
{
    var _r = socket_rect(i);
    var _s = board_socket(i);
    var _x = _r[0], _y = _r[1], _w = _r[2];
    if (i == shake_socket && shake_t > 0) _x += round(sin(shake_t * 1.7) * 2);
    var _slot = board_slot(i);
    var _dragged_out = (drag != undefined && drag.from == "socket" && drag.index == i);
    var _frame = _s.gold ? _gold : (_s.capacitor ? _cap : ((_s.row == BOARD_ROWS - 1) ? merge_colour(make_colour_rgb(60, 60, 82), _rail_col, 0.45) : make_colour_rgb(60, 60, 82)));

    if (_slot.key == "" || _dragged_out)
    {
        // Empty socket: a dark well with its home key faintly printed, so the real layout reads
        draw_set_colour(make_colour_rgb(14, 14, 24));
        draw_rectangle(_x, _y + 1, _x + _w - 1, _y + 14, false);
        draw_set_colour(_frame);
        draw_rectangle(_x, _y + 1, _x + _w - 1, _y + 14, true);
        var _home = keycap_get(_s.home).label;
        ui_text_draw(_x + floor((_w - ui_text_width(_home)) / 2), _y + 5, _home, _dim, 0.55);
    }
    else
    {
        var _key = keycap_get(_slot.key);
        var _tint = _s.gold ? _gold : (_s.capacitor ? _cap : c_white);
        ui_draw_keycap(_x, _y, _w, _key.label, false, _tint, UI_LABEL_COLOUR, (_ex.sock[i].state == "typed") ? 1 : 0.55);
        for (var t = 1; t < _slot.tier; t++)
        {
            draw_set_colour(tier_colour(_slot.tier));
            draw_rectangle(_x + 2 + (t - 1) * 3, _y + 12, _x + 3 + (t - 1) * 3, _y + 12, false);
        }
        if (!keycap_is_implemented(_key))
        {
            draw_set_colour(_red);
            draw_triangle(_x + _w - 5, _y + 1, _x + _w - 1, _y + 1, _x + _w - 1, _y + 5, false);
        }
        if (_ex.sock[i].warn != "" && !_dragged_out) ui_draw_warn_mark(_x, _y);
        if (!_dragged_out) _rects[$ string(i)] = [_x, _y, _w];
        if (_slot[$ "copy"] ?? false) { draw_set_colour(make_colour_rgb(160, 200, 255)); draw_rectangle(_x + _w - 4, _y + 11, _x + _w - 2, _y + 13, false); }   // a Copier copy
        if (slot_jammed(_slot))
        {
            draw_set_alpha(0.6); draw_set_colour(c_black); draw_rectangle(_x, _y + 1, _x + _w - 1, _y + 14, false); draw_set_alpha(1);
            ui_text_draw(_x + 1, _y + 5, "JAM", explain_colour("warn"));
        }
    }
    // Highlights: what the hovered key affects (cyan), the hovered key (white), a valid or invalid drop target
    if (array_contains(_affected, i)) { draw_set_colour(_hi); draw_rectangle(_x - 1, _y, _x + _w, _y + 15, true); }
    if (i == _hover_socket) { draw_set_colour(c_white); draw_rectangle(_x - 1, _y, _x + _w, _y + 15, true); }
    if (i == _drop_target)
    {
        draw_set_colour(board_fits(drag.key, i) ? _hi : _red);
        draw_rectangle(_x - 1, _y, _x + _w, _y + 15, true);
    }
    draw_set_colour(c_white);
}

if (drag == undefined) ui_draw_links(_ex, _rects, 0.7);

// ------------------------------------------------------------ under the board: typing order or shortcuts (tabs)
var _py = ky0 + 5 * row_pitch + 4;
ui_text_draw(order_tab[0], order_tab[1], "TYPING ORDER", (panel == "order") ? c_white : (in_rect(order_tab) ? _hi : _dim));
var _sc_list = shortcut_list();
var _sc_on = 0;
for (var i = 0; i < array_length(_sc_list); i++) if (shortcut_active(_sc_list[i].id)) _sc_on++;
ui_text_draw(sc_tab[0], sc_tab[1], "SHORTCUTS: " + string(_sc_on) + " ON", (panel == "shortcuts") ? explain_colour("shortcut") : (in_rect(sc_tab) ? _hi : _dim));
draw_set_colour((panel == "order") ? c_white : explain_colour("shortcut"));
var _ul = (panel == "order") ? order_tab : sc_tab;
draw_line(_ul[0], _ul[1] + 7, _ul[0] + ui_text_width((panel == "order") ? "TYPING ORDER" : "SHORTCUTS: " + string(_sc_on) + " ON"), _ul[1] + 7);
_py += 9;
var _has_return = board_has_tag("CARRIAGE_RETURN");
sc_rows = [];
if (panel == "shortcuts")
{
    // Active shortcuts, then the ones one key short (greyed, naming the key to look for). Hover one: its keys
    // light up on the board, linked.
    var _rows = [];
    for (var i = 0; i < array_length(_sc_list); i++) if (shortcut_active(_sc_list[i].id)) array_push(_rows, { sc : _sc_list[i], miss : [] });
    for (var i = 0; i < array_length(_sc_list); i++)
    {
        var _m = shortcut_missing(_sc_list[i].id);
        if (array_length(_m) == 1) array_push(_rows, { sc : _sc_list[i], miss : _m });
    }
    if (array_length(_rows) == 0) ui_text_draw(kx0, _py, "NONE YET. SHORTCUTS TURN ON WHEN ALL THEIR KEYS ARE ON THE BOARD.", _dim);
    var _per = 6;
    for (var i = 0; i < min(array_length(_rows), _per * 2); i++)
    {
        var _rw = _rows[i];
        var _rx = kx0 + (i div _per) * 106, _ry = _py + (i mod _per) * 7;
        var _txt = string_upper(_rw.sc.combo) + " " + string_upper(_rw.sc.name);
        if (array_length(_rw.miss) > 0) _txt = string_upper(_rw.sc.combo) + ": NEEDS " + _rw.miss[0];
        while (ui_text_width(_txt) > 102) _txt = string_copy(_txt, 1, string_length(_txt) - 1);
        var _rect = [_rx, _ry, 104, 7];
        var _hov = (drag == undefined) && in_rect(_rect);
        ui_text_draw(_rx, _ry, _txt, (array_length(_rw.miss) > 0) ? (_hov ? c_white : _dim) : (_hov ? c_white : explain_colour("shortcut")), (array_length(_rw.miss) > 0) ? 0.75 : 1);
        array_push(sc_rows, { id : _rw.sc.id, rect : _rect });
        if (_hov)
        {
            // Link the keys that form it on the board.
            var _ss = shortcut_sockets(_rw.sc.id);
            var _pts = [];
            for (var j = 0; j < array_length(_ss); j++)
            {
                var _rr = socket_rect(_ss[j]);
                draw_set_colour(explain_colour("shortcut"));
                draw_rectangle(_rr[0] - 1, _rr[1], _rr[0] + _rr[2], _rr[1] + 15, true);
                array_push(_pts, [_rr[0] + _rr[2] / 2, _rr[1] + 8]);
            }
            draw_set_alpha(0.8);
            for (var j = 0; j < array_length(_pts) - 1; j++) draw_line_width(_pts[j][0], _pts[j][1], _pts[j + 1][0], _pts[j + 1][1], 1);
            draw_set_alpha(1);
            var _tip = ui_text_wrap(string_upper(_rw.sc.trigger) + ". " + _rw.sc.desc, 200);
            var _tty = _py - 4 - array_length(_tip) * 7;
            draw_set_alpha(0.95); draw_set_colour(make_colour_rgb(16, 16, 28));
            draw_rectangle(kx0 - 2, _tty - 2, kx0 + 204, _py - 3, false); draw_set_alpha(1);
            ui_text_draw_lines(kx0, _tty, _tip, make_colour_rgb(215, 215, 225));
        }
    }
}
else if (!board_has_typed_keys())
{
    ui_text_draw(kx0, _py, "NO TYPED KEYS: EACH BEAT FIRES A PLAIN SHOT", c_white);
}
else
{
    for (var r = 0; r < BOARD_TYPED_ROWS; r++)
    {
        var _x = kx0;
        ui_text_draw(_x, _py + r * 8, string(r + 1), _dim);
        _x += 8;
        var _order = board_row_order(r);
        var _any = false;
        for (var i = 0; i < array_length(_order); i++)
        {
            var _k = board_keycap(_order[i]);
            var _info = _ex.sock[_order[i]];
            var _typed = (_info.state == "typed");
            var _col = _typed ? c_white : _dim;
            var _mods = _info.mods;
            if (_typed && array_contains(_mods, "CAPITALISED BY SHIFT")) _col = explain_colour("caps");   // capitalised
            else if (_typed && (array_contains(_mods, "DOUBLED BY TAB") || array_contains(_mods, "CHARGED X2 BY ;"))) _col = _hi;
            if (_info.warn != "") _col = explain_colour("warn");
            ui_text_draw(_x, _py + r * 8, _k.label, _col, _typed ? 1 : 0.6);
            _x += ui_text_width(_k.label) + 5;
            _any = _any || _typed;
        }
        if (_any) ui_text_draw(_x, _py + r * 8, _has_return ? "~" : "(NO RETURN YET)", _has_return ? _hi : _dim);
        else ui_text_draw(_x, _py + r * 8, "SKIPPED", _dim, 0.6);
    }
}
// Buttons: reduced callouts, Test fire
var _cb = callout_button, _tb = test_button;
ui_text_draw(_cb[0], _cb[1] + 1, "CALLOUTS: " + (obj_game.reduced_callouts ? "REDUCED" : "FULL") + " (CLICK)", in_rect(_cb) ? _hi : _dim);
draw_set_colour(in_rect(_tb) ? _hi : make_colour_rgb(255, 190, 60));
draw_rectangle(_tb[0], _tb[1], _tb[0] + _tb[2], _tb[1] + _tb[3], true);
ui_text_draw(_tb[0] + 4, _tb[1] + 2, "TEST FIRE", in_rect(_tb) ? _hi : make_colour_rgb(255, 190, 60));
ui_text_draw(kx0, 170, "DRAG KEYCAPS WITH THE MOUSE.  `, B OR ESC: CLOSE", _dim);

if (test != undefined)
{
    // Slow-motion playback of one loop of the board against a dummy, a caption under each beat.
    var _px0 = kx0, _py0 = ky0 + 5 * row_pitch + 2, _pw = 212, _ph = 54;
    draw_set_colour(make_colour_rgb(18, 18, 30));
    draw_rectangle(_px0 - 2, _py0, _px0 + _pw, _py0 + _ph, false);
    draw_set_colour(make_colour_rgb(255, 190, 60));
    draw_rectangle(_px0 - 2, _py0, _px0 + _pw, _py0 + _ph, true);
    var _bi = test.t div TEST_FIRE_BEAT_FRAMES;
    var _bt = (test.t mod TEST_FIRE_BEAT_FRAMES) / TEST_FIRE_BEAT_FRAMES;
    var _ly = _py0 + 14;
    // the intern (a keycap) on the left, the dummy on the right
    draw_set_colour(make_colour_rgb(140, 235, 255));
    draw_circle(_px0 + 10, _ly, 3, false);
    draw_sprite(spr_cabinet, 0, _px0 + _pw - 14, _ly + 9);
    if (_bi < array_length(test.beats))
    {
        var _b = test.beats[_bi];
        var _shots = _b.shots;
        for (var j = 0; j < array_length(_shots); j++)
        {
            var _sh = _shots[j];
            var _delay = (_sh.frame - _b.frame) / 20;
            var _k = clamp(_bt * 1.6 - _delay, 0, 1);
            if (_k <= 0 || _k >= 1) continue;
            var _sy = _ly + (j - (array_length(_shots) - 1) / 2) * 3;
            draw_set_alpha(_sh.echo ? 0.5 : 1);
            draw_set_colour(_sh.upper ? explain_colour("caps") : ((_sh.crit || _sh.jackpot) ? make_colour_rgb(255, 110, 40) : c_white));
            draw_circle(lerp(_px0 + 14, _px0 + _pw - 18, _k), _sy, _sh.upper ? 2 : 1, false);
            draw_set_alpha(1);
        }
        ui_text_draw(_px0 + 2, _py0 + 2, _b.head + "  (" + string(_bi + 1) + " / " + string(array_length(test.beats)) + ")", make_colour_rgb(255, 190, 60));
        var _cy = _py0 + 26;
        for (var j = 0; j < array_length(_b.captions) && _cy < _py0 + _ph - 6; j++)
        {
            var _lines = ui_text_wrap(_b.captions[j], _pw - 6);
            _cy += ui_text_draw_lines(_px0 + 2, _cy, _lines, c_white);
        }
    }
    else
    {
        ui_text_draw(_px0 + 2, _py0 + 2, "TEST FIRE DONE", make_colour_rgb(255, 190, 60));
        ui_text_draw(_px0 + 2, _py0 + 26, test.summary, c_white);
    }
}

// ------------------------------------------------------------ stash panel
var _stash = stash_state();
draw_set_colour(make_colour_rgb(34, 34, 52));
draw_rectangle(stash_x, stash_y - 2, stash_x + stash_w - 1, stash_bottom, false);
if (drag != undefined && drag.from == "socket" && in_stash_panel(mx, my))
{
    draw_set_colour(_hi);
    draw_rectangle(stash_x, stash_y - 2, stash_x + stash_w - 1, stash_bottom, true);
}
ui_text_draw(stash_x + 3, stash_y, "STASH (" + string(array_length(_stash)) + ")", c_white);
var _b = sort_button;
var _bh = (mx >= _b[0] && mx < _b[0] + _b[2] && my >= _b[1] && my < _b[1] + _b[3]);
ui_text_draw(stash_x + 3, _b[1] + 1, "SORT: " + ((sort_mode == 0) ? "ROW" : "KIND") + "  (CLICK)", _bh ? _hi : _dim);
if (array_length(_stash) == 0) ui_text_draw(stash_x + 3, item_y0 + 2, "EMPTY", _dim);
for (var j = 0; j < items_visible; j++)
{
    var _i = stash_scroll + j;
    if (_i >= array_length(_stash)) break;
    if (drag != undefined && drag.from == "stash" && drag.index == _i) continue;
    var _e = _stash[_i];
    var _k = keycap_get(_e.key);
    var _iy = item_y0 + j * item_h;
    var _kw = min(ui_menu_key_width(_k.width), 30);
    ui_draw_keycap(stash_x + 3, _iy, _kw, _k.label, false, (_e.tier == 1) ? c_white : merge_colour(c_white, tier_colour(_e.tier), 0.45));
    var _name = _k.name;
    while (ui_text_width(_name) > stash_w - _kw - 10 && string_length(_name) > 1) _name = string_copy(_name, 1, string_length(_name) - 1);
    ui_text_draw(stash_x + 6 + _kw, _iy + 2, _name, (_i == _hover_stash) ? _hi : c_white);
    ui_text_draw(stash_x + 6 + _kw, _iy + 9, string_upper(tier_name(_e.tier)), tier_colour(_e.tier));
    if (!keycap_is_implemented(_k)) { draw_set_colour(_red); draw_triangle(stash_x + 3 + _kw - 5, _iy + 1, stash_x + 3 + _kw - 1, _iy + 1, stash_x + 3 + _kw - 1, _iy + 5, false); }
}
if (stash_scroll > 0) ui_text_draw(stash_x + stash_w - 10, stash_y, "UP", _dim);
if (stash_scroll + items_visible < array_length(_stash)) ui_text_draw(stash_x + stash_w - 18, stash_bottom - 7, "MORE", _dim);
draw_set_colour(c_white);

// ------------------------------------------------------------ tooltip
var _tip_key = "", _tip_tier = 0;
if (_hover_socket >= 0) { _tip_key = board_slot(_hover_socket).key; _tip_tier = board_slot(_hover_socket).tier; }
else if (_hover_stash >= 0) { _tip_key = _stash[_hover_stash].key; _tip_tier = _stash[_hover_stash].tier; }
var _tip_jam = (_hover_socket >= 0 && slot_jammed(board_slot(_hover_socket))) || (_hover_stash >= 0 && (_stash[_hover_stash][$ "jammed"] ?? false));
if (_tip_key != "")
{
    var _k = keycap_get(_tip_key);
    var _tw = 150;
    var _desc = ui_text_wrap(_k.desc, _tw - 8);
    var _typed = keycap_is_typed(_k);
    var _built = keycap_is_implemented(_k);
    var _here = (_hover_socket >= 0) ? ui_text_wrap("HERE: " + _ex.sock[_hover_socket].here, _tw - 8) : [];
    var _warn = (_hover_socket >= 0) ? _ex.sock[_hover_socket].warn : "";
    if (_tip_jam) { _here = ui_text_wrap("HERE: PAPER JAM. THIS COPY DOES NOTHING UNTIL THE NEXT ENCOUNTER IS CLEARED", _tw - 8); _warn = "JAMMED"; }
    else if (_hover_stash >= 0 && _k.kind == KEY_KIND.RAIL) _here = ui_text_wrap("RAIL KEY: ONLY WORKS ON ROW 5 (THE BOTTOM ROW)", _tw - 8);
    var _th = 30 + array_length(_desc) * 7 + (_built ? 0 : 8) + array_length(_here) * 7 + ((array_length(_here) > 0) ? 3 : 0) + ((_warn != "") ? 8 : 0);
    var _tx = clamp(mx + 8, 2, 320 - _tw - 2);
    var _ty = (my + 10 + _th < 178) ? my + 10 : max(2, my - _th - 4);
    draw_set_alpha(0.96);
    draw_set_colour(make_colour_rgb(16, 16, 28));
    draw_rectangle(_tx, _ty, _tx + _tw, _ty + _th, false);
    draw_set_alpha(1);
    draw_set_colour(tier_colour(_tip_tier));
    draw_rectangle(_tx, _ty, _tx + _tw, _ty + _th, true);
    ui_text_draw(_tx + 4, _ty + 4, _k.name, c_white);
    ui_text_draw(_tx + 4, _ty + 12, string_upper(tier_name(_tip_tier)), tier_colour(_tip_tier));
    ui_text_draw(_tx + 50, _ty + 12, keycap_kind_name(_k.kind), _dim);
    ui_text_draw(_tx + 4, _ty + 20, _typed ? ("TYPED, HEAT PER PRESS: " + string(_k.heat)) : "NOT TYPED (SKIPPED), NO HEAT", _typed ? make_colour_rgb(255, 190, 130) : _dim);
    var _dy = _ty + 29;
    if (array_length(_here) > 0) _dy += ui_text_draw_lines(_tx + 4, _dy, _here, _hi) + 3;     // what it does where it is
    if (_warn != "") { ui_draw_warn_mark(_tx + 4, _dy); ui_text_draw(_tx + 9, _dy, "NO EFFECT HERE: " + _warn, explain_colour("warn")); _dy += 8; }
    _dy += ui_text_draw_lines(_tx + 4, _dy, _desc, make_colour_rgb(215, 215, 225));
    if (!_built) ui_text_draw(_tx + 4, _dy, "NOT BUILT YET", _red);
}

// ------------------------------------------------------------ the keycap being dragged
if (drag != undefined)
{
    var _k = keycap_get(drag.key);
    var _w = ui_menu_key_width(_k.width);
    ui_draw_keycap(round(mx - _w / 2), round(my - 8), _w, _k.label, false, merge_colour(c_white, _hi, 0.3), UI_LABEL_COLOUR, 0.9);
}
draw_set_colour(c_white);
ui_scale_end();
