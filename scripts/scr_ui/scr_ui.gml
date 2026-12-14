// scr_ui: drawing helpers. Keycaps use Kenney's blank key (spr_keycap: frame 0 up, frame 1 pressed),
// stretched for wide keys. Text uses spr_font_key, a 3 x 5 pixel font cut from Kenney's key labels
// (glyph table in scr_font). The font is uppercase only; lowercase text is drawn in uppercase.

function ui_text_width(_str)
{
    var _s = string_upper(_str);
    var _map = ui_font_map();
    var _adv = ui_font_advance();
    var _w = 0;
    for (var i = 1; i <= string_length(_s); i++)
    {
        var _p = string_pos(string_char_at(_s, i), _map);
        _w += (_p > 0) ? _adv[_p - 1] : UI_FONT_SPACE;
    }
    return max(0, _w - 1);
}

/// Draw text with its top-left at (x, y).
function ui_text_draw(_x, _y, _str, _col = c_white, _alpha = 1)
{
    var _s = string_upper(_str);
	draw_set_font(global.sprite_fonts.pixel);
	draw_text_colour(_x, _y, _s, _col, _col, _col, _col, _alpha);
	/*
    var _map = ui_font_map();
    var _adv = ui_font_advance();
    var _cx = round(_x);
    for (var i = 1; i <= string_length(_s); i++)
    {
        var _p = string_pos(string_char_at(_s, i), _map);
        if (_p > 0)
        {
            draw_sprite_ext(spr_font_key, _p - 1, _cx, round(_y), 1, 1, 0, _col, _alpha);
            _cx += _adv[_p - 1];
        }
        else _cx += UI_FONT_SPACE;
    }
	*/
}

/// Text drawn at a whole-number scale with a dark drop outline, for callouts.
function ui_text_draw_scaled(_x, _y, _str, _scale, _col = c_white, _alpha = 1)
{
    var _s = string_upper(_str);
	draw_set_font(global.sprite_fonts.pixel);
	draw_text_transformed_color(round(_x) + _scale, round(_y) + _scale, _s, _scale, _scale, 0, c_black, c_black, c_black, c_black, _alpha);
	draw_text_transformed_color(round(_x), round(_y), _s, _scale, _scale, 0, _col, _col, _col, _col, _alpha);
	/*
    var _map = ui_font_map();
    var _adv = ui_font_advance();
    for (var _pass = 0; _pass < 2; _pass++)
    {
        var _cx = round(_x) + ((_pass == 0) ? _scale : 0);
        var _cy = round(_y) + ((_pass == 0) ? _scale : 0);
        var _c = (_pass == 0) ? c_black : _col;
        for (var i = 1; i <= string_length(_s); i++)
        {
            var _p = string_pos(string_char_at(_s, i), _map);
            if (_p > 0)
            {
                draw_sprite_ext(spr_font_key, _p - 1, _cx, _cy, _scale, _scale, 0, _c, _alpha);
                _cx += _adv[_p - 1] * _scale;
            }
            else _cx += UI_FONT_SPACE * _scale;
        }
    }
	*/
}

/// Text centred on x, top at y.
function ui_text_draw_centred(_x, _y, _str, _col = c_white, _alpha = 1)
{
    ui_text_draw(_x - floor(ui_text_width(_str) / 2), _y, _str, _col, _alpha);
}

function ui_text_draw_centred_outline(_x, _y, _str, _col = c_white, _alpha = 1, _outline = c_black)
{
	for (var dx = -1; dx <= 1; dx++)
        for (var dy = -1; dy <= 1; dy++)
            if (dx != 0 || dy != 0) ui_text_draw(_x - floor(ui_text_width(_str) / 2) + dx, _y + dy, _str, _outline, _alpha);
    ui_text_draw(_x - floor(ui_text_width(_str) / 2), _y, _str, _col, _alpha);
}

/// Text with a 1 px dark outline, for drawing over the game world.
function ui_text_draw_outlined(_x, _y, _str, _col = c_white, _outline = c_black)
{
    for (var dx = -1; dx <= 1; dx++)
        for (var dy = -1; dy <= 1; dy++)
            if (dx != 0 || dy != 0) ui_text_draw(_x + dx, _y + dy, _str, _outline);
    ui_text_draw(_x, _y, _str, _col);
}

/// A keycap _w pixels wide at (x, y). _tint colours the key body; the label is drawn in _label_col.
/// A pressed key sinks 1 px (frame 1 of spr_keycap is Kenney's dark key, kept for later use).
function ui_draw_keycap(_x, _y, _w, _label, _pressed, _tint = c_white, _label_col = UI_LABEL_COLOUR, _alpha = 1)
{
    var _img = 0;
    if (_pressed) _y += 1;
    if (_w <= UI_KEY_ART_W)
    {
        draw_sprite_ext(spr_keycap, _img, _x, _y, _w / UI_KEY_ART_W, 1, 0, _tint, _alpha);
    }
    else
    {
        var _mid = _w - UI_KEY_CAP * 2;
        draw_sprite_part_ext(spr_keycap, _img, 0, 0, UI_KEY_CAP, 16, _x, _y, 1, 1, _tint, _alpha);
        draw_sprite_part_ext(spr_keycap, _img, UI_KEY_CAP, 0, 1, 16, _x + UI_KEY_CAP, _y, _mid, 1, _tint, _alpha);
        draw_sprite_part_ext(spr_keycap, _img, UI_KEY_ART_W - UI_KEY_CAP, 0, UI_KEY_CAP, 16, _x + _w - UI_KEY_CAP, _y, 1, 1, _tint, _alpha);
    }
    var _tw = ui_text_width(_label);
    ui_text_draw(_x + floor((_w - _tw) / 2), _y + UI_TEXT_TOP, _label, _label_col, _alpha);
}

/// Width in GUI pixels of a keycap of _units width.
function ui_key_width(_units)
{
    return round(_units * UI_KEY_PITCH) - 1;
}

/// A filled ring (annulus) built from a triangle strip. Works on every target, including the web.
function ui_draw_ring(_x, _y, _r, _thick, _col, _alpha)
{
    var _inner = max(0, _r - _thick);
    var _steps = clamp(round(_r * 0.8), 12, 64);
    draw_primitive_begin(pr_trianglestrip);
    for (var i = 0; i <= _steps; i++)
    {
        var _a = i / _steps * 360;
        draw_vertex_colour(_x + lengthdir_x(_r, _a), _y + lengthdir_y(_r, _a), _col, _alpha);
        draw_vertex_colour(_x + lengthdir_x(_inner, _a), _y + lengthdir_y(_inner, _a), _col, _alpha);
    }
    draw_primitive_end();
}

/// Split text into lines no wider than _width pixels (breaks at spaces).
function ui_text_wrap(_str, _width)
{
    var _words = string_split(_str, " ");
    var _lines = [];
    var _line = "";
    for (var i = 0; i < array_length(_words); i++)
    {
        var _try = (_line == "") ? _words[i] : _line + " " + _words[i];
        if (_line != "" && ui_text_width(_try) > _width)
        {
            array_push(_lines, _line);
            _line = _words[i];
        }
        else _line = _try;
    }
    if (_line != "") array_push(_lines, _line);
    return _lines;
}

/// Draw wrapped lines; returns the height used.
function ui_text_draw_lines(_x, _y, _lines, _col = c_white, _alpha = 1, _pitch = 7)
{
    for (var i = 0; i < array_length(_lines); i++) ui_text_draw(_x, _y + i * _pitch, _lines[i], _col, _alpha);
    return array_length(_lines) * _pitch;
}

/// Run drawing at an integer scale from (x, y): everything drawn inside uses unscaled coordinates from 0, 0.
function ui_scale_begin(_x, _y, _scale)
{
    matrix_set(matrix_world, matrix_build(_x, _y, 0, 0, 0, 0, _scale, _scale, 1));
}

function ui_scale_end()
{
    matrix_set(matrix_world, matrix_build_identity());
}

/// Width in world or menu pixels of a keycap of _units width at MENU_KEY_PITCH.
function ui_menu_key_width(_units)
{
    return round(_units * MENU_KEY_PITCH) - 1;
}

/// Queue a pickup card (the result struct from keycap_collect).
function hud_card_push(_res)
{
    with (obj_hud) array_push(card_queue, _res);
}

/// Keycap tint for the current Heat tier (placeholder feedback: warmer per tier, red glow at 100+).
function ui_heat_tint(_heat, _base)
{
    if (_heat >= HEAT_OVERCLOCK) return merge_colour(_base, make_colour_rgb(255, 110, 90), 0.55 + 0.25 * sin(current_time * 0.015));
    if (_heat >= HEAT_TIER_2) return merge_colour(_base, make_colour_rgb(255, 170, 120), 0.45);
    if (_heat >= HEAT_TIER_1) return merge_colour(_base, make_colour_rgb(255, 215, 170), 0.35);
    return _base;
}

/// A small warning mark (top-left of a keycap): the key has no effect where it is placed.
function ui_draw_warn_mark(_x, _y)
{
    draw_set_colour(c_black);
    draw_rectangle(_x - 1, _y - 1, _x + 3, _y + 5, false);
    draw_set_colour(explain_colour("warn"));
    draw_rectangle(_x + 1, _y, _x + 1, _y + 2, false);
    draw_point(_x + 1, _y + 4);
    draw_set_colour(c_white);
}

/// The links between keys that affect each other (from explain_board), over keys drawn at _rects
/// (socket string -> [x, y, w], keys 16 px tall): a line from a number down to the key below it, an arrow from
/// Shift or Tab to the key it changes, a curved arrow from Comma or Quote back to its shot, a bracket around
/// grouped keys. Keys not in _rects are left out.
function ui_draw_links(_ex, _rects, _alpha)
{
    draw_set_alpha(_alpha);
    for (var i = 0; i < array_length(_ex.links); i++)
    {
        var _l = _ex.links[i];
        var _a = _rects[$ string(_l.a)], _b = _rects[$ string(_l.b)];
        if (_a == undefined || _b == undefined) continue;
        var _col = explain_colour(_l.cat);
        draw_set_colour(_col);
        var _ax = _a[0] + _a[2] / 2, _bx = _b[0] + _b[2] / 2;
        switch (_l.kind)
        {
            case "below":       // number (or Zero) down to the key under it
                draw_line(_ax, _a[1] + 14, _bx, _b[1] + 1);
                draw_rectangle(_bx - 1, _b[1], _bx + 1, _b[1] + 1, false);
                break;
            case "arrow":       // Shift or Tab to the key it changes
                if (_a[1] == _b[1])
                {
                    var _y = _a[1] + 15;
                    draw_line(_ax, _y, _bx, _y);
                    var _d = sign(_bx - _ax);
                    draw_line(_bx, _y, _bx - _d * 2, _y - 2);
                    draw_line(_bx, _y, _bx - _d * 2, _y + 2);
                }
                else draw_line(_ax, (_b[1] > _a[1]) ? _a[1] + 14 : _a[1] + 1, _bx, (_b[1] > _a[1]) ? _b[1] + 1 : _b[1] + 14);
                break;
            case "curve":       // Comma or Quote back to the shot it uses: an arc over the row
                var _px = _ax, _py = _a[1];
                for (var s = 1; s <= 8; s++)
                {
                    var _t = s / 8;
                    var _nx = lerp(_ax, _bx, _t);
                    var _ny = _a[1] - sin(_t * pi) * 5;
                    draw_line(_px, _py, _nx, _ny);
                    _px = _nx; _py = _ny;
                }
                draw_line(_bx, _b[1], _bx + 2, _b[1] - 2);
                draw_line(_bx, _b[1], _bx - 2, _b[1] - 2);
                break;
        }
    }
    // Brackets around grouped keys
    draw_set_colour(explain_colour("flow"));
    for (var g = 0; g < array_length(_ex.groups); g++)
    {
        var _gr = _ex.groups[g];
        var _o = _rects[$ string(_gr.open)];
        var _c = (_gr.close >= 0) ? _rects[$ string(_gr.close)] : undefined;
        if (_c == undefined && array_length(_gr.members) > 0) _c = _rects[$ string(_gr.members[array_length(_gr.members) - 1])];
        if (_o == undefined || _c == undefined) continue;
        draw_rectangle(_o[0] - 1, _o[1] - 1, _c[0] + _c[2], _o[1] + 15, true);
    }
    draw_set_alpha(1);
    draw_set_colour(c_white);
}

function ui_start_transition(_target_room, _on_switch = undefined)
{
    var _tr = instance_find(obj_transition, 0);
    if (_tr == noone)
    {
        _tr = instance_create_depth(0, 0, -15000, obj_transition);
    }
    with (_tr)
    {
        phase = "in";
        timer = 0;
        target_room = _target_room;
        on_switch = _on_switch;
    }
}

function ui_return_to_main_menu()
{
    var _menu_room = asset_get_index("rm_main_menu");
    if (_menu_room < 0 || !room_exists(_menu_room)) _menu_room = asset_get_index("rm_menu");
    if (_menu_room < 0 || !room_exists(_menu_room)) _menu_room = room;

    ui_start_transition(_menu_room, function() {
        display_set_gui_size(GUI_W, GUI_H);
        if (instance_exists(obj_game))
        {
            with (obj_game)
            {
                world_hold = false;
                world_freeze = 0;
                tut_from_menu = false;
                debug_typing = false;
                menu_cooldown = 0;
                callout_timer = 0;
                debug_toast_timer = 0;
            }
        }
        if (asset_get_type("obj_pause") == asset_object && instance_exists(obj_pause)) with (obj_pause) instance_destroy();
        if (asset_get_type("obj_board_menu") == asset_object && instance_exists(obj_board_menu)) with (obj_board_menu) instance_destroy();
        if (asset_get_type("obj_choice") == asset_object && instance_exists(obj_choice)) with (obj_choice) instance_destroy();
        if (asset_get_type("obj_win") == asset_object && instance_exists(obj_win)) with (obj_win) instance_destroy();
        if (asset_get_type("obj_crash") == asset_object && instance_exists(obj_crash)) with (obj_crash) instance_destroy();
    });
}