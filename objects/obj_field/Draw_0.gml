var _a = min(1, life / 20);
switch (kind)
{
    case "burn":        // a fluorescent burning stroke
        draw_set_alpha(0.55 * _a);
        draw_set_colour(make_colour_rgb(230, 255, 60));
        draw_circle(x, y, radius, false);
        draw_set_alpha(0.8 * _a);
        draw_set_colour(make_colour_rgb(255, 140, 40));
        if ((t div 4 + x) mod 3 == 0) draw_triangle(x - 2, y, x + 2, y, x, y - 4 - (t mod 3), false);
        break;
    case "corrode":     // a brown puddle with bubbles
        draw_set_alpha(0.55 * _a);
        draw_set_colour(make_colour_rgb(110, 70, 30));
        draw_ellipse(x - radius, y - radius * 0.6, x + radius, y + radius * 0.6, false);
        draw_set_alpha(0.9 * _a);
        draw_set_colour(make_colour_rgb(190, 230, 120));
        draw_circle(x + lengthdir_x(radius * 0.5, t * 7), y + lengthdir_y(radius * 0.3, t * 7), 1, false);
        break;
    case "vacuum":      // a swirl drawing inward
        var _k = (t mod 15) / 15;
        ui_draw_ring(x, y, max(2, radius * (1 - _k)), 1, make_colour_rgb(180, 180, 210), 0.6 * _a);
        ui_draw_ring(x, y, max(2, radius * (1 - frac(_k + 0.5))), 1, make_colour_rgb(180, 180, 210), 0.4 * _a);
        break;
}
draw_set_alpha(1);
draw_set_colour(c_white);
