var _w = display_get_gui_width();
var _h = display_get_gui_height();
if (_w <= 0) _w = GUI_W;
if (_h <= 0) _h = GUI_H;

var _t = 0;
var _e = 0;
var _left_x = 0;
var _right_x = 0;

if (phase == "in")
{
    _t = clamp(timer / max(1, in_frames), 0, 1);
    _e = 1 - power(1 - _t, 2.5);
    _left_x  = lerp(_w + slant + 48, -48, _e);
    _right_x = _w + slant + 120;
}
else
{
    _t = clamp(timer / max(1, out_frames), 0, 1);
    _e = power(_t, 2.5);
    _left_x  = lerp(-48, -_w - slant - 96, _e);
    _right_x = lerp(_w + slant + 120, -48, _e);
}

var _right_top = _right_x;
var _right_bot = _right_x - slant;
var _left_top  = _left_x;
var _left_bot  = _left_x - slant;

draw_set_alpha(1);

draw_primitive_begin(pr_trianglestrip);
draw_vertex_colour(_left_top + 10, 0, col_back, 0.9);
draw_vertex_colour(_right_top + 10, 0, col_back, 0.9);
draw_vertex_colour(_left_bot + 10 - slant * 0.08, _h, col_back, 0.9);
draw_vertex_colour(_right_bot + 10, _h, col_back, 0.9);
draw_primitive_end();

draw_primitive_begin(pr_trianglestrip);
draw_vertex_colour(_left_top, 0, col_main, 1);
draw_vertex_colour(_right_top, 0, col_main, 1);
draw_vertex_colour(_left_bot, _h, col_main, 1);
draw_vertex_colour(_right_bot, _h, col_main, 1);
draw_primitive_end();

draw_primitive_begin(pr_trianglestrip);
draw_vertex_colour(_left_top - 5, 0, col_edge, 1);
draw_vertex_colour(_left_top + 3, 0, col_edge, 1);
draw_vertex_colour(_left_bot - 5, _h, col_edge, 1);
draw_vertex_colour(_left_bot + 3, _h, col_edge, 1);
draw_primitive_end();

draw_set_colour(c_white);
draw_set_alpha(1);