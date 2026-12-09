if (state == ENEMY_STATE.DEAD) exit;

if (state == ENEMY_STATE.WINDUP)
{
    // The tell: it revs (rattles, eyes flash), a "!" over it and a dashed line along the lunge.
    var _k = 1 - state_timer / HOUND_WINDUP_FRAMES;
    var _len = HOUND_LUNGE_SPEED * HOUND_LUNGE_FRAMES;
    draw_set_colour(make_colour_rgb(255, 80, 60));
    draw_set_alpha(0.35 + 0.5 * _k);
    for (var d = 6; d < _len; d += 6)
    {
        var _x1 = x + lengthdir_x(d, lunge_dir), _y1 = y - 4 + lengthdir_y(d, lunge_dir);
        draw_line_width(_x1, _y1, _x1 + lengthdir_x(3, lunge_dir), _y1 + lengthdir_y(3, lunge_dir), 2);
    }
    draw_set_alpha(1);
    draw_set_colour(c_white);
    if (elite) telegraph_lines(x + lengthdir_x(_len, lunge_dir), y - 6 + lengthdir_y(_len, lunge_dir), pattern_fan_dirs(lunge_dir, 8, 315), 24, _k, make_colour_rgb(255, 60, 160));
    // Paper shreds spitting from the slot while it revs
    for (var i = 0; i < 3; i++)
    {
        var _a = 90 + (i - 1) * 30 + 10 * sin(current_time / 40 + i);
        var _r = 3 + ((current_time / 30 + i * 3) mod 6);
        draw_point(x + lengthdir_x(_r, _a), bbox_top + lengthdir_y(_r, _a));
    }
}
event_inherited();
if (state == ENEMY_STATE.WINDUP) ui_text_draw_outlined(x - 1, bbox_top - 9, "!", make_colour_rgb(255, 80, 60), c_black);
if (state == ENEMY_STATE.STUNNED) ui_text_draw_outlined(x - 3, bbox_top - 8, "??", c_yellow, c_black);   // dazed
