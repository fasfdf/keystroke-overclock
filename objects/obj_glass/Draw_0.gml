/// Placeholder glass: a pale blue pane with a frame and two diagonal glints; cracks show as it takes damage.
var _l = bbox_left, _t = bbox_top, _r = bbox_right, _b = bbox_bottom;
var _sx = (prop_shake > 0) ? irandom_range(-1, 1) : 0;
if (prop_shake > 0) prop_shake--;
draw_set_alpha(0.28);
draw_set_colour(make_colour_rgb(170, 225, 255));
draw_rectangle(_l + _sx, _t, _r + _sx, _b, false);
draw_set_alpha(0.9);
draw_set_colour(make_colour_rgb(110, 130, 160));
draw_rectangle(_l + _sx, _t, _r + _sx, _b, true);
draw_set_alpha(0.55);
draw_set_colour(c_white);
var _w = _r - _l, _h = _b - _t;
draw_line(_l + _sx + _w * 0.2, _b - 2, _l + _sx + _w * 0.2 + min(8, _h * 0.6), _b - 2 - min(8, _h * 0.6));
draw_line(_l + _sx + _w * 0.55, _b - 2, _l + _sx + _w * 0.55 + min(5, _h * 0.4), _b - 2 - min(5, _h * 0.4));
if (prop_hp < prop_hp_max)
{
    draw_set_alpha(0.8);
    var _k = 1 - prop_hp / prop_hp_max;
    var _cx = (_l + _r) / 2 + _sx, _cy = (_t + _b) / 2;
    for (var i = 0; i < 5; i++) { var _a = i * 72 + 20; draw_line(_cx, _cy, _cx + lengthdir_x(10 * _k, _a), _cy + lengthdir_y(10 * _k, _a)); }
}
draw_set_alpha(1);
draw_set_colour(c_white);
