/// Flicker while invulnerable after a hit; a red pulse while Overclocked.
if (invuln > 0 && dash_timer <= 0 && (invuln div 3) mod 2 == 0) exit;
var _col = c_white;
if (overclocked) _col = merge_colour(c_white, make_colour_rgb(255, 90, 60), 0.5 + 0.5 * sin(current_time * 0.02));
draw_sprite_ext(sprite_index, image_index, x, y, 1, 1, 0, _col, (dash_timer > 0) ? 0.7 : 1);

// Held triggers (hold 4: Force Quit, hold Backspace: Task Manager): a ring fills while the key is held.
shortcut_hold_draw(id);
