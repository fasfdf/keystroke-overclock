var _in = min(1, t / 30);
draw_set_alpha(_in);
draw_set_colour(make_colour_rgb(14, 12, 30));
draw_rectangle(0, 0, GUI_W, GUI_H, false);
draw_set_alpha(1);
var _g = make_colour_rgb(80, 255, 165), _w = make_colour_rgb(235, 240, 255);
ui_text_draw_scaled(GUI_W / 2 - ui_text_width("KERNEL-11 TERMINATED") * 1.5, 60, "KERNEL-11 TERMINATED", 3, _g, _in);
ui_text_draw_centred(GUI_W / 2, 100, "PROCESS ENDED. THE TOWER IS QUIET. THE INTERN CLOCKS OUT.", _w, _in);

var _r = instance_exists(obj_game) ? obj_game.run : undefined;
var _time_val = (_r != undefined) ? _r.time : 0;
var _pickups_val = (_r != undefined) ? _r.pickups : 0;
var _kills_val = (_r != undefined) ? _r.kills : 0;
var _s = _time_val div 60;
var _lines = ["TIME: " + string(_s div 60) + ":" + string_replace(string_format(_s mod 60, 2, 0), " ", "0"),
              "KEYCAPS FOUND: " + string(_pickups_val), "MACHINES DESTROYED: " + string(_kills_val)];
for (var i = 0; i < array_length(_lines); i++) ui_text_draw_centred(GUI_W / 2, 140 + i * 14, _lines[i], _w, _in);
if (t > 90 && (t div 20) mod 2 == 0) ui_text_draw_centred(GUI_W / 2, 220, "ENTER: NEW RUN   M / ESC: MAIN MENU", make_colour_rgb(72, 238, 255));
draw_set_colour(c_white);