// A pipe nozzle on the wall, glowing magenta
draw_set_colour(make_colour_rgb(80, 80, 96));
draw_rectangle(x - 4, y - 4, x + 4, y + 3, false);
draw_set_colour(make_colour_rgb(255, 60, 160));
draw_rectangle(x - 2, y + 2, x + 2, y + 4, false);
draw_set_colour(c_white);
