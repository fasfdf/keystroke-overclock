if (state == ENEMY_STATE.DEAD) exit;
if (state == ENEMY_STATE.WINDUP)
{
    var _k = 1 - state_timer / PRINTER_WINDUP_FRAMES;
    if (next_fan)
    {
        // The tell: dashed lines along every bullet of the fan.
        telegraph_lines(x, y - 8, pattern_fan_dirs(aim_dir, floor_diff(DIFF_PRINTER_FAN), PRINTER_FAN_SPREAD), 70, _k, make_colour_rgb(255, 60, 160));
    }
    else
    {
        // The tell: a landing marker that closes in as the shot gets near.
        draw_set_colour(make_colour_rgb(120, 110, 255));
        draw_set_alpha(0.4 + 0.4 * _k);
        var _r = INK_HIT_RADIUS + (1 - _k) * 10;
        draw_ellipse(aim_x - _r, aim_y - _r * 0.6, aim_x + _r, aim_y + _r * 0.6, true);
        draw_set_alpha(1);
        draw_set_colour(c_white);
    }
}
event_inherited();
if (state == ENEMY_STATE.WINDUP) ui_text_draw_outlined(x - 1, bbox_top - 9, "!", next_fan ? make_colour_rgb(255, 60, 160) : make_colour_rgb(120, 110, 255), c_black);
if (state == ENEMY_STATE.STUNNED) ui_text_draw_outlined(x - 3, bbox_top - 8, "??", c_yellow, c_black);
