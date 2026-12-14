draw_self();
var _lit = (t div 20) mod 2 == 0;
var _from_menu = (instance_exists(obj_game) && obj_game.tut_from_menu);
var _text = _from_menu ? "FINISH TUTORIAL" : "UP: FLOOR 1";
ui_text_draw_outlined(x - ui_text_width(_text) / 2, bbox_top - 9, _text, _lit ? make_colour_rgb(140, 235, 255) : make_colour_rgb(90, 150, 170), c_black);