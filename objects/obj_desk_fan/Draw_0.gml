if (state == ENEMY_STATE.DEAD) exit;
// Airflow streaks inside the cone (where your shots get pushed)
var _fx = x, _fy = y - 9;
draw_set_colour(make_colour_rgb(200, 230, 255));
for (var i = 0; i < 5; i++)
{
    var _a = head_dir + (i - 2) * FAN_WIND_ARC / 5;
    var _d = ((t * 2 + i * 23) mod FAN_WIND_RANGE);
    draw_set_alpha(0.25 * (1 - _d / FAN_WIND_RANGE));
    draw_line(_fx + lengthdir_x(_d, _a), _fy + lengthdir_y(_d, _a), _fx + lengthdir_x(_d + 8, _a), _fy + lengthdir_y(_d + 8, _a));
}
draw_set_alpha(1);
if (state == ENEMY_STATE.WINDUP)
{
    var _k = 1 - state_timer / FAN_WINDUP_FRAMES;
    var _n = FAN_BURST_COUNT + bullet_extra();
    telegraph_lines(_fx, _fy, pattern_fan_dirs(0, _n, 360 - 360 / _n), 40, _k, make_colour_rgb(255, 60, 160));
}
event_inherited();
// Spinning blades over the head
draw_set_colour(make_colour_rgb(230, 235, 245));
for (var i = 0; i < 3; i++) draw_line(_fx, _fy, _fx + lengthdir_x(4, blade + i * 120), _fy + lengthdir_y(3, blade + i * 120));
draw_set_colour(c_white);
if (state == ENEMY_STATE.WINDUP) ui_text_draw_outlined(x - 1, bbox_top - 9, "!", make_colour_rgb(255, 60, 160), c_black);
if (state == ENEMY_STATE.STUNNED) ui_text_draw_outlined(x - 3, bbox_top - 8, "??", c_yellow, c_black);
