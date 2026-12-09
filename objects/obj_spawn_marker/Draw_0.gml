// A pulsing red ring on the floor, the machine's outline rising in it, and a countdown bar.
var _k = t / SPAWN_WARN_FRAMES;
var _p = 0.5 + 0.5 * sin(t * 0.4);
draw_set_colour(elite ? make_colour_rgb(255, 120, 40) : make_colour_rgb(255, 50, 50));
draw_set_alpha(0.35 + 0.4 * _p);
draw_ellipse(x - 10, y - 4, x + 10, y + 4, true);
draw_ellipse(x - 10 * (1 - _k), y - 4 * (1 - _k), x + 10 * (1 - _k), y + 4 * (1 - _k), false);
draw_set_alpha(1);
if (spr >= 0) draw_sprite_ext(spr, 0, x, y, 1, 1, 0, c_red, 0.15 + 0.35 * _k);
draw_set_colour(c_white);
