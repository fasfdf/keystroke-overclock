// Landing marker (the telegraph stays up while it flies), the shadow, then the blob in the air.
draw_set_colour(make_colour_rgb(120, 110, 255));
draw_set_alpha(0.6);
draw_ellipse(ex - INK_HIT_RADIUS, ey - INK_HIT_RADIUS * 0.6, ex + INK_HIT_RADIUS, ey + INK_HIT_RADIUS * 0.6, true);
draw_set_colour(c_black);
draw_set_alpha(0.3);
draw_ellipse(x - 3, y - 2, x + 3, y + 1, false);
draw_set_alpha(1);
draw_set_colour(make_colour_rgb(30, 28, 60));
draw_circle(x, y - z, 3, false);
draw_set_colour(make_colour_rgb(110, 100, 220));
draw_point(x - 1, y - z - 1);
draw_set_colour(c_white);
