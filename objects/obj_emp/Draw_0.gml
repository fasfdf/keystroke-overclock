// An electric-blue ring with jagged spokes
var _k = t / EMP_FRAMES;
var _r = EMP_RADIUS * _k;
ui_draw_ring(x, y, _r, 2, make_colour_rgb(120, 200, 255), 1 - _k);
draw_set_alpha(1 - _k);
draw_set_colour(make_colour_rgb(220, 240, 255));
for (var a = 0; a < 360; a += 45)
{
    var _a = a + t * 7;
    var _r0 = _r * 0.6, _r1 = _r * 0.8;
    draw_line(x + lengthdir_x(_r0, _a), y + lengthdir_y(_r0, _a), x + lengthdir_x(_r1, _a + 8), y + lengthdir_y(_r1, _a + 8));
}
draw_set_alpha(1);
draw_set_colour(c_white);
