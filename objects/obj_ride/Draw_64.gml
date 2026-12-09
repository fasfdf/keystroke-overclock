/// The ride: the inside of the freight car, the floor counter, Heat draining, and what you can do.
if (instance_exists(obj_board_menu)) exit;
draw_set_colour(make_colour_rgb(22, 22, 30));
draw_rectangle(0, 0, GUI_W, GUI_H, false);
// walls of the car sliding by
draw_set_colour(make_colour_rgb(34, 34, 44));
for (var i = 0; i < 8; i++)
{
    var _y = ((t * 3 + i * 60) mod (GUI_H + 60)) - 30;
    draw_rectangle(0, _y, GUI_W, _y + 4, false);
}
var _amber = make_colour_rgb(255, 210, 90), _blue = make_colour_rgb(140, 235, 255);
ui_text_draw_scaled(GUI_W / 2 - ui_text_width("FREIGHT ELEVATOR") * 1.5, 40, "FREIGHT ELEVATOR", 3, _blue);
var _up = "GOING UP: " + ((to >= BOSS_FLOOR) ? "TOP FLOOR" : "FLOOR " + string(to)) + " - " + floor_name(to);
ui_text_draw_scaled(GUI_W / 2 - ui_text_width(_up), 90, _up, 2, _amber);
var _h = instance_exists(obj_player) ? obj_player.heat : 0;
var _hx = GUI_W / 2 - 100, _hy = 140;
draw_set_colour(make_colour_rgb(60, 60, 76));
draw_rectangle(_hx, _hy, _hx + 200, _hy + 8, false);
draw_set_colour(make_colour_rgb(255, 120, 60));
draw_rectangle(_hx, _hy, _hx + 200 * min(1, _h / 100), _hy + 8, false);
ui_text_draw_centred(GUI_W / 2, _hy + 14, "HEAT VENTS ON THE RIDE: " + string(floor(_h)), c_white);
ui_text_draw_centred(GUI_W / 2, 200, "` OR B: REARRANGE YOUR BOARD (THE GAME IS FULLY PAUSED)", c_white);
if (t > 30 && (t div 20) mod 2 == 0) ui_text_draw_centred(GUI_W / 2, 220, "ENTER: STEP OUT", _blue);
draw_set_colour(c_white);
