draw_set_alpha(0.65);
draw_set_colour(c_black);
draw_rectangle(0, 0, GUI_W, GUI_H, false);
draw_set_alpha(1);
var _title = (mode == "win") ? "START MENU: PICK ONE FREE KEYCAP" : "CONTEXT MENU: PICK ONE";
ui_text_draw_scaled(GUI_W / 2 - ui_text_width(_title), 40, _title, 2, make_colour_rgb(140, 235, 255));
var _n = array_length(options);
var _cw = 150, _gap = 12;
var _x0 = GUI_W / 2 - (_n * _cw + (_n - 1) * _gap) / 2;
for (var i = 0; i < _n; i++)
{
    var _k = keycap_get(options[i]);
    var _x = _x0 + i * (_cw + _gap), _y = 80;
    var _on = (i == sel);
    var _desc = ui_text_wrap(_k.desc, _cw - 12);
    var _h = 64 + array_length(_desc) * 7;
    draw_set_alpha(0.9);
    draw_set_colour(make_colour_rgb(30, 30, 46));
    draw_rectangle(_x, _y, _x + _cw, _y + _h, false);
    draw_set_alpha(1);
    draw_set_colour(_on ? make_colour_rgb(255, 222, 130) : make_colour_rgb(90, 90, 120));
    draw_rectangle(_x, _y, _x + _cw, _y + _h, true);
    if (_on) draw_rectangle(_x - 1, _y - 1, _x + _cw + 1, _y + _h + 1, true);
    var _kw = min(ui_key_width(_k.width), 40);
    ui_scale_begin(_x + 6, _y + 6, 2);
    ui_draw_keycap(0, 0, _kw, _k.label, _on);
    ui_scale_end();
    ui_text_draw(_x + 6, _y + 40, string(i + 1) + ". " + string_upper(_k.name), c_white);
    var _own = run_has_key(_k.id) ? "OWNED: GOES UP A TIER" : ((_k.kind == KEY_KIND.RAIL) ? "NEW RAIL KEY (ROW 5)" : "NEW");
    ui_text_draw(_x + 6, _y + 49, _own, make_colour_rgb(140, 235, 255));
    ui_text_draw_lines(_x + 6, _y + 60, _desc, make_colour_rgb(215, 215, 225));
}
ui_text_draw_centred(GUI_W / 2, GUI_H - 40, "LEFT / RIGHT OR 1-" + string(_n) + ": CHOOSE    ENTER OR SPACE: TAKE IT", c_white);
draw_set_colour(c_white);
