/// The two-line explanation for the current step, with its keys drawn as keycaps, in a clear panel at the top.
if (instance_exists(obj_board_menu) || instance_exists(obj_crash)) exit;
var _i = min(step, array_length(steps) - 1);
var _s = steps[_i];
var _sc = TUT_PANEL_SCALE;
var _keys = _s.keys;

// measure: keycaps on the left, two lines of text on the right
var _kw = 0;
for (var k = 0; k < array_length(_keys); k++)
{
    var _l = _keys[k];
    var _u = (string_length(_l) > 2 && string_char_at(_l, 1) != "@") ? 2.25 : 1;
    _kw += ui_key_width(_u) * _sc + 3;
}
var _tw = max(ui_text_width(_s.lines[0]), ui_text_width(_s.lines[1])) * _sc;
var _w = _kw + _tw + 16 + ((_kw > 0) ? 6 : 0);
var _h = 2 * (6 * _sc + 4) + 10;
var _x0 = floor((GUI_W - _w) / 2), _y0 = 24;

draw_set_alpha(0.86);
draw_set_colour(make_colour_rgb(20, 20, 34));
draw_rectangle(_x0, _y0, _x0 + _w, _y0 + _h, false);
draw_set_alpha(1);
draw_set_colour(make_colour_rgb(255, 222, 130));
draw_rectangle(_x0, _y0, _x0 + _w, _y0 + _h, true);
ui_text_draw(_x0 + 4, _y0 - 8, "TUTORIAL " + string(_i + 1) + " / " + string(array_length(steps)), make_colour_rgb(255, 222, 130));

var _x = _x0 + 8;
for (var k = 0; k < array_length(_keys); k++)
{
    var _l = _keys[k];
    var _arrow = (string_char_at(_l, 1) == "@");
    var _u = (string_length(_l) > 2 && !_arrow) ? 2.25 : 1;
    var _kwk = ui_key_width(_u);
    ui_scale_begin(_x, _y0 + (_h - 16 * _sc) / 2, _sc);
    ui_draw_keycap(0, 0, _kwk, _arrow ? "" : _l, false);
    if (_arrow)
    {
        // an arrow drawn on the blank key
        var _d = real(string_delete(_l, 1, 1)) * 90;
        var _cx = 6.5, _cy = 7;
        draw_set_colour(UI_LABEL_COLOUR);
        draw_triangle(_cx + lengthdir_x(3, _d), _cy + lengthdir_y(3, _d), _cx + lengthdir_x(3, _d + 135), _cy + lengthdir_y(3, _d + 135),
                      _cx + lengthdir_x(3, _d - 135), _cy + lengthdir_y(3, _d - 135), false);
        draw_set_colour(c_white);
    }
    ui_scale_end();
    _x += _kwk * _sc + 3;
}
if (_kw > 0) _x += 6;
ui_text_draw_scaled(_x, _y0 + 6, _s.lines[0], _sc, c_white);
ui_text_draw_scaled(_x, _y0 + 6 + 6 * _sc + 4, _s.lines[1], _sc, make_colour_rgb(200, 205, 220));

if (done_t > 0)
{
    var _d = txt.done;
    ui_text_draw_scaled(floor((GUI_W - ui_text_width(_d) * 2) / 2), _y0 + _h + 6, _d, 2, make_colour_rgb(120, 230, 120), min(1, done_t / 20));
}
if (skip_ok && !obj_game.tut_from_menu && cur_room == 0 && step <= 1)
{
    var _k = txt.skip;
    ui_text_draw_outlined(floor((GUI_W - ui_text_width(_k)) / 2), _y0 + _h + 22, _k, make_colour_rgb(140, 235, 255), c_black);
}