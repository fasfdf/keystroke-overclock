// A shutter: grey slats with a red lock light (green while it opens), sliding up as it opens.
var _w = sprite_width, _h = sprite_height;
var _k = (opening > 0) ? 1 - opening / DOOR_OPEN_FRAMES : 0;
var _vis = _h * (1 - _k);
draw_set_colour(make_colour_rgb(70, 72, 86));
draw_rectangle(x, y, x + _w - 1, y + _vis - 1, false);
draw_set_colour(make_colour_rgb(110, 114, 130));
for (var sy = y + 2; sy < y + _vis - 1; sy += 4) draw_line(x + 1, sy, x + _w - 2, sy);
draw_set_colour((opening > 0) ? make_colour_rgb(90, 230, 110) : make_colour_rgb(255, 60, 60));
draw_rectangle(x + _w / 2 - 1, y + 3, x + _w / 2, y + 4, false);
draw_set_colour(c_white);
