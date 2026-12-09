if (state == ENEMY_STATE.DEAD) exit;
var _k = rise / 30;
draw_sprite_ext(sprite_index, 0, x, y + (1 - _k) * 12, 1, _k, 0, (flash > 0) ? c_red : c_white, 1);
ui_draw_ring(x, y - 7, 9 + 2 * sin(current_time / 100), 1, make_colour_rgb(140, 235, 255), 0.6);
status_draw();
