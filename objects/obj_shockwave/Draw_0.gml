var _fade = clamp(1 - (t - RETURN_EXPAND_FRAMES) / 6, 0, 1);
ui_draw_ring(x, y, radius, 3, make_colour_rgb(120, 230, 255), 0.85 * _fade);
ui_draw_ring(x, y, max(0, radius - 3), 1, c_white, 0.6 * _fade);
