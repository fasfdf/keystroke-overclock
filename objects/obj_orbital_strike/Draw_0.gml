if (!struck)
{
    var _k = t / MOBA_WARN_FRAMES;
    ui_draw_ring(x, y - 4, MOBA_RADIUS * (1.6 - 0.6 * _k), 1, make_colour_rgb(255, 120, 80), 0.5 + 0.5 * _k);
    ui_draw_ring(x, y - 4, MOBA_RADIUS, 1, make_colour_rgb(255, 220, 120), 0.4);
}
else
{
    var _a = 1 - (t - MOBA_WARN_FRAMES) / 15;
    draw_set_alpha(_a);
    draw_set_colour(make_colour_rgb(255, 240, 160));
    draw_rectangle(x - 6, y - 400, x + 6, y, false);
    draw_set_colour(c_white);
    draw_rectangle(x - 2, y - 400, x + 2, y, false);
    ui_draw_ring(x, y - 4, MOBA_RADIUS, 3, make_colour_rgb(255, 240, 160), _a);
    draw_set_alpha(1);
}
