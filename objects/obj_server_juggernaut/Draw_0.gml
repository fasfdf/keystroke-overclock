if (state == ENEMY_STATE.DEAD) exit;
// Telegraphs first, under the body: the slam's reach, or the heat cone.
if (state == ENEMY_STATE.WINDUP && attack == "slam")
{
    var _k = 1 - state_timer / JUGG_SLAM_WINDUP;
    ui_draw_ring(x, y - 4, JUGG_SLAM_RADIUS, 1, make_colour_rgb(255, 60, 40), 0.3 + 0.5 * _k);
    ui_draw_ring(x, y - 4, JUGG_SLAM_RADIUS * _k, 2, make_colour_rgb(255, 60, 40), 0.25);
}
if ((state == ENEMY_STATE.WINDUP || state == ENEMY_STATE.ATTACK) && attack == "cone")
{
    var _hot = (state == ENEMY_STATE.ATTACK);
    var _k = _hot ? 1 : 1 - state_timer / JUGG_CONE_WINDUP;
    draw_set_colour(_hot ? make_colour_rgb(255, 150, 40) : make_colour_rgb(255, 90, 40));
    draw_set_alpha(_hot ? 0.45 + 0.15 * sin(current_time / 30) : 0.08 + 0.18 * _k);
    var _ox = x, _oy = y - 12;
    for (var i = 0; i < 8; i++)
    {
        var _a1 = cone_dir - JUGG_CONE_ARC / 2 + JUGG_CONE_ARC * i / 8, _a2 = cone_dir - JUGG_CONE_ARC / 2 + JUGG_CONE_ARC * (i + 1) / 8;
        draw_triangle(_ox, _oy, _ox + lengthdir_x(JUGG_CONE_RANGE, _a1), _oy + lengthdir_y(JUGG_CONE_RANGE, _a1),
                      _ox + lengthdir_x(JUGG_CONE_RANGE, _a2), _oy + lengthdir_y(JUGG_CONE_RANGE, _a2), false);
    }
    draw_set_alpha(1);
}
event_inherited();
// The front armour: a steel plate on the side it faces
var _px = lengthdir_x(10, front_dir + 90), _py = lengthdir_y(10, front_dir + 90);
var _fx = x + lengthdir_x(12, front_dir), _fy = y - 10 + lengthdir_y(8, front_dir);
draw_set_colour(make_colour_rgb(150, 160, 190));
draw_line_width(_fx - _px, _fy - _py, _fx + _px, _fy + _py, 3);
draw_set_colour(c_white);
if (state == ENEMY_STATE.WINDUP) ui_text_draw_outlined(x - 1, bbox_top - 9, "!", make_colour_rgb(255, 60, 60), c_black);
if (state == ENEMY_STATE.STUNNED) ui_text_draw_outlined(x - 3, bbox_top - 8, "??", c_yellow, c_black);
