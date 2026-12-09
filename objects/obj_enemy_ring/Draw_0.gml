var _a = (t > frames) ? 1 - (t - frames) / 6 : 1;
ui_draw_ring(x, y, radius, 3, colour, 0.85 * _a);
ui_draw_ring(x, y, max(0, radius - 3), 1, c_white, 0.6 * _a);
