// A glowing orange grate with heat shimmer rising off it.
var _p = 0.5 + 0.5 * sin(t * 0.1);
draw_set_alpha(0.35 + 0.2 * _p);
draw_set_colour(make_colour_rgb(255, 120, 40));
draw_rectangle(x, y, x + w, y + h, false);
draw_set_alpha(0.8);
draw_set_colour(make_colour_rgb(255, 200, 90));
for (var gx = x + 2; gx < x + w; gx += 4) draw_line(gx, y + 1, gx, y + h - 1);
draw_set_alpha(0.3);
for (var i = 0; i < 6; i++)
{
    var _sx = x + (i + 0.5) * w / 6, _sy = y + h - ((t * 0.6 + i * 13) mod (h + 12));
    draw_line(_sx, _sy, _sx + sin(t * 0.2 + i), _sy - 4);
}
draw_set_alpha(1);
draw_set_colour(c_white);
ui_text_draw_outlined(x + w / 2 - ui_text_width("HOT") / 2, y - 8, "HOT", make_colour_rgb(255, 150, 60), c_black);
