var _k = life / NKRO_TRAIL_FRAMES;
draw_set_alpha(_k * 0.6);
draw_set_colour(make_colour_rgb(140, 235, 255));
draw_ellipse(x - NKRO_TRAIL_RADIUS * _k, y - NKRO_TRAIL_RADIUS * 0.5 * _k, x + NKRO_TRAIL_RADIUS * _k, y + NKRO_TRAIL_RADIUS * 0.5 * _k, false);
draw_set_alpha(1);
draw_set_colour(c_white);
