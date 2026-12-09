/// A pink eraser wedge that wipes across the arc.
if (!variable_instance_exists(id, "sweep_angle")) exit;
var _a0 = dir - ERASER_ARC * 0.5;
var _alpha = 0.45 * (1 - t / (ERASER_FRAMES + 2));
draw_set_alpha(_alpha);
draw_set_colour(make_colour_rgb(255, 170, 200));
draw_primitive_begin(pr_trianglelist);
for (var _a = _a0; _a < sweep_angle; _a += 10)
{
    var _b = min(_a + 10, sweep_angle);
    draw_vertex(x, y);
    draw_vertex(x + lengthdir_x(ERASER_RANGE, _a), y + lengthdir_y(ERASER_RANGE, _a));
    draw_vertex(x + lengthdir_x(ERASER_RANGE, _b), y + lengthdir_y(ERASER_RANGE, _b));
}
draw_primitive_end();
draw_set_alpha(1);
draw_set_colour(c_white);
