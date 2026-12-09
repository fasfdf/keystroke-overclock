// A glowing magenta orb with a white-hot core and a short tail: unmistakably an enemy bullet.
var _a = min(1, t / EBULLET_FADE_IN);
var _tx = x - lengthdir_x(spd * 2, dir), _ty = y - lengthdir_y(spd * 2, dir);
draw_set_alpha(0.35 * _a);
draw_set_colour(make_colour_rgb(255, 40, 140));
draw_line_width(_tx, _ty, x, y, 3);
draw_circle(x, y, EBULLET_RADIUS + 1.5, false);
draw_set_alpha(_a);
draw_set_colour(make_colour_rgb(255, 60, 160));
draw_circle(x, y, EBULLET_RADIUS, false);
draw_set_colour(make_colour_rgb(255, 235, 245));
draw_circle(x, y, EBULLET_RADIUS - 1.5, false);
draw_set_alpha(1);
draw_set_colour(c_white);
