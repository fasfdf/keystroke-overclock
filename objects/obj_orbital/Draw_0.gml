// Placeholder: a dark bead with the digit on it
draw_set_colour(make_colour_rgb(30, 30, 46));
draw_circle(x, y, ORBITAL_SIZE, false);
ui_draw_ring(x, y, ORBITAL_SIZE, 1, make_colour_rgb(255, 222, 130), 1);
ui_text_draw(x - floor(ui_text_width(label) / 2), y - 2, label, make_colour_rgb(255, 222, 130));
draw_set_colour(c_white);
