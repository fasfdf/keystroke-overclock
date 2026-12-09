draw_self();
var _lit = (t div 20) mod 2 == 0;
ui_text_draw_outlined(x - ui_text_width("UP: FLOOR 1") / 2, bbox_top - 9, "UP: FLOOR 1", _lit ? make_colour_rgb(140, 235, 255) : make_colour_rgb(90, 150, 170), c_black);
