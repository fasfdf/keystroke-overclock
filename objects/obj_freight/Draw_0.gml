/// Placeholder: two elevator doors on the wall, a hazard-striped car floor, a label and the holdout timer.
var _open = (state == "gone") ? 0 : 1;
// the car floor
draw_set_alpha(0.85);
draw_set_colour(make_colour_rgb(40, 40, 48));
draw_rectangle(car[0], car[1], car[2], car[3], false);
for (var i = car[0]; i < car[2]; i += 8)
{
    draw_set_colour(((i div 8) mod 2 == 0) ? make_colour_rgb(240, 200, 40) : make_colour_rgb(30, 30, 34));
    draw_rectangle(i, car[3] - 3, min(car[2], i + 7), car[3], false);
}
draw_set_alpha(1);
// the doors (the tutorial's elevator door sprite, twice), sliding apart while it is open
var _slide = 6 * _open;
draw_sprite(spr_elevator, 0, x - 8 - _slide, y + 2);
draw_sprite(spr_elevator, 0, x + 8 + _slide, y + 2);
var _lit = (t div 20) mod 2 == 0;
var _txt = "FREIGHT ELEVATOR";
var _col = _lit ? make_colour_rgb(140, 235, 255) : make_colour_rgb(90, 150, 170);
if (state == "idle") _txt = "FREIGHT ELEVATOR: STEP IN";
if (state == "holdout")
{
    var _s = max(0, ceil((need - held) / 60));
    _txt = "HOLD OUT " + string(_s div 60) + ":" + string_replace(string_format(_s mod 60, 2, 0), " ", "0");
    _col = make_colour_rgb(255, 210, 90);
}
if (state == "closing") { _txt = "GET IN!"; _col = _lit ? make_colour_rgb(140, 255, 160) : c_white; }
if (state != "gone") ui_text_draw_outlined(x - ui_text_width(_txt) / 2, y - 36, _txt, _col, c_black);
draw_set_colour(c_white);
