/// Everything on top of the game. Hidden while the board menu is open (it draws its own full screen).
if (instance_exists(obj_board_menu)) exit;

var _pl = instance_exists(obj_player) ? instance_find(obj_player, 0) : noone;
var _car = (_pl != noone && instance_exists(_pl.carriage)) ? _pl.carriage : noone;
var _heat = (_pl != noone) ? _pl.heat : 0;
var _caret_on = (blink div UI_CARET_BLINK) mod 2 == 0;
var _gold = make_colour_rgb(255, 222, 130);
var _cap = make_colour_rgb(160, 205, 255);
var _lit = make_colour_rgb(140, 235, 255);   // the key being typed (gold is taken by gold sockets)
var _has_return = board_has_tag("CARRIAGE_RETURN");
var _typed_any = board_has_typed_keys();

// ------------------------------------------------------------ flame border (Thermal Runaway placeholder)
if (_heat >= HEAT_OVERCLOCK)
{
    var _p = 0.5 + 0.5 * sin(blink * 0.25);
    for (var i = 0; i < 4; i++)
    {
        var _w = 3 + i * 3 + _p * 3;
        draw_set_alpha((0.35 - i * 0.07) * (0.6 + 0.4 * _p));
        draw_set_colour((i < 2) ? make_colour_rgb(255, 80, 30) : make_colour_rgb(255, 190, 60));
        draw_rectangle(0, 0, GUI_W, _w, false);
        draw_rectangle(0, GUI_H - _w, GUI_W, GUI_H, false);
        draw_rectangle(0, 0, _w, GUI_H, false);
        draw_rectangle(GUI_W - _w, 0, GUI_W, GUI_H, false);
    }
    // flame tongues along the bottom and top edges
    draw_set_alpha(0.55);
    draw_set_colour(make_colour_rgb(255, 120, 40));
    for (var fx = 0; fx < GUI_W; fx += 16)
    {
        var _h = 8 + 8 * abs(sin(fx * 0.37 + blink * 0.3));
        draw_triangle(fx, GUI_H, fx + 16, GUI_H, fx + 8, GUI_H - _h, false);
        draw_triangle(fx, 0, fx + 16, 0, fx + 8, _h, false);
    }
    draw_set_alpha(1);
    draw_set_colour(c_white);
}

// ------------------------------------------------------------ board strip
var _top = GUI_H - UI_STRIP_BOTTOM - BOARD_TYPED_ROWS * UI_ROW_PITCH;
var _max_w = 70;
for (var r = 0; r < BOARD_TYPED_ROWS; r++)
{
    var _w = 0;
    var _order = board_row_order(r);
    for (var i = 0; i < array_length(_order); i++) _w += ui_key_width(board_socket(_order[i]).width) + 1;
    _max_w = max(_max_w, _w + UI_KEY_ART_W + 6);
}
draw_set_alpha(0.45);
draw_set_colour(c_black);
draw_rectangle(UI_STRIP_X - 4, _top - 14, UI_STRIP_X + _max_w + 2, GUI_H - 2, false);
draw_set_alpha(1);
draw_set_colour(c_white);
var _head = _typed_any ? "BOARD" : "BOARD EMPTY: PLAIN SHOT";
ui_text_draw(UI_STRIP_X, _top - 10, _head, c_white, 0.7);
// Permanent hint: the board key is easy to miss.
ui_text_draw_outlined(UI_STRIP_X + ui_text_width(_head) + 8, _top - 10, "` OR B: REARRANGE", make_colour_rgb(140, 235, 255), c_black);

var _ex = explain_board();
var _rects = {};     // socket -> [x, y, w] on the strip (links are drawn after the keys)
for (var r = 0; r < BOARD_TYPED_ROWS; r++)
{
    var _y = _top + r * UI_ROW_PITCH;
    var _x = UI_STRIP_X;
    var _order = board_row_order(r);
    var _caret_x = -1;
    var _active_row = (_car != noone && _car.row == r && _typed_any);
    if (_active_row && _car.cursor_col < 0) _caret_x = _x - 2;
    var _row_typed = false;

    for (var i = 0; i < array_length(_order); i++)
    {
        var _sock = board_socket(_order[i]);
        var _key = board_keycap(_order[i]);
        var _tier = board_slot(_order[i]).tier;
        var _w = ui_key_width(_sock.width);
        var _info = _ex.sock[_order[i]];
        var _typed = (_info.state == "typed");
        _row_typed = _row_typed || keycap_is_typed(_key);
        var _pressed = (_car != noone && _car.current_socket == _order[i] && _car.key_flash > 0);
        var _tint = _sock.gold ? _gold : (_sock.capacitor ? _cap : c_white);
        _tint = ui_heat_tint(_heat, _tint);
        if (_pressed) _tint = _lit;
        // Keys that will be typed are bright; skipped ones (passives, Tab's skip, a lone ]) are dimmed.
        ui_draw_keycap(_x, _y, _w, _key.label, _pressed, _tint, UI_LABEL_COLOUR, _typed ? 1 : 0.4);
        _rects[$ string(_order[i])] = [_x, _y, _w];

        for (var t = 1; t < _tier; t++)     // tier pips
        {
            draw_set_colour(tier_colour(_tier));
            draw_rectangle(_x + 2 + (t - 1) * 3, _y + 12, _x + 3 + (t - 1) * 3, _y + 12, false);
        }
        if (!keycap_is_implemented(_key))   // not built yet: red corner
        {
            draw_set_colour(make_colour_rgb(230, 50, 50));
            draw_triangle(_x + _w - 5, _y + 1, _x + _w - 1, _y + 1, _x + _w - 1, _y + 5, false);
        }
        if (_info.warn != "") ui_draw_warn_mark(_x, _y);    // no effect where it is
        draw_set_colour(c_white);
        if (_active_row && _car.cursor_col == _sock.col) _caret_x = _x + _w;
        _x += _w + 1;
    }

    // Return marker at the end of every line that types something, once Enter is owned
    if (_row_typed && _has_return)
    {
        var _ret_lit = (_car != noone && _car.return_row == r && _car.return_flash > 0);
        ui_draw_keycap(_x + 2, _y, UI_KEY_ART_W, "~", _ret_lit, _ret_lit ? _lit : make_colour_rgb(190, 195, 210), UI_LABEL_COLOUR, _ret_lit ? 1 : 0.7);
    }
    else if (array_length(_order) == 0)
    {
        ui_text_draw(_x, _y + UI_TEXT_TOP, "-", c_white, 0.4);
    }

    if (_caret_x >= 0 && (_caret_on || _car.state == CARRIAGE_STATE.TYPING))
    {
        draw_set_colour(_lit);
        draw_rectangle(_caret_x, _y + 1, _caret_x, _y + 13, false);
        draw_set_colour(c_white);
    }
}
ui_draw_links(_ex, _rects, 0.85);

// Plain shot: a blank key that lights on each click
if (!_typed_any)
{
    var _pl_lit = (_car != noone && _car.plain_flash > 0);
    ui_draw_keycap(UI_STRIP_X, _top + UI_ROW_PITCH * 1.5, UI_KEY_ART_W, "", _pl_lit, _pl_lit ? _lit : ui_heat_tint(_heat, c_white));
}

// ------------------------------------------------------------ Heat (temporary debug number)
if (_pl != noone)
{
    var _hc = (_heat >= HEAT_OVERCLOCK) ? make_colour_rgb(255, 90, 60) : ((_heat >= HEAT_TIER_2) ? make_colour_rgb(255, 170, 90) : ((_heat >= HEAT_TIER_1) ? make_colour_rgb(255, 230, 140) : c_white));
    var _label = "HEAT " + string(floor(_heat));
    if (_heat >= HEAT_OVERCLOCK) _label += "  OVERCLOCKED: NEXT HIT CRASHES";
    ui_text_draw_outlined(8, 8, _label, _hc, c_black);
    var _sy = 18;
    if (_car != noone && _car.espresso_timer > 0) { ui_text_draw_outlined(8, _sy, "ESPRESSO " + string(ceil(_car.espresso_timer / 60)), make_colour_rgb(200, 150, 100), c_black); _sy += 9; }
    if (_pl.caffeine_timer > 0) { ui_text_draw_outlined(8, _sy, "CAFFEINE " + string(ceil(_pl.caffeine_timer / 60)), make_colour_rgb(200, 150, 100), c_black); _sy += 9; }
    if (_pl.caps_mode) { ui_text_draw_outlined(8, _sy, "CAPS LOCK ON: FASTER, HARDER, HOTTER", ((blink div 15) mod 2 == 0) ? make_colour_rgb(215, 150, 255) : c_white, c_black); _sy += 9; }
    if (board_has_tag("SHOCKWAVE_ACTIVE"))
    {
        ui_text_draw_outlined(8, _sy, (_pl.space_cd > 0) ? "SPACE " + string(ceil(_pl.space_cd / 60)) : "SPACE READY", (_pl.space_cd > 0) ? make_colour_rgb(150, 150, 170) : make_colour_rgb(140, 235, 255), c_black);
        _sy += 9;
    }
    if (board_has_tag("ABORT_NOVA") && floor_uses("ABORT_NOVA") == 0) { ui_text_draw_outlined(8, _sy, "EMERGENCY ABORT READY", make_colour_rgb(140, 235, 255), c_black); _sy += 9; }
    var _scs = shortcut_state();
    if (_scs != undefined && _scs.erasure > 0) { ui_text_draw_outlined(8, _sy, "ERASURE +" + string(round(_scs.erasure * 100)) + "% DAMAGE", make_colour_rgb(255, 160, 200), c_black); _sy += 9; }
    // Scrap (paperclips), top right
    var _scrap = "SCRAP " + string(obj_game.run.scrap);
    ui_text_draw_outlined(GUI_W - 8 - ui_text_width(_scrap) - (array_length(card_queue) > 0 && !card_left ? UI_CARD_W + 8 : 0), 8, _scrap, make_colour_rgb(210, 215, 230), c_black);
}

// ------------------------------------------------------------ prompts (only what you can use right now)
var _prompts = ["WASD: MOVE", "ARROWS: FIRE (UP, DOWN, LEFT, RIGHT)"];
if (_has_return) array_push(_prompts, "ENTER: RETURN NOW");
if (board_has_tag("DASH"))
{
    var _two = (_pl != noone) && _pl.dash_max() > 1;
    array_push(_prompts, _two ? "SHIFT: DASH (" + string(_pl.dash_charges) + "/2)" : "SHIFT: DASH");
}
if (board_has_tag("DASH_LATERAL")) array_push(_prompts, board_has_tag("TARGET_SWAP") ? "TAB: SIDE DASH + NEXT TARGET" : "TAB: SIDE DASH");
if (board_has_tag("OVERCLOCK_TOGGLE")) array_push(_prompts, "CAPS LOCK OR Q: OVERCLOCK MODE");
if (board_has_tag("SHOCKWAVE_ACTIVE")) array_push(_prompts, "SPACE: CLEAR BULLETS");
if (shortcut_active("SC_FORCE_QUIT")) array_push(_prompts, "HOLD 4: FORCE QUIT");
if (shortcut_active("SC_TASK_MANAGER")) array_push(_prompts, "HOLD BKSP: TASK MANAGER");
array_push(_prompts, "ESC: PAUSE");
if (DEBUG_ENABLED) array_push(_prompts, "RIGHT MOUSE + TYPE: GIVE KEYCAP (DEBUG)");
for (var i = 0; i < array_length(_prompts); i++)
{
    var _s = _prompts[i];
    ui_text_draw_outlined(GUI_W - 8 - ui_text_width(_s), GUI_H - 10 - (array_length(_prompts) - 1 - i) * 8, _s, make_colour_rgb(200, 200, 215), c_black);
}

// ------------------------------------------------------------ pickup card
if (array_length(card_queue) > 0 && card_queue[0][$ "shortcut"] != undefined)
{
    // A shortcut became active for the first time: name it, its keys, and what it does.
    var _sc = shortcut_get(card_queue[0].shortcut);
    var _cw = UI_CARD_W;
    var _desc = ui_text_wrap(_sc.desc, _cw - 12);
    var _trig = ui_text_wrap(_sc.trigger, _cw - 12);
    var _ch = 44 + (array_length(_desc) + array_length(_trig)) * 7;
    var _in = min(1, card_t / CARD_SLIDE_FRAMES);
    var _out = min(1, (CARD_FRAMES - card_t) / CARD_SLIDE_FRAMES);
    var _ease = 1 - power(1 - min(_in, _out), 3);
    var _cx = card_left ? lerp(-_cw - 10, 6, _ease) : lerp(GUI_W + 10, GUI_W - _cw - 6, _ease);
    var _cy = card_left ? 44 : 6;
    var _sc_col = explain_colour("shortcut");
    draw_set_alpha(0.9);
    draw_set_colour(make_colour_rgb(36, 28, 46));
    draw_rectangle(_cx, _cy, _cx + _cw, _cy + _ch, false);
    draw_set_alpha(1);
    draw_set_colour(_sc_col);
    draw_rectangle(_cx, _cy, _cx + _cw, _cy + _ch, true);
    draw_rectangle(_cx, _cy, _cx + _cw, _cy + 1, false);
    ui_text_draw(_cx + 6, _cy + 5, "SHORTCUT UNLOCKED", _sc_col);
    var _ns = (ui_text_width(_sc.name) * 2 <= _cw - 12) ? 2 : 1;
    ui_scale_begin(_cx + 6, _cy + 14, _ns);
    ui_text_draw(0, 0, string_upper(_sc.name), c_white);
    ui_scale_end();
    ui_text_draw(_cx + 6, _cy + 30, string_upper(_sc.combo), make_colour_rgb(255, 222, 130));
    var _dy = _cy + 40;
    _dy += ui_text_draw_lines(_cx + 6, _dy, _trig, make_colour_rgb(140, 235, 255));
    ui_text_draw_lines(_cx + 6, _dy + 2, _desc, make_colour_rgb(215, 215, 225));
    draw_set_colour(c_white);
}
else if (array_length(card_queue) > 0)
{
    var _res = card_queue[0];
    var _key = keycap_get(_res.key);
    var _cw = UI_CARD_W;
    var _desc = ui_text_wrap(_key.desc, _cw - 12);
    var _built = keycap_is_implemented(_key);
    var _ch = 52 + array_length(_desc) * 7 + (_built ? 0 : 9);
    var _in = min(1, card_t / CARD_SLIDE_FRAMES);
    var _out = min(1, (CARD_FRAMES - card_t) / CARD_SLIDE_FRAMES);
    var _ease = 1 - power(1 - min(_in, _out), 3);
    var _cx = card_left ? lerp(-_cw - 10, 6, _ease) : lerp(GUI_W + 10, GUI_W - _cw - 6, _ease);
    var _cy = card_left ? 44 : 6;
    var _tc = tier_colour(_res.tier);

    draw_set_alpha(0.88);
    draw_set_colour(make_colour_rgb(30, 30, 46));
    draw_rectangle(_cx, _cy, _cx + _cw, _cy + _ch, false);
    draw_set_alpha(1);
    draw_set_colour(_tc);
    draw_rectangle(_cx, _cy, _cx + _cw, _cy + _ch, true);
    draw_rectangle(_cx, _cy, _cx + _cw, _cy + 1, false);

    // the keycap at 2x (wide keys capped so the card stays small)
    var _kw = min(ui_key_width(_key.width), 40);
    ui_scale_begin(_cx + 6, _cy + 6, 2);
    ui_draw_keycap(0, 0, _kw, _key.label, false, (_res.tier == 1) ? c_white : merge_colour(c_white, _tc, 0.45));
    ui_scale_end();

    var _tx = _cx + 12 + _kw * 2;
    var _ns = (ui_text_width(_key.name) * 2 <= _cx + _cw - 6 - _tx) ? 2 : 1;   // the name at 2x when it fits
    ui_scale_begin(_tx, _cy + 7 + (2 - _ns) * 3, _ns);
    ui_text_draw(0, 0, _key.name, c_white);
    ui_scale_end();
    ui_text_draw(_tx, _cy + 21, string_upper(tier_name(_res.tier)), _tc);
    var _status;
    if (_res.is_new) _status = "NEW, " + (_res.on_board ? "PLACED ON BOARD" : "SENT TO STASH");
    else if (_res.old_tier == _res.tier) _status = "ALREADY AT MAX TIER";
    else _status = "UPGRADED " + tier_name(_res.old_tier) + " -> " + tier_name(_res.tier) + (_res.on_board ? ", ON BOARD" : ", IN STASH");
    ui_text_draw(_tx, _cy + 30, _status, _res.is_new ? make_colour_rgb(140, 235, 255) : make_colour_rgb(255, 222, 130));

    var _dy = _cy + 44;
    _dy += ui_text_draw_lines(_cx + 6, _dy, _desc, make_colour_rgb(215, 215, 225));
    if (!_built) ui_text_draw(_cx + 6, _dy + 2, "NOT BUILT YET: COLLECTED, BUT DOES NOTHING FOR NOW", make_colour_rgb(240, 90, 90));
    draw_set_colour(c_white);
}

// ------------------------------------------------------------ KERNEL-11's health (3 segments) and Heat gauge
with (obj_kernel)
{
    if (!active || state == ENEMY_STATE.DEAD) break;
    var _bw = 300, _bx = GUI_W / 2 - _bw / 2, _by = 30;
    ui_text_draw_centred(GUI_W / 2, _by - 12, "KERNEL-11" + (shield ? "  [SHIELDED: BREAK THE CORES]" : "  PHASE " + string(phase)),
        shield ? make_colour_rgb(140, 235, 255) : make_colour_rgb(120, 220, 160));
    draw_set_colour(make_colour_rgb(20, 20, 30));
    draw_rectangle(_bx - 2, _by - 2, _bx + _bw + 2, _by + 9, false);
    for (var i = 0; i < 3; i++)
    {
        var _sx0 = _bx + i * (_bw / 3) + (i > 0 ? 2 : 0), _sx1 = _bx + (i + 1) * (_bw / 3) - (i < 2 ? 2 : 0);
        var _lo = hp_max * i / 3, _hi = hp_max * (i + 1) / 3;
        var _f = clamp((hp - _lo) / (_hi - _lo), 0, 1);
        draw_set_colour(make_colour_rgb(50, 50, 64));
        draw_rectangle(_sx0, _by, _sx1, _by + 7, false);
        draw_set_colour((3 - i == phase) ? ((phase == 3) ? make_colour_rgb(255, 90, 60) : make_colour_rgb(120, 220, 160)) : make_colour_rgb(80, 150, 110));
        if (_f > 0) draw_rectangle(_sx1 - (_sx1 - _sx0) * _f, _by, _sx1, _by + 7, false);
    }
    if (phase == 3)
    {
        var _hy = _by + 14;
        draw_set_colour(make_colour_rgb(50, 50, 64));
        draw_rectangle(_bx + 60, _hy, _bx + _bw - 60, _hy + 4, false);
        draw_set_colour((crashed > 0) ? make_colour_rgb(140, 200, 255) : make_colour_rgb(255, 150, 40));
        draw_rectangle(_bx + 60, _hy, _bx + 60 + (_bw - 120) * kheat / 100, _hy + 4, false);
        ui_text_draw_centred(GUI_W / 2, _hy + 7, (crashed > 0) ? "CRASHED!" : "KERNEL HEAT " + string(floor(kheat)), c_white);
    }
    draw_set_colour(c_white);
}

// ------------------------------------------------------------ shortcut callout
if (obj_game.callout_timer > 0)
{
    var _ca = min(1, obj_game.callout_timer / 30);
    var _cs = 3;
    var _cy2 = GUI_H * 0.28 + sin(blink * 0.12) * 2;
    ui_text_draw_scaled(GUI_W / 2 - ui_text_width(obj_game.callout) * _cs / 2, _cy2, obj_game.callout, _cs, _lit, _ca);
    ui_text_draw_centred_outline(GUI_W / 2, _cy2 + 6 * _cs + 4, obj_game.callout_sub, c_white, _ca);
}

// ------------------------------------------------------------ key self-test results (debug word SELFTEST)
if (obj_game.selftest_timer > 0)
{
    var _res = obj_game.selftest_results;
    var _sy = 30;
    var _per = 38;      // rows per column
    var _cols = ceil(array_length(_res) / _per);
    var _colw = (GUI_W - 12) / max(1, _cols);
    draw_set_alpha(0.85);
    draw_set_colour(c_black);
    draw_rectangle(6, _sy - 4, GUI_W - 6, _sy + 8 * min(_per, array_length(_res)) + 2, false);
    draw_set_alpha(1);
    for (var i = 0; i < array_length(_res); i++)
    {
        var _r = _res[i];
        var _t = (_r.pass ? "PASS " : "FAIL ") + _r.name;
        while (ui_text_width(_t) > _colw - 6 && string_length(_t) > 8) _t = string_copy(_t, 1, string_length(_t) - 1);
        ui_text_draw(10 + (i div _per) * _colw, _sy + (i mod _per) * 8, _t, _r.pass ? make_colour_rgb(120, 230, 120) : make_colour_rgb(255, 90, 70));
    }
}

// ------------------------------------------------------------ debug give (right mouse)
var _g = obj_game;
if (_g.debug_typing) ui_text_draw_outlined(8, 28, "GIVE KEYCAP: " + _g.debug_buffer + (_caret_on ? "_" : ""), c_yellow, c_black);
if (_g.debug_toast_timer > 0) ui_text_draw_outlined(8, 36, _g.debug_toast, c_white, c_black);
