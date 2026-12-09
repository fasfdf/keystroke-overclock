// The machine, a little sticker face that talks (original placeholder art), and its mat.
draw_set_alpha(0.5);
draw_set_colour(make_colour_rgb(70, 150, 110));
draw_rectangle(x - 12, y + 1, x + 12, y + 15, false);
draw_set_alpha(1);
draw_set_colour(make_colour_rgb(140, 235, 180));
draw_rectangle(x - 12, y + 1, x + 12, y + 15, true);
draw_self();
kiosk_face(x, bbox_top + 7, 1, (open && (t div 8) mod 2 == 0));
if (!open && instance_exists(obj_player) && point_distance(x, y, obj_player.x, obj_player.y) < 48)
{
    ui_text_draw_outlined(x - ui_text_width("KIOSK") / 2, bbox_top - 10, "KIOSK", make_colour_rgb(140, 235, 180), c_black);
    if (on_mat() && !need_leave) { draw_set_colour(make_colour_rgb(140, 235, 180)); draw_rectangle(x - 12, y + 16, x - 12 + 24 * stand / STATION_STAND_FRAMES, y + 17, false); }
}
draw_set_colour(c_white);
