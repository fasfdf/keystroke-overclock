if (state == ENEMY_STATE.DEAD) exit;
var _ox = x, _oy = y - 12;
if (state == ENEMY_STATE.WINDUP)
{
    // The tell: a faint wedge over the arc it will sweep, and a thin line where it starts.
    var _k = 1 - state_timer / RIOT_WINDUP_FRAMES;
    draw_set_colour(make_colour_rgb(255, 40, 40));
    draw_set_alpha(0.08 + 0.1 * _k);
    var _steps = 12;
    var _span = angle_difference(sweep_to, sweep_from);
    for (var i = 0; i < _steps; i++)
    {
        var _a1 = sweep_from + _span * i / _steps, _a2 = sweep_from + _span * (i + 1) / _steps;
        draw_triangle(_ox, _oy, _ox + lengthdir_x(70, _a1), _oy + lengthdir_y(70, _a1), _ox + lengthdir_x(70, _a2), _oy + lengthdir_y(70, _a2), false);
    }
    draw_set_alpha(0.3 + 0.5 * _k);
    draw_line(_ox, _oy, _ox + lengthdir_x(laser_len, laser_dir), _oy + lengthdir_y(laser_len, laser_dir));
    draw_set_alpha(1);
}
event_inherited();
// The shield: a blue bar across its front
var _sx = x + lengthdir_x(9, shield_dir), _sy = y - 10 + lengthdir_y(6, shield_dir);
var _px = lengthdir_x(9, shield_dir + 90), _py = lengthdir_y(9, shield_dir + 90);
draw_set_alpha(0.75);
draw_set_colour(make_colour_rgb(90, 170, 255));
draw_line_width(_sx - _px, _sy - _py, _sx + _px, _sy + _py, 3);
draw_set_colour(make_colour_rgb(220, 240, 255));
draw_line(_sx - _px, _sy - _py, _sx + _px, _sy + _py);
draw_set_alpha(1);
if (state == ENEMY_STATE.ATTACK)
{
    // The beam: bright red with a white core, and a dot where it lands
    var _ex = _ox + lengthdir_x(laser_len, laser_dir), _ey = _oy + lengthdir_y(laser_len, laser_dir);
    draw_set_colour(make_colour_rgb(255, 40, 40));
    draw_line_width(_ox, _oy, _ex, _ey, 3);
    draw_set_colour(c_white);
    draw_line(_ox, _oy, _ex, _ey);
    draw_set_colour(make_colour_rgb(255, 40, 40));
    draw_circle(_ex, _ey, 2, false);
}
draw_set_colour(c_white);
if (state == ENEMY_STATE.WINDUP) ui_text_draw_outlined(x - 1, bbox_top - 9, "!", make_colour_rgb(255, 60, 60), c_black);
if (state == ENEMY_STATE.STUNNED) ui_text_draw_outlined(x - 3, bbox_top - 8, "??", c_yellow, c_black);
