if (state == ENEMY_STATE.DEAD) exit;
// The tell: dashed lines along every direction the volley will use (a wide band for the wall).
if (state == ENEMY_STATE.WINDUP)
{
    var _k = 1 - state_timer / KERNEL_WINDUP;
    var _col = make_colour_rgb(255, 70, 70);
    if (attack == "wall")
    {
        var _px = lengthdir_x(78, aim + 90), _py = lengthdir_y(78, aim + 90);
        draw_set_alpha(0.15 + 0.35 * _k);
        draw_set_colour(_col);
        draw_line_width(x - _px, y - 24 - _py, x + _px, y - 24 + _py, 2);
        draw_set_alpha(1);
    }
    telegraph_lines(x, y - 24, volley_dirs(), 180, _k, _col);
    draw_set_alpha(1);
}
event_inherited();
// The screen: a face that changes with the phase; in phase 3 it runs hot (red), crashed it shows a sad face.
var _cx = x, _cy = y - 33;
var _face = (crashed > 0) ? ":(" : ((phase == 3) ? ">:)" : ((phase == 2) ? ":|" : ":)"));
var _fc = (crashed > 0) ? make_colour_rgb(140, 200, 255) : ((phase == 3) ? make_colour_rgb(255, 90, 60) : make_colour_rgb(120, 220, 160));
ui_text_draw_scaled(_cx - ui_text_width(_face), _cy - 6, _face, 2, _fc);
if (shield)
{
    var _p = 0.5 + 0.5 * sin(current_time / 120);
    ui_draw_ring(x, y - 28, 40 + 2 * _p, 2, make_colour_rgb(140, 235, 255), 0.6);
    // tether lines to the cores
    draw_set_colour(make_colour_rgb(140, 235, 255));
    draw_set_alpha(0.4);
    for (var i = 0; i < array_length(cores); i++) if (instance_exists(cores[i]) && cores[i].state != ENEMY_STATE.DEAD) draw_line(x, y - 28, cores[i].x, cores[i].y - 8);
    draw_set_alpha(1);
}
if (state == ENEMY_STATE.WINDUP) ui_text_draw_outlined(x - 1, bbox_top - 12, "!", make_colour_rgb(255, 60, 60), c_black);
draw_set_colour(c_white);
