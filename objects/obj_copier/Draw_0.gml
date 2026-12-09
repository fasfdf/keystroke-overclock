draw_set_alpha(0.5);
draw_set_colour(make_colour_rgb(80, 110, 170));
draw_rectangle(x - 12, y + 1, x + 12, y + 15, false);
draw_set_alpha(1);
draw_set_colour(make_colour_rgb(160, 200, 255));
draw_rectangle(x - 12, y + 1, x + 12, y + 15, true);
draw_self();
// the scan light sweeping under the lid
var _k = (t mod 90) / 90;
draw_set_alpha(0.7);
draw_set_colour(make_colour_rgb(170, 255, 200));
draw_line(bbox_left + 2 + (bbox_right - bbox_left - 4) * _k, bbox_top + 3, bbox_left + 2 + (bbox_right - bbox_left - 4) * _k, bbox_top + 6);
draw_set_alpha(1);
if (!open && instance_exists(obj_player) && point_distance(x, y, obj_player.x, obj_player.y) < 48)
{
    ui_text_draw_outlined(x - ui_text_width("COPIER") / 2, bbox_top - 10, "COPIER", make_colour_rgb(160, 200, 255), c_black);
    if (on_mat() && !need_leave) { draw_set_colour(make_colour_rgb(160, 200, 255)); draw_rectangle(x - 12, y + 16, x - 12 + 24 * stand / STATION_STAND_FRAMES, y + 17, false); }
}
draw_set_colour(c_white);
