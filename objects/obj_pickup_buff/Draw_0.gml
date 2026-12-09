if (life < 120 && (life div 6) mod 2 == 0) exit;
var _by = round(sin(bob * 0.1) * 1.5);
if (kind == "coolant")
{
    // a blue coolant bottle
    draw_set_colour(make_colour_rgb(90, 190, 255));
    draw_rectangle(x - 2, y - 7 + _by, x + 2, y - 1 + _by, false);
    draw_set_colour(c_white);
    draw_rectangle(x - 1, y - 9 + _by, x + 1, y - 8 + _by, false);
}
else
{
    // a brown coffee cup with steam
    draw_set_colour(make_colour_rgb(150, 90, 50));
    draw_rectangle(x - 2, y - 6 + _by, x + 2, y - 1 + _by, false);
    draw_set_colour(c_white);
    draw_point(x - 1, y - 8 + _by - (bob div 8) mod 2);
}
draw_set_colour(c_white);
