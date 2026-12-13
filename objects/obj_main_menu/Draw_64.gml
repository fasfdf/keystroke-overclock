draw_set_font(global.sprite_fonts.pixel);
draw_set_halign(fa_left);
draw_set_valign(fa_top);

draw_set_colour(cfg.bg_col_base);
draw_rectangle(0, 0, menu_w, menu_h, false);

if (cfg.bg_mode == "SPRITE" && sprite_exists(cfg.bg_sprite))
{
    draw_sprite_stretched(cfg.bg_sprite, 0, 0, 0, menu_w, menu_h);
}
else if (cfg.bg_mode == "GRID")
{
    var _grid_sz = 48;
    var _scroll_x = (t * 0.5) mod _grid_sz;
    var _scroll_y = (t * 0.3) mod _grid_sz;

    draw_set_colour(cfg.bg_col_grid);
    draw_set_alpha(0.45);
    for (var gx = -_grid_sz; gx < menu_w + _grid_sz; gx += _grid_sz)
    {
        draw_line(gx + _scroll_x, 0, gx + _scroll_x - 70, menu_h);
    }
    for (var gy = -_grid_sz; gy < menu_h + _grid_sz; gy += _grid_sz)
    {
        draw_line(0, gy + _scroll_y, menu_w, gy + _scroll_y);
    }

    draw_set_alpha(0.08);
    draw_set_colour(cfg.bg_col_accent);
    draw_primitive_begin(pr_trianglestrip);
    draw_vertex(menu_w - 280, 0);
    draw_vertex(menu_w, 0);
    draw_vertex(menu_w - 440, menu_h);
    draw_vertex(menu_w, menu_h);
    draw_primitive_end();

    for (var i = 0; i < array_length(motes); i++)
    {
        var _m = motes[i];
        draw_set_alpha(_m.a);
        draw_set_colour(merge_colour(cfg.bg_col_grid, cfg.title_col_top, 0.4));
        draw_rectangle(_m.x, _m.y, _m.x + _m.sz, _m.y + _m.sz, false);
    }

    draw_set_alpha(0.12);
    draw_set_colour(c_black);
    for (var sy = 0; sy < menu_h; sy += 4)
    {
        draw_line(0, sy, menu_w, sy);
    }
    draw_set_alpha(1);
}

var _title = string_upper(cfg.title_text);
var _cx = cfg.title_x;
var _cy = cfg.title_y;
var _len = string_length(_title);

for (var i = 1; i <= _len; i++)
{
    var _ch = string_char_at(_title, i);
    var _fx = variable_struct_exists(cfg.char_fx, string(i)) ? cfg.char_fx[$ string(i)] : undefined;

    var _sc = cfg.title_scale * ((_fx != undefined && variable_struct_exists(_fx, "scale_mult")) ? _fx.scale_mult : 1);
    var _ox = 0;
    var _oy = 0;

    if (_fx != undefined)
    {
        if (variable_struct_exists(_fx, "shake"))
        {
            _ox += random_range(-_fx.shake, _fx.shake);
            _oy += random_range(-_fx.shake, _fx.shake);
        }
        if (variable_struct_exists(_fx, "wave_amp"))
        {
            var _wspd = variable_struct_exists(_fx, "wave_spd") ? _fx.wave_spd : 0.08;
            _oy += sin(t * _wspd + i * 0.7) * _fx.wave_amp;
        }
    }

    var _col1 = (_fx != undefined && variable_struct_exists(_fx, "col")) ? _fx.col : cfg.title_col_top;
    var _col2 = (_fx != undefined && variable_struct_exists(_fx, "col")) ? _fx.col : cfg.title_col_bot;

    var _dx = round(_cx + _ox);
    var _dy = round(_cy + _oy);

    draw_text_transformed_colour(_dx + 4, _dy + 4, _ch, _sc, _sc, 0, cfg.title_shadow, cfg.title_shadow, cfg.title_shadow, cfg.title_shadow, 0.85);

    for (var ox = -2; ox <= 2; ox += 2)
    {
        for (var oy = -2; oy <= 2; oy += 2)
        {
            if (ox != 0 || oy != 0)
            {
                draw_text_transformed_colour(_dx + ox, _dy + oy, _ch, _sc, _sc, 0, cfg.title_outline, cfg.title_outline, cfg.title_outline, cfg.title_outline, 1);
            }
        }
    }

    draw_text_transformed_colour(_dx, _dy, _ch, _sc, _sc, 0, _col1, _col1, _col2, _col2, 1);

    _cx += (string_width(_ch) + cfg.title_spacing) * _sc;
}

var _sub_y = cfg.title_y + (string_height("A") * cfg.title_scale) + 12;
draw_set_colour(cfg.bg_col_accent);
draw_rectangle(cfg.title_x, _sub_y - 8, cfg.title_x + 360, _sub_y - 6, false);
draw_text_transformed_colour(cfg.title_x, _sub_y, cfg.subtitle_text, cfg.subtitle_scale, cfg.subtitle_scale, 0, cfg.subtitle_col, cfg.subtitle_col, cfg.subtitle_col, cfg.subtitle_col, 0.9);

var _list = menus[$ current_page];
var _n = array_length(_list);

for (var i = 0; i < _n; i++)
{
    var _item = _list[i];
    var _is_hi = (i == sel && _item.enabled && _item.type != "slider");
    var _off = (_item.type == "slider") ? 0 : ((i < array_length(btn_off_x)) ? round(btn_off_x[i]) : 0);

    var _bx_left = -cfg.btn_slant;
    var _by      = round(cfg.btn_y + i * (cfg.btn_h + cfg.btn_gap));
    var _w       = cfg.btn_w + (_is_hi ? 16 : 0) + _off;
    var _h       = cfg.btn_h;
    var _sl      = cfg.btn_slant;

    var _slider_lay = undefined;
    if (_item.type == "slider")
    {
        _slider_lay = get_slider_layout(_item, 0, false);
        _bx_left = _slider_lay.bx_left;
        _w = _slider_lay.w;
    }

    var _bg_col   = !_item.enabled ? cfg.col_bg_disabled  : (_is_hi ? cfg.col_bg_hover : cfg.col_bg_idle);
    var _edge_col = !_item.enabled ? cfg.col_bg_disabled  : (_is_hi ? cfg.col_edge_hover : cfg.col_edge_idle);
    var _txt_col  = !_item.enabled ? cfg.col_txt_disabled : (_is_hi ? cfg.col_txt_hover : cfg.col_txt_idle);

    var _x_tl = _bx_left,            _y_tl = _by;
    var _x_tr = _bx_left + _w + _sl, _y_tr = _by;
    var _x_bl = _bx_left,            _y_bl = _by + _h;
    var _x_br = _bx_left + _w,       _y_br = _by + _h;

    draw_set_alpha(0.45);
    draw_set_colour(c_black);
    draw_primitive_begin(pr_trianglestrip);
    draw_vertex(_x_tl + 5, _y_tl + 5);
    draw_vertex(_x_tr + 5, _y_tr + 5);
    draw_vertex(_x_bl + 5, _y_bl + 5);
    draw_vertex(_x_br + 5, _y_br + 5);
    draw_primitive_end();
    draw_set_alpha(1);

    draw_set_colour(_bg_col);
    draw_primitive_begin(pr_trianglestrip);
    draw_vertex(_x_tl, _y_tl);
    draw_vertex(_x_tr, _y_tr);
    draw_vertex(_x_bl, _y_bl);
    draw_vertex(_x_br, _y_br);
    draw_primitive_end();

    draw_set_colour(_edge_col);
    draw_line(_x_tr, _y_tr, _x_br, _y_br);
    draw_line(_x_br, _y_br, _x_bl, _y_bl);

    var _tsc = cfg.btn_text_scale;
    var _tx  = 72 + _off;
    var _ty  = _by + floor((_h - string_height("A") * _tsc) / 2);

    if (!_is_hi && _item.enabled)
    {
        draw_text_transformed_colour(_tx + 2, _ty + 2, _item.label, _tsc, _tsc, 0, c_black, c_black, c_black, c_black, 1);
    }
    draw_text_transformed_colour(_tx, _ty, _item.label, _tsc, _tsc, 0, _txt_col, _txt_col, _txt_col, _txt_col, 1);

    if (_item.type == "slider")
    {
        var _val = _item.get_val();
        var _bar_w = _slider_lay.bar_w;
        var _bar_x = _slider_lay.bar_x;
        var _bar_y = _by + 12;
        var _bar_h = _h - 24;

        draw_set_colour(make_colour_rgb(15, 19, 30));
        draw_rectangle(_bar_x, _bar_y, _bar_x + _bar_w, _bar_y + _bar_h, false);

        var _fill_col = cfg.col_bg_hover;
        draw_set_colour(_fill_col);
        draw_rectangle(_bar_x + 4, _bar_y + 4, _bar_x + 4 + (_bar_w - 8) * _val, _bar_y + _bar_h - 4, false);

        var _handle_x = _bar_x + 4 + (_bar_w - 8) * _val;
        var _handle_y = _bar_y + _bar_h * 0.5;
        draw_set_colour(cfg.col_bg_hover);
        draw_rectangle(_handle_x - 4, _handle_y - 12, _handle_x + 4, _handle_y + 12, false);
        draw_set_colour(cfg.col_bg_idle);
        draw_rectangle(_handle_x - 2, _handle_y - 10, _handle_x + 2, _handle_y + 10, false);

        if (hovered_idx == i || (dragging_slider && current_page == "options" && i == 0))
        {
            var _pct_str = "// " + string(round(_val * 100)) + "%";
            draw_text_transformed_colour(_x_tr + 20, _ty + 6, _pct_str, 2, 2, 0, cfg.subtitle_col, cfg.subtitle_col, cfg.subtitle_col, cfg.subtitle_col, 1);
        }
    }
    else if (_is_hi && variable_struct_exists(_item, "sub"))
    {
        var _sub_x = _x_tr + 20;
        draw_text_transformed_colour(_sub_x, _ty + 6, "// " + _item.sub, 2, 2, 0, cfg.subtitle_col, cfg.subtitle_col, cfg.subtitle_col, cfg.subtitle_col, 1);
    }
}

var _guide = (current_page == "main") ? "ARROWS / MOUSE: SELECT\n\nENTER: CONFIRM" : "LEFT/RIGHT: ADJUST\n\nESC / BACKSPACE: BACK";
draw_text_transformed_colour(32, menu_h - 64, _guide, 2, 2, 0, make_colour_rgb(145, 158, 182), make_colour_rgb(145, 158, 182), make_colour_rgb(145, 158, 182), make_colour_rgb(145, 158, 182), 1);

draw_set_colour(c_white);