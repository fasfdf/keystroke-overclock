// Paper strips: white while armed (a red edge), grey and fading when done.
var _a = 1 - max(0, t - SHRED_FRAMES * 0.7) / (SHRED_FRAMES * 0.3);
var _armed = (t >= SHRED_ARM_FRAMES);
draw_set_alpha(_a);
draw_set_colour(_armed ? make_colour_rgb(255, 90, 90) : make_colour_rgb(150, 150, 150));
draw_line_width(x - lengthdir_x(3, angle) + 0.5, y - lengthdir_y(3, angle) + 0.5, x + lengthdir_x(3, angle) + 0.5, y + lengthdir_y(3, angle) + 0.5, 2);
draw_set_colour(make_colour_rgb(240, 240, 230));
draw_line(x - lengthdir_x(3, angle), y - lengthdir_y(3, angle), x + lengthdir_x(3, angle), y + lengthdir_y(3, angle));
draw_set_alpha(1);
draw_set_colour(c_white);
