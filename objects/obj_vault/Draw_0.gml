/// The safe, a glowing slot while locked (or an open door), and a label when you are near.
draw_self();
if (!opened)
{
    var _p = 0.5 + 0.5 * sin(t / 12);
    draw_set_alpha(0.4 + 0.4 * _p);
    draw_set_colour(make_colour_rgb(255, 210, 90));
    draw_rectangle(x - 3, y - 25, x + 2, y - 21, false);
    draw_set_alpha(1);
}
else
{
    draw_set_colour(make_colour_rgb(20, 20, 30));
    draw_rectangle(x - 9, y - 18, x + 8, y - 4, false);
}
if (instance_exists(obj_player) && point_distance(x, y, obj_player.x, obj_player.y) < 90)
{
    var _t = opened ? "KEYCAP VAULT: OPEN" : "KEYCAP VAULT: CLEAR THIS ZONE";
    ui_text_draw_outlined(x - ui_text_width(_t) / 2, y - 36, _t, make_colour_rgb(255, 210, 90), c_black);
}
draw_set_colour(c_white);
