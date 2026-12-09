var _in = min(1, t / 30);
draw_set_alpha(_in);
draw_set_colour(make_colour_rgb(16, 22, 30));
draw_rectangle(0, 0, GUI_W, GUI_H, false);
draw_set_alpha(1);
var _g = make_colour_rgb(140, 255, 170), _w = make_colour_rgb(220, 225, 235);
ui_text_draw_scaled(GUI_W / 2 - ui_text_width("KERNEL-11 TERMINATED") * 1.5, 60, "KERNEL-11 TERMINATED", 3, _g, _in);
ui_text_draw_centred(GUI_W / 2, 100, "PROCESS ENDED. THE TOWER IS QUIET. THE INTERN CLOCKS OUT.", _w, _in);
var _r = obj_game.run;
var _s = _r.time div 60;
var _lines = ["TIME: " + string(_s div 60) + ":" + string_replace(string_format(_s mod 60, 2, 0), " ", "0"),
              "KEYCAPS FOUND: " + string(_r.pickups), "MACHINES DESTROYED: " + string(_r.kills)];
for (var i = 0; i < array_length(_lines); i++) ui_text_draw_centred(GUI_W / 2, 140 + i * 14, _lines[i], _w, _in);
if (t > 90 && (t div 20) mod 2 == 0) ui_text_draw_centred(GUI_W / 2, 220, "ENTER: NEW RUN", make_colour_rgb(140, 235, 255));
draw_set_colour(c_white);
