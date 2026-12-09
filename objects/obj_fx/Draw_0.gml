switch (kind)
{
    case "ring":
        var _k = t / 14;
        ui_draw_ring(x, y, radius * (0.4 + 0.6 * _k), 2, colour, 1 - _k);
        break;
    case "number":
        ui_text_draw_outlined(x - floor(ui_text_width(text) / 2), y, text, colour, c_black);
        break;
    case "bolt":
        // Jagged lightning between the points, re-rolled every few frames
        var _roll = t div 3;     // jitter re-rolled every few frames, without touching the random seed
        draw_set_alpha(1 - t / 16);
        for (var i = 0; i < array_length(points) - 1; i++)
        {
            var _a = points[i], _b = points[i + 1];
            var _px = _a[0], _py = _a[1];
            for (var s = 1; s <= 6; s++)
            {
                var _nx = lerp(_a[0], _b[0], s / 6) + ((s < 6) ? 4 * sin(i * 12.99 + s * 78.23 + _roll * 37.7) : 0);
                var _ny = lerp(_a[1], _b[1], s / 6) + ((s < 6) ? 4 * cos(i * 39.34 + s * 11.13 + _roll * 53.1) : 0);
                draw_set_colour(colour);
                draw_line_width(_px, _py, _nx, _ny, 2);
                draw_set_colour(c_white);
                draw_line(_px, _py, _nx, _ny);
                _px = _nx; _py = _ny;
            }
        }
        draw_set_alpha(1);
        draw_set_colour(c_white);
        break;
    case "burst":
        var _f = 1 - t / 24;
        draw_set_colour(colour);
        for (var i = 0; i < array_length(bits); i++)
        {
            var _b = bits[i];
            draw_rectangle(x + _b.dx * t, y + _b.dy * t + 0.04 * t * t, x + _b.dx * t + 1, y + _b.dy * t + 0.04 * t * t + 1, false);
        }
        draw_set_colour(c_white);
        break;
}
