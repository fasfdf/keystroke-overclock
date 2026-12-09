/// Glow in the tier colour, then the keycap (Kenney key with its label), bobbing.
var _w = round(UI_KEY_ART_W + (keycap.width - 1) * 8);   // wide keys drawn wider, compressed a little
var _by = round(sin(bob * 0.08) * PICKUP_BOB_HEIGHT);
var _col = tier_colour(tier);
var _pulse = 0.35 + 0.15 * sin(bob * 0.15);
draw_set_alpha(_pulse);
draw_set_colour(_col);
draw_ellipse(x - _w * 0.5 - 3, y - 3, x + _w * 0.5 + 3, y + 2, false);
draw_set_alpha(1);
ui_draw_ring(x, y - 10 + _by, _w * 0.5 + 4, 1, _col, _pulse);
var _tint = (tier == 1) ? c_white : merge_colour(c_white, _col, 0.45);
ui_draw_keycap(round(x - _w * 0.5), round(y - 20 + _by), _w, keycap.label, false, _tint);
draw_set_colour(c_white);
