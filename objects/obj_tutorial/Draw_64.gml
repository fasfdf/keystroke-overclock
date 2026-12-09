/// One short line, centred, just above the board strip. Hidden behind the board menu and the crash.
if (current < 0 || fade <= 0 || instance_exists(obj_board_menu) || instance_exists(obj_crash)) exit;
if (instance_exists(obj_tut_floor)) exit;
var _txt = steps[current].text;
var _w = ui_text_width(_txt) * TUT_TEXT_SCALE;
var _strip_top = GUI_H - UI_STRIP_BOTTOM - BOARD_TYPED_ROWS * UI_ROW_PITCH - 14;
var _y = _strip_top - TUT_ABOVE_STRIP;
var _x = floor((GUI_W - _w) / 2);
draw_set_alpha(0.6 * fade);
draw_set_colour(c_black);
draw_rectangle(_x - 6, _y - 4, _x + _w + 6, _y + UI_TEXT_H * TUT_TEXT_SCALE + 2, false);
draw_set_alpha(1);
ui_text_draw_scaled(_x, _y, _txt, TUT_TEXT_SCALE, make_colour_rgb(255, 236, 160), fade);
draw_set_colour(c_white);
